variable "subnet_cidrs" {
  type        = list(string)
  description = "CIDR blocks for the subnets used by the example."
  default     = ["10.0.0.0/24", "10.0.1.0/24"]

  validation {
    condition     = alltrue([for cidr in var.subnet_cidrs : can(cidrhost(cidr, 0))])
    error_message = "Each subnet CIDR must be a valid CIDR block."
  }
}
