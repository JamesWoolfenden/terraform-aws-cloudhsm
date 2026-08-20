resource "aws_cloudhsm_v2_cluster" "hsm_cluster" {
  hsm_type   = var.hsm_type
  subnet_ids = var.subnets[*].id
}

moved {
  from = aws_cloudhsm_v2_cluster.cluster
  to   = aws_cloudhsm_v2_cluster.hsm_cluster
}
