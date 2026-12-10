###############################################################################
# Azure security baseline for one subscription:
#   - Log Analytics workspace with Microsoft Sentinel
#   - Subscription Activity Log streamed to the workspace
#   - Microsoft Defender for Cloud plans and security contact
#   - Microsoft Cloud Security Benchmark policy initiative (audit)
#   - A hardened Key Vault (RBAC, purge protection, no public access, audit logs)
###############################################################################

data "azurerm_subscription" "current" {}
data "azurerm_client_config" "current" {}

resource "azurerm_resource_group" "security" {
  name     = "rg-${var.name_prefix}-security"
  location = var.location
  tags     = var.tags
}

# ---------------------------------------------------------------------------
# Log Analytics + Microsoft Sentinel
# ---------------------------------------------------------------------------
resource "azurerm_log_analytics_workspace" "sentinel" {
  name                = "law-${var.name_prefix}-sentinel"
  location            = azurerm_resource_group.security.location
  resource_group_name = azurerm_resource_group.security.name
  sku                 = "PerGB2018"
  retention_in_days   = var.log_retention_days
  tags                = var.tags
}

resource "azurerm_sentinel_log_analytics_workspace_onboarding" "this" {
  workspace_id = azurerm_log_analytics_workspace.sentinel.id
}

# Send the subscription's Activity Log (who changed what) to Sentinel.
resource "azurerm_monitor_diagnostic_setting" "activity_log" {
  name                       = "activity-log-to-sentinel"
  target_resource_id         = data.azurerm_subscription.current.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.sentinel.id

  dynamic "enabled_log" {
    for_each = ["Administrative", "Security", "Policy", "Alert", "ServiceHealth", "Recommendation"]
    content {
      category = enabled_log.value
    }
  }
}

# ---------------------------------------------------------------------------
# Microsoft Defender for Cloud
# ---------------------------------------------------------------------------
resource "azurerm_security_center_subscription_pricing" "plans" {
  #checkov:skip=CKV_AZURE_275:Agentless container scanning is a paid add-on; enable it per environment.
  #checkov:skip=CKV_AZURE_276:Agentless VM scanning is a paid add-on of Defender for Servers Plan 2; enable it per environment.
  #checkov:skip=CKV_AZURE_277:File Integrity Monitoring needs Defender for Servers Plan 2; enable it per environment.
  #checkov:skip=CKV_AZURE_278:Defender for DNS is part of Defender for Servers Plan 2 for new subscriptions.
  for_each      = var.defender_plans
  tier          = "Standard"
  resource_type = each.value
}

resource "azurerm_security_center_contact" "this" {
  #checkov:skip=CKV_AZURE_20:A phone number is optional; alerts go to the security mailbox and subscription owners.
  name                = "default"
  email               = var.security_contact_email
  alert_notifications = true
  alerts_to_admins    = true
}

# Send Defender alerts and recommendations to the same workspace.
resource "azurerm_security_center_workspace" "this" {
  scope        = data.azurerm_subscription.current.id
  workspace_id = azurerm_log_analytics_workspace.sentinel.id
}

# ---------------------------------------------------------------------------
# Azure Policy: Microsoft Cloud Security Benchmark (built-in initiative)
# ---------------------------------------------------------------------------
resource "azurerm_subscription_policy_assignment" "mcsb" {
  name                 = "mcsb-${var.name_prefix}"
  display_name         = "Microsoft Cloud Security Benchmark"
  subscription_id      = data.azurerm_subscription.current.id
  policy_definition_id = "/providers/Microsoft.Authorization/policySetDefinitions/1f3afdf9-d0c9-4c3d-847f-89da613e70a8"
  description          = "Audits the subscription against the Microsoft Cloud Security Benchmark. Results appear in Defender for Cloud."
}
