output "cluster_id" {
  description = "CloudHSM cluster ID"
  value       = module.hsm.cluster_id
}

output "hsm_ids" {
  description = "Map of subnet ID to CloudHSM HSM instance ID"
  value       = module.hsm.hsm_ids
}
