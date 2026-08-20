variable "subnets" {
  description = "List of subnet objects (e.g. aws_subnet resources) the CloudHSM cluster's ENIs will be placed in — must span at least two AZs."
  type        = list(any)

  validation {
    condition     = length(var.subnets) > 0
    error_message = "subnets must contain at least one subnet."
  }
}

variable "hsm_type" {
  description = "CloudHSM instance type."
  type        = string
  default     = "hsm1.medium"

  validation {
    condition     = contains(["hsm1.medium", "hsm2m.medium"], var.hsm_type)
    error_message = "hsm_type must be one of: hsm1.medium, hsm2m.medium."
  }
}
