resource "azurerm_kubernetes_cluster" "this" {
  name                = var.cluster_name
  location            = var.location
  resource_group_name = var.resource_group_name
  dns_prefix          = var.dns_prefix
  kubernetes_version  = var.kubernetes_version

  # Dev/test: free control plane, no uptime SLA.
  sku_tier = "Free"

  default_node_pool {
    name                        = var.node_pool_name
    vm_size                     = var.node_vm_size
    type                        = "VirtualMachineScaleSets"
    temporary_name_for_rotation = "tmp${substr(var.node_pool_name, 0, 9)}"

    # Autoscaling OFF - fixed node count (policy max 2).
    auto_scaling_enabled = false
    node_count           = var.node_count

    # No availability zones (zones not set).
    os_disk_size_gb = var.os_disk_size_gb
    vnet_subnet_id  = var.node_subnet_id

    upgrade_settings {
      # 1 extra node during upgrades keeps us inside the 10 vCPU DSv3/BS quota.
      max_surge = "1"
    }

    tags = var.tags
  }

  identity {
    type = "SystemAssigned"
  }

  # Microsoft Entra ID authentication with Kubernetes RBAC (not Azure RBAC).
  # Members of these groups get cluster-admin via a ClusterRoleBinding.
  azure_active_directory_role_based_access_control {
    admin_group_object_ids = var.admin_group_object_ids
    azure_rbac_enabled     = false
  }

  # No static local admin kubeconfig - all access goes through Entra ID.
  local_account_disabled = true

  # Node auto-provisioning (Karpenter) OFF - classic, manually sized node pools only.
  node_provisioning_profile {
    mode = "Manual"
  }

  network_profile {
    network_plugin      = "azure"
    network_plugin_mode = "overlay"
    network_data_plane  = "cilium"
    network_policy      = "cilium"
    load_balancer_sku   = "standard"
    pod_cidr            = var.pod_cidr
    service_cidr        = var.service_cidr
    dns_service_ip      = var.dns_service_ip
  }

  # Monitoring / alerting deliberately OFF:
  #  - no oms_agent block           -> no Container Insights / Log Analytics
  #  - no monitor_metrics block     -> no Managed Prometheus
  #  - no Grafana / alert resources
  #  - no microsoft_defender block  -> Defender for Containers off
  azure_policy_enabled = false

  tags = var.tags
}

# Lets the cluster identity manage the node subnet (needed for LoadBalancer services
# when using a custom VNet with a system-assigned identity).
resource "azurerm_role_assignment" "subnet_network_contributor" {
  scope                = var.node_subnet_id
  role_definition_name = "Network Contributor"
  principal_id         = azurerm_kubernetes_cluster.this.identity[0].principal_id
}
