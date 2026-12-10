output "log_analytics_workspace_id" {
  description = "Workspace that Microsoft Sentinel runs on"
  value       = azurerm_log_analytics_workspace.sentinel.id
}

output "key_vault_uri" {
  description = "URI of the hardened Key Vault"
  value       = azurerm_key_vault.this.vault_uri
}

output "defender_plans_enabled" {
  description = "Defender for Cloud plans set to Standard"
  value       = sort(tolist(var.defender_plans))
}
