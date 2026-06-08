variable "environment" {
  description = "Environment name"
  type        = string
}

variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
}

variable "cluster_version" {
  description = "Kubernetes version"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for worker nodes"
  type        = list(string)
}

variable "node_groups" {
  description = "EKS managed node groups configuration"
  type = map(object({
    instance_types = list(string)
    min_size       = number
    desired_size   = number
    max_size       = number
    disk_size      = number
  }))
}

variable "account_id" {
  description = "AWS account ID"
  type        = string
}

variable "cluster_endpoint_public_access_cidrs" {
  description = "CIDR blocks allowed to reach the public EKS API endpoint. Must be supplied explicitly — no safe default. Set to your VPN/office CIDR(s), e.g. [\"203.0.113.10/32\"]."
  type        = list(string)
  validation {
    condition     = alltrue([for c in var.cluster_endpoint_public_access_cidrs : !contains(["0.0.0.0/0", "::/0"], c) && tonumber(split("/", c)[1]) >= 24])
    error_message = "Wide-open CIDRs (0.0.0.0/0, ::/0, or prefix < /24) are not allowed on the EKS public endpoint."
  }
}
