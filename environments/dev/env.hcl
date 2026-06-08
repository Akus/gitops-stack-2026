locals {
  environment     = "dev"
  cluster_version = "1.31"
  vpc_cidr        = "10.0.0.0/16"

  node_groups = {
    general = {
      instance_types = ["t3.medium"]
      min_size       = 1
      desired_size   = 1
      max_size       = 3
      disk_size      = 20
    }
  }

  single_nat_gateway = true

  # REPLACE with your VPN or office CIDR(s) before first apply.
  # 203.0.113.1/32 is TEST-NET (RFC 5737) — non-routable, used here as a fail-safe placeholder.
  eks_public_access_cidrs = ["203.0.113.1/32"]
}
