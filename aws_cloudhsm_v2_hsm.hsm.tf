# One HSM per subnet (i.e. per AZ) — AWS recommends at least two HSMs in
# different AZs so the cluster survives a single HSM or AZ failure.
#
# Breaking change from the single-HSM version of this module: existing
# consumers must migrate their state manually, since the target key (the
# subnet ID) isn't known to the module —
#   terraform state mv 'module.<name>.aws_cloudhsm_v2_hsm.hsm' 'module.<name>.aws_cloudhsm_v2_hsm.cluster_hsm["<subnet-id>"]'
# using the subnet ID of the subnet the existing HSM was created in.
resource "aws_cloudhsm_v2_hsm" "cluster_hsm" {
  for_each = { for subnet in var.subnets : subnet.id => subnet }

  subnet_id  = each.value.id
  cluster_id = aws_cloudhsm_v2_cluster.hsm_cluster.cluster_id
}
