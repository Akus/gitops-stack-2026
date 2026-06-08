include "root" {
  path = find_in_parent_folders("root.hcl")
}

locals {
  env_vars     = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  account_vars = read_terragrunt_config(find_in_parent_folders("account.hcl"))
}

dependency "vpc" {
  config_path = "../vpc"

  mock_outputs = {
    vpc_id             = "vpc-00000000000000000"
    private_subnet_ids = ["subnet-00000000000000000", "subnet-11111111111111111", "subnet-22222222222222222"]
    public_subnet_ids  = ["subnet-33333333333333333", "subnet-44444444444444444", "subnet-55555555555555555"]
  }
  mock_outputs_allowed_terraform_commands = ["validate", "plan"]
}

terraform {
  source = "../../../_modules//eks"
}

inputs = {
  environment     = local.env_vars.locals.environment
  aws_region      = local.account_vars.locals.aws_region
  cluster_version = local.env_vars.locals.cluster_version
  cluster_name    = "${local.env_vars.locals.environment}-cluster"
  account_id      = local.account_vars.locals.account_id

  vpc_id             = dependency.vpc.outputs.vpc_id
  private_subnet_ids = dependency.vpc.outputs.private_subnet_ids

  node_groups = local.env_vars.locals.node_groups

  cluster_endpoint_public_access_cidrs = local.env_vars.locals.eks_public_access_cidrs
}
