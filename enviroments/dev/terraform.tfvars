environment       = "dev"
project_prefix    = "dev-dataplatform-2026"
aws_region        = "us-east-1"
endpoint          = "http://localhost:4566"
vpc_cidr          = "10.0.0.0/16"
allowed_s3_prefix = "silver/"

private_subnets = {
  "us-east-1a" = "10.0.1.0/24"
  "us-east-1b" = "10.0.2.0/24"
}

