terraform {
  required_providers {
    aws = { source = "hashicorp/aws" }
  }
}

provider "aws" {
  alias  = "account_a"
  region = var.region
}

provider "aws" {
  alias  = "account_b"
  region = var.region
}
