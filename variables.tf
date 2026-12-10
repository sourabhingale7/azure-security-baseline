variable "subscription_id" {
  description = "Azure subscription to secure"
  type        = string
}

variable "name_prefix" {
  description = "Short prefix for resource names, e.g. acme-dev"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]{3,16}$", var.name_prefix))
    error_message = "Use 3-16 lowercase letters, digits or hyphens."
  }
}

variable "location" {
  description = "Azure region for the security resources"
  type        = string
  default     = "centralindia"
}

variable "log_retention_days" {
  description = "Days to keep data in the Log Analytics workspace (Sentinel)"
  type        = number
  default     = 90

  validation {
    condition     = var.log_retention_days >= 90 && var.log_retention_days <= 730
    error_message = "Retention must be between 90 and 730 days."
  }
}

variable "defender_plans" {
  description = "Microsoft Defender for Cloud plans to turn on (Standard tier)"
  type        = set(string)
  default     = ["VirtualMachines", "StorageAccounts", "KeyVaults", "Arm", "Containers", "CloudPosture"]
}

variable "security_contact_email" {
  description = "Who Defender for Cloud emails about high-severity alerts"
  type        = string
}

variable "allowed_ip_ranges" {
  description = "Public IP ranges allowed to reach the Key Vault (e.g. your office). Empty means private access only."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags applied to every resource"
  type        = map(string)
  default     = {
    ManagedBy  = "terraform"
    Repository = "azure-security-baseline"
  }
}
