module "vpc_a" {
  source     = "../modules/vpc"
  providers  = { aws = aws.east }
  name       = "vpc-a-east"
  cidr       = "10.30.0.0/16"
  public_subnets  = ["10.30.1.0/24", "10.30.2.0/24"]
  private_subnets = ["10.30.11.0/24", "10.30.12.0/24"]
  azs        = ["${var.region_a}a", "${var.region_a}b"]
  tags       = { Env = "lab" }
}

module "vpc_b" {
  source     = "../modules/vpc"
  providers  = { aws = aws.west }
  name       = "vpc-b-west"
  cidr       = "10.40.0.0/16"
  public_subnets  = ["10.40.1.0/24", "10.40.2.0/24"]
  private_subnets = ["10.40.11.0/24", "10.40.12.0/24"]
  azs        = ["${var.region_b}a", "${var.region_b}b"]
  tags       = { Env = "lab" }
}

resource "aws_vpc_peering_connection" "peer" {
  provider    = aws.east
  vpc_id      = module.vpc_a.vpc_id
  peer_vpc_id = module.vpc_b.vpc_id
  peer_region = var.region_b
  auto_accept = true
  tags        = { Name = "east-west-peering" }
}

resource "aws_route" "a_to_b" {
  provider                 = aws.east
  route_table_id           = module.vpc_a.private_route_table_id
  destination_cidr_block   = module.vpc_b.cidr
  vpc_peering_connection_id= aws_vpc_peering_connection.peer.id
}

resource "aws_route" "b_to_a" {
  provider                 = aws.west
  route_table_id           = module.vpc_b.private_route_table_id
  destination_cidr_block   = module.vpc_a.cidr
  vpc_peering_connection_id= aws_vpc_peering_connection.peer.id
}

output "peering_id" {
  value = aws_vpc_peering_connection.peer.id
}
