locals {
  name        = var.name_prefix
  environment = "prod"

  common_tags = {
    Project     = var.name_prefix
    Environment = local.environment
    ManagedBy   = "terraform"
  }
}