provider "aws" {
  region                      = var.aws_region
  access_key                  = "test"
  secret_key                  = "test"
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
  s3_use_path_style           = true

  endpoints {
    s3       = var.endpoint
    dynamodb = var.endpoint
    ec2      = var.endpoint
    iam      = var.endpoint
    sts      = var.endpoint
  }

  default_tags {
    tags = {
      Environment = var.environment
      Project     = "DataPlatform"
      ManagedBy   = "Terraform"
      Owner       = "EquipoDatos"
    }
  }
}

