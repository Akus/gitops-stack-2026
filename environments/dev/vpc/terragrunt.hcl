include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  env_vars     = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  account_vars = read_terragrunt_config(find_in_parent_folders("account.hcl"))
}

terraform {
  source = "../../../_modules//vpc"
}

inputs = {
  environment        = local.env_vars.locals.environment
  aws_region         = local.account_vars.locals.aws_region
  vpc_cidr           = local.env_vars.locals.vpc_cidr
  single_nat_gateway = local.env_vars.locals.single_nat_gateway
  cluster_name       = "${local.env_vars.locals.environment}-cluster"
}
