terraform {
  required_version = ">= 1.10" # version 1.10 is needed for use_lockfile in backend.tf
  required_providers {
    aws    = { source = "hashicorp/aws", version = "~> 6.0" }
    random = { source = "hashicorp/random", version = "~> 3.0" }
  }
}

provider "aws" {
  region = "us-east-2" #build everything here
  default_tags { tags = local.common_tags }
}

provider "aws" {
  #because some things HAVE to go in Virginia region
  alias  = "us_east_1"
  region = "us-east-1"
  default_tags { tags = local.common_tags }
}