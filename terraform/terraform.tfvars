subscription_id     = "3a72be92-287b-4f1e-840a-5e3e71100139"
resource_group_name = "rg-devops-training-uks"
location            = "uksouth"

# Network
vnet_name               = "vnet-aks-devtest-uks"
vnet_address_space      = ["10.20.0.0/16"]
subnet_name             = "snet-aks-nodes"
subnet_address_prefixes = ["10.20.1.0/24"]

# AKS
cluster_name       = "aks-devops-training-uks"
dns_prefix         = "aks-devops-training"
kubernetes_version = "1.35"

node_pool_name  = "system"
node_vm_size    = "Standard_D2s_v3" # 2 vCPU / 8 GB, policy-allowed, DSv3 quota = 10 vCPU
node_count      = 2                 # fixed, autoscaling off, policy max = 2
os_disk_size_gb = 64

# Entra ID + Kubernetes RBAC: these groups get cluster-admin
aks_admin_groups = {
  "grp-devops-sme"        = "5b6a7634-0a89-467c-9725-7b67c7d7a2b5"
  "grp-devops-consultant" = "32b7d183-78fa-4cf3-96c3-83ff59eb1da2"
}

pod_cidr       = "10.244.0.0/16"
service_cidr   = "10.0.0.0/16"
dns_service_ip = "10.0.0.10"
