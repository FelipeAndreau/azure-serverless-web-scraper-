variable "project_name" {
  description = "Project name prefix for all resources"
  type        = string
  default     = "scraper"

  validation {
    condition     = length(var.project_name) <= 10 && can(regex("^[a-z0-9]+$", var.project_name))
    error_message = "Project name must be lowercase alphanumeric and max 10 characters."
  }
}

variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "East US"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment must be dev, staging, or prod."
  }
}

variable "spot_vm_size" {
  description = "Size of the Spot VM"
  type        = string
  default     = "Standard_B2s"
}

variable "spot_vm_max_price" {
  description = "Maximum price per hour for Spot VM"
  type        = number
  default     = 0.02
}

variable "ssh_public_key" {
  description = "SSH public key for VM access. Leave empty to generate one automatically."
  type        = string
  default     = ""
}
