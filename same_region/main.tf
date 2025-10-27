module "vpc_a" {
  source         = "../modules/vpc"
  name           = "vpc-a"
  cidr           = "10.10.0.0/16"
  public_subnets = ["10.10.1.0/24", "10.10.2.0/24"]
  private_subnets = ["10.10.11.0/24", "10.10.12.0/24"]
  azs            = ["${var.aws_region}a", "${var.aws_region}b"]
  tags           = { Env = "lab" }
}

module "vpc_b" {
  source         = "../modules/vpc"
  name           = "vpc-b"
  cidr           = "10.20.0.0/16"
  public_subnets = ["10.20.1.0/24", "10.20.2.0/24"]
  private_subnets = ["10.20.11.0/24", "10.20.12.0/24"]
  azs            = ["${var.aws_region}a", "${var.aws_region}b"]
  tags           = { Env = "lab" }
}

resource "aws_vpc_peering_connection" "peer" {
  vpc_id      = module.vpc_a.vpc_id
  peer_vpc_id = module.vpc_b.vpc_id
  auto_accept = true
  tags        = { Name = "vpc-a-to-vpc-b" }
}

resource "aws_route" "a_to_b" {
  route_table_id            = module.vpc_a.private_route_table_id
  destination_cidr_block    = module.vpc_b.cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.peer.id
}

resource "aws_route" "b_to_a" {
  route_table_id            = module.vpc_b.private_route_table_id
  destination_cidr_block    = module.vpc_a.cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.peer.id
}

output "peering_id" {
  value = aws_vpc_peering_connection.peer.id
}
