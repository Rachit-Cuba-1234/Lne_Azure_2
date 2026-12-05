# ---------- Azure Container Registry (Basic SKU) ----------
resource "azurerm_container_registry" "acr" {
  name                = "${var.prefix}acr"
  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  sku                 = "Basic"
  admin_enabled       = true
  tags                = var.tags
}

# ---------- Private AKS cluster ----------
resource "azurerm_kubernetes_cluster" "aks" {
  name                    = "${var.prefix}-aks"
  location                = var.location
  resource_group_name     = azurerm_resource_group.main.name
  dns_prefix              = "${var.prefix}-aks"
  node_resource_group     = "${var.prefix}-aks-nodes-rg"
  private_cluster_enabled = true
  sku_tier                = "Free"
  tags                    = var.tags

  default_node_pool {
    name           = "system"
    node_count     = 2
    vm_size        = "Standard_D2s_v5"
    vnet_subnet_id = azurerm_subnet.aks.id
    tags           = var.tags
    upgrade_settings {
      max_surge = "10%"
    }
  }

  identity {
    type = "SystemAssigned"
  }

  network_profile {
    network_plugin    = "azure"
    network_policy    = "azure" # enforces the backend NetworkPolicy
    load_balancer_sku = "standard"
    service_cidr      = "10.0.0.0/16"
    dns_service_ip    = "10.0.0.10"
  }
}

resource "azurerm_role_assignment" "aks_subnet" {
  scope                = azurerm_subnet.aks.id
  role_definition_name = "Network Contributor"
  principal_id         = azurerm_kubernetes_cluster.aks.identity[0].principal_id
}

resource "azurerm_role_assignment" "aks_acr_pull" {
  scope                            = azurerm_container_registry.acr.id
  role_definition_name             = "AcrPull"
  principal_id                     = azurerm_kubernetes_cluster.aks.kubelet_identity[0].object_id
  skip_service_principal_aad_check = true
}

# ---------- Azure Container Instance: Employee backend (private IP only, inside the VNet) ----------
# First run: placeholder image (backend image not built yet). Pipeline 02 sets deploy_backend=true
# automatically once employee-backend:latest exists in ACR.
resource "azurerm_container_group" "aci" {
  name                = "${var.prefix}-aci"
  location            = var.location
  resource_group_name = azurerm_resource_group.main.name
  os_type             = "Linux"
  ip_address_type     = "Private"
  subnet_ids          = [azurerm_subnet.aci.id]
  restart_policy      = "Always"
  tags                = var.tags

  dynamic "image_registry_credential" {
    for_each = var.deploy_backend ? [1] : []
    content {
      server   = azurerm_container_registry.acr.login_server
      username = azurerm_container_registry.acr.admin_username
      password = azurerm_container_registry.acr.admin_password
    }
  }

  container {
    name   = "employee-backend"
    image  = var.deploy_backend ? "${azurerm_container_registry.acr.login_server}/employee-backend:latest" : "mcr.microsoft.com/azuredocs/aci-helloworld:latest"
    cpu    = 0.5
    memory = 1
    ports {
      port     = var.deploy_backend ? 8080 : 80
      protocol = "TCP"
    }
    environment_variables = {
      DBHOST         = azurerm_postgresql_flexible_server.pg.fqdn # resolves to the Postgres private endpoint
      DBNAME         = azurerm_postgresql_flexible_server_database.employees.name
      DBUSERNAME     = azurerm_postgresql_flexible_server.pg.administrator_login
      WHITELIST_URLS = "*"
    }
    secure_environment_variables = {
      DBPASSWORD = random_password.pg.result
    }
  }

  depends_on = [azurerm_private_endpoint.pg, azurerm_private_dns_zone_virtual_network_link.postgres]
}

# Friendly private DNS name for the backend, used by the frontend nginx: backend.lne.internal
resource "azurerm_private_dns_zone" "internal" {
  name                = "lne.internal"
  resource_group_name = azurerm_resource_group.main.name
  tags                = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "internal" {
  name                  = "internal-link"
  resource_group_name   = azurerm_resource_group.main.name
  private_dns_zone_name = azurerm_private_dns_zone.internal.name
  virtual_network_id    = azurerm_virtual_network.main.id
  tags                  = var.tags
}

resource "azurerm_private_dns_a_record" "backend" {
  name                = "backend"
  zone_name           = azurerm_private_dns_zone.internal.name
  resource_group_name = azurerm_resource_group.main.name
  ttl                 = 30
  records             = [azurerm_container_group.aci.ip_address]
  tags                = var.tags
}
