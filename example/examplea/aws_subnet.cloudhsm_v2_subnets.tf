
data "aws_availability_zones" "available" {}

resource "aws_vpc" "cloudhsm_v2_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
}

resource "aws_subnet" "cloudhsm_v2_subnets" {
  count                   = 2
  vpc_id                  = aws_vpc.cloudhsm_v2_vpc.id
  cidr_block              = element(var.subnet_cidrs, count.index)
  map_public_ip_on_launch = false
  availability_zone       = element(data.aws_availability_zones.available.names, count.index)
}

resource "aws_default_security_group" "cloudhsm_v2_vpc" {
  vpc_id = aws_vpc.cloudhsm_v2_vpc.id
}

resource "aws_network_acl" "cloudhsm_v2_vpc" {
  vpc_id     = aws_vpc.cloudhsm_v2_vpc.id
  subnet_ids = aws_subnet.cloudhsm_v2_subnets[*].id
}

resource "aws_network_acl_association" "cloudhsm_v2_subnets" {
  count          = 2
  subnet_id      = aws_subnet.cloudhsm_v2_subnets[count.index].id
  network_acl_id = aws_network_acl.cloudhsm_v2_vpc.id
}
