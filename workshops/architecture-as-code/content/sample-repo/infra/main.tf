# The two deployed nodes of the architecture: web and api. The model's other nodes are logical only.
# api is Private: Dojo Cloud accepts that without subnet_ids (real Azure would need a subnet), see AC-S3.
locals {
  tags = {
    owner      = var.owner
    env        = "dev"
    data-class = "internal"
    exposure   = "public"
  }
}

resource "azurerm_resource_group" "app" {
  name     = "rg-${var.owner}-aac"
  location = var.location
  tags     = local.tags
}

resource "azurerm_container_group" "web" {
  name                = "ci-${var.owner}-web"
  location            = azurerm_resource_group.app.location
  resource_group_name = azurerm_resource_group.app.name
  os_type             = "Linux"
  ip_address_type     = "Public"
  dns_name_label      = "${var.owner}-aac-web"

  exposed_port {
    port     = 80
    protocol = "TCP"
  }

  container {
    name   = "web"
    image  = "dojo/hello:2.0"
    cpu    = 0.25
    memory = 0.125

    ports {
      port     = 80
      protocol = "TCP"
    }
  }

  tags = local.tags
}

resource "azurerm_container_group" "api" {
  name                = "ci-${var.owner}-api"
  location            = azurerm_resource_group.app.location
  resource_group_name = azurerm_resource_group.app.name
  os_type             = "Linux"
  ip_address_type     = "Private"
  dns_name_label      = "${var.owner}-aac-api"

  exposed_port {
    port     = 80
    protocol = "TCP"
  }

  container {
    name   = "api"
    image  = "dojo/hello:2.0"
    cpu    = 0.25
    memory = 0.125

    ports {
      port     = 80
      protocol = "TCP"
    }
  }

  tags = merge(local.tags, { data-class = "confidential", exposure = "internal" })
}
