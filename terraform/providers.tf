terraform {
  required_version = ">= 1.5.0"
  required_providers {
    azurerm = { source = "hashicorp/azurerm", version = "~> 4.14" }
    random  = { source = "hashicorp/random", version = "~> 3.6" }
  }
  # Values are passed by the pipeline (terraform init -backend-config=...)
  backend "azurerm" {}
}

provider "azurerm" {
  features {
    key_vault {
      purge_soft_delete_on_destroy = true
    }
  }
}

data "azurerm_client_config" "current" {}
data "azurerm_subscription" "current" {}

variable "prefix" {
  description = "Short unique lowercase prefix (letters+digits) used in all resource names"
  type        = string
  default     = "lnerb0512"
}

variable "location" {
  type    = string
  default = "centralindia"
}

variable "deploy_backend" {
  description = "true once the employee-backend image exists in ACR (pipeline 02 detects this automatically)"
  type        = bool
  default     = false
}

variable "tags" {
  type = map(string)
  default = {
    "Business Unit" = "LNE"
    "Cost Center"   = "CC-1001"
  }
}

output "resource_group" { value = azurerm_resource_group.main.name }
output "aks_name" { value = azurerm_kubernetes_cluster.aks.name }
output "acr_login_server" { value = azurerm_container_registry.acr.login_server }
output "key_vault_name" { value = azurerm_key_vault.kv.name }
output "postgres_fqdn" { value = azurerm_postgresql_flexible_server.pg.fqdn }
output "postgres_db" { value = azurerm_postgresql_flexible_server_database.employees.name }
output "aci_private_ip" { value = azurerm_container_group.aci.ip_address }
output "backend_private_dns" { value = "backend.lne.internal" }
