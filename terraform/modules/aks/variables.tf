variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "cluster_name" {
  type = string
}

variable "dns_prefix" {
  type = string
}

variable "kubernetes_version" {
  type = string
}

variable "node_pool_name" {
  type = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9]{0,11}$", var.node_pool_name))
    error_message = "node_pool_name must be lowercase alphanumeric, start with a letter, max 12 chars."
  }
}

variable "node_vm_size" {
  type = string
}

variable "node_count" {
  type = number
}

variable "os_disk_size_gb" {
  type = number
}

variable "node_subnet_id" {
  type = string
}

variable "pod_cidr" {
  type = string
}

variable "service_cidr" {
  type = string
}

variable "dns_service_ip" {
  type = string
}

variable "admin_group_object_ids" {
  description = "Entra ID group object IDs bound to cluster-admin."
  type        = list(string)
}

variable "tags" {
  type    = map(string)
  default = {}
}
