variable "workload_name" {
  type        = string
  description = "Short alphanumeric workload name."
  default     = "payments"
}

variable "environment" {
  type        = string
  description = "Deployment environment (dev, uat, prod)."
  default     = "dev"
}

variable "location" {
  type        = string
  description = "Azure region."
  default     = "centralindia"
}

variable "owner" {
  type        = string
  description = "Workload owner team."
  default     = "app-platform"
}

variable "cost_center" {
  type        = string
  description = "Cost center code."
  default     = "CC-1001"
}

variable "workloads" {
  type = map(object({
    address_space   = list(string)
    subnet_prefixes = list(string)
    vm_size         = optional(string, "Standard_D2s_v5")
  }))
  description = "Map of Golden Path IDP workloads to scaffold via for_each."
  default = {
    "core" = {
      address_space   = ["10.70.0.0/16"]
      subnet_prefixes = ["10.70.1.0/24"]
      vm_size         = "Standard_D2s_v5"
    }
  }
}
