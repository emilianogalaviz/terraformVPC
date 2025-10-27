variable "name" { type = string }
variable "cidr" { type = string }
variable "public_subnets" { type = list(string) default = [] }
variable "private_subnets" { type = list(string) default = [] }
variable "azs" { type = list(string) default = [] }
variable "enable_dns_hostnames" { type = bool default = true }
variable "enable_dns_support" { type = bool default = true }
variable "tags" { type = map(string) default = {} }
