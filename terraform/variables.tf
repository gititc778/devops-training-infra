variable "subscription_id" {
  description = "Azure subscription ID to deploy into."
  type        = string
}

variable "resource_group_name" {
  description = "Existing resource group for the AKS cluster and network."
  type        = string
}

variable "location" {
  description = "Azure region."
  type        = string
  default     = "uksouth"
}

variable "extra_tags" {
  description = "Additional tags merged into the default tags."
  type        = map(string)
  default     = {}
}

# ---------- Network ----------
variable "vnet_name" {
  type = string
}

variable "vnet_address_space" {
  type = list(string)
}

variable "subnet_name" {
  type = string
}

variable "subnet_address_prefixes" {
  type = list(string)
}

# ---------- AKS ----------
variable "cluster_name" {
  type = string
}

variable "dns_prefix" {
  type = string
}

variable "kubernetes_version" {
  description = "AKS Kubernetes version (minor, e.g. 1.35). Check with: az aks get-versions -l uksouth -o table"
  type        = string
}

variable "node_pool_name" {
  type    = string
  default = "system"
}

variable "node_vm_size" {
  description = "Node VM size. Must be allowed by the 'aks-node-limits' policy and have >= 8 GB RAM."
  type        = string
  default     = "Standard_D2s_v3"

  validation {
    condition     = contains(["Standard_B2ms", "Standard_B4ms", "Standard_D2s_v3", "Standard_D2as_v5"], var.node_vm_size)
    error_message = "node_vm_size must be one of the policy-allowed sizes with >= 8 GB RAM: Standard_B2ms, Standard_B4ms, Standard_D2s_v3, Standard_D2as_v5 (note: D2as_v5 currently has 0 quota)."
  }
}

variable "node_count" {
  description = "Fixed node count (autoscaling is disabled). Policy caps this at 2."
  type        = number
  default     = 2

  validation {
    condition     = var.node_count >= 1 && var.node_count <= 2
    error_message = "node_count must be 1 or 2 (subscription policy 'aks-node-limits' denies more than 2 nodes per pool)."
  }
}

variable "os_disk_size_gb" {
  type    = number
  default = 64
}

variable "aks_admin_groups" {
  description = "Entra ID groups (name => object ID) given cluster-admin via Kubernetes RBAC."
  type        = map(string)

  validation {
    condition     = length(var.aks_admin_groups) > 0
    error_message = "At least one admin group is required for Entra ID integration."
  }
}

variable "pod_cidr" {
  description = "Overlay pod CIDR (must not overlap the VNet)."
  type        = string
}

variable "service_cidr" {
  description = "Kubernetes service CIDR (must not overlap the VNet or pod CIDR)."
  type        = string
}

variable "dns_service_ip" {
  description = "Cluster DNS IP, must be inside service_cidr."
  type        = string
}
