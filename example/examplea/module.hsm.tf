# holden:ignore:HLD_TF_026: example intentionally tests the local, uncommitted module source
module "hsm" {
  source  = "../../"
  subnets = aws_subnet.cloudhsm_v2_subnets
}
