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
  description = "Team owning the workload."
  default     = "app-platform"
}

variable "cost_center" {
  type        = string
  description = "Cost center code for FinOps attribution."
  default     = "CC-1001"
}
