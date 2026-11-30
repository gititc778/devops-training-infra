# Existing resource group - referenced, not created.
data "azurerm_resource_group" "this" {
  name = var.resource_group_name
}

locals {
  tags = merge(
    {
      environment = "dev-test"
      managed_by  = "terraform"
      workload    = "aks-devops-training"
    },
    var.extra_tags,
  )
}

module "network" {
  source = "./modules/network"

  resource_group_name     = data.azurerm_resource_group.this.name
  location                = var.location
  vnet_name               = var.vnet_name
  vnet_address_space      = var.vnet_address_space
  subnet_name             = var.subnet_name
  subnet_address_prefixes = var.subnet_address_prefixes
  tags                    = local.tags
}

module "aks" {
  source = "./modules/aks"

  resource_group_name = data.azurerm_resource_group.this.name
  location            = var.location
  cluster_name        = var.cluster_name
  dns_prefix          = var.dns_prefix
  kubernetes_version  = var.kubernetes_version

  node_pool_name  = var.node_pool_name
  node_vm_size    = var.node_vm_size
  node_count      = var.node_count
  os_disk_size_gb = var.os_disk_size_gb
  node_subnet_id  = module.network.subnet_id

  pod_cidr       = var.pod_cidr
  service_cidr   = var.service_cidr
  dns_service_ip = var.dns_service_ip

  admin_group_object_ids = values(var.aks_admin_groups)

  tags = local.tags
}
