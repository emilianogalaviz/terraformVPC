module "vpc_a" {
  source    = "../modules/vpc"
  providers = { aws = aws.account_a }
  name      = "vpc-a-account-a"
  cidr      = "10.50.0.0/16"
  public_subnets  = ["10.50.1.0/24", "10.50.2.0/24"]
  private_subnets = ["10.50.11.0/24", "10.50.12.0/24"]
  azs        = ["${var.region}a", "${var.region}b"]
  tags       = { Env = "lab" }
}

module "vpc_b" {
  source    = "../modules/vpc"
  providers = { aws = aws.account_b }
  name      = "vpc-b-account-b"
  cidr      = "10.60.0.0/16"
  public_subnets  = ["10.60.1.0/24", "10.60.2.0/24"]
  private_subnets = ["10.60.11.0/24", "10.60.12.0/24"]
  azs        = ["${var.region}a", "${var.region}b"]
  tags       = { Env = "lab" }
}

resource "aws_vpc_peering_connection" "request" {
  provider      = aws.account_a
  vpc_id        = module.vpc_a.vpc_id
  peer_vpc_id   = module.vpc_b.vpc_id
  peer_owner_id = var.peer_account_id
  auto_accept   = false
  tags          = { Name = "a-to-b-request" }
}

resource "aws_vpc_peering_connection_accepter" "accepter" {
  provider                  = aws.accounst_b
  vpc_peering_connection_id = aws_vpc_peering_connection.request.id
  auto_accept               = true
  tags                      = { Name = "a-to-b-accepter" }
}

resource "aws_route" "a_to_b" {
  provider                 = aws.account_a
  route_table_id           = module.vpc_a.private_route_table_id
  destination_cidr_block   = module.vpc_b.cidr
  vpc_peering_connection_id= aws_vpc_peering_connection.request.id
}

resource "aws_route" "b_to_a" {
  provider                 = aws.account_b
  route_table_id           = module.vpc_b.private_route_table_id
  destination_cidr_block   = module.vpc_a.cidr
  vpc_peering_connection_id= aws_vpc_peering_connection.request.id
}

output "peering_id" {
  value = aws_vpc_peering_connection.request.id
}
