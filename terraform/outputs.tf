output "cluster_name" {
  value = module.aks.cluster_name
}

output "cluster_id" {
  value = module.aks.cluster_id
}

output "node_resource_group" {
  value = module.aks.node_resource_group
}

output "vnet_id" {
  value = module.network.vnet_id
}

output "get_credentials_command" {
  value = "az aks get-credentials -g ${var.resource_group_name} -n ${module.aks.cluster_name} --overwrite-existing"
}

output "kube_config_raw" {
  value     = module.aks.kube_config_raw
  sensitive = true
}
