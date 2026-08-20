output "cluster_id" {
  description = "ID of the CloudHSM cluster."
  value       = aws_cloudhsm_v2_cluster.hsm_cluster.cluster_id
}

output "cluster_state" {
  description = "State of the CloudHSM cluster."
  value       = aws_cloudhsm_v2_cluster.hsm_cluster.cluster_state
}

output "security_group_id" {
  description = "ID of the security group CloudHSM created for the cluster's ENIs."
  value       = aws_cloudhsm_v2_cluster.hsm_cluster.security_group_id
}

output "hsm_ids" {
  description = "Map of subnet ID to CloudHSM HSM instance ID, one entry per HSM."
  value       = { for subnet_id, hsm in aws_cloudhsm_v2_hsm.cluster_hsm : subnet_id => hsm.hsm_id }
}
