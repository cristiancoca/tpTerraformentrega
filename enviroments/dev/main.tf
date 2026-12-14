module "network" {
  source = "../../modules/network"

  environment     = var.environment
  aws_region      = var.aws_region
  vpc_cidr        = var.vpc_cidr
  private_subnets = var.private_subnets
}

module "storage" {
  source = "../../modules/storage"

  name_prefix   = var.project_prefix
  vpc_id        = module.network.vpc_id
  force_destroy = true
}

module "identity" {
  source = "../../modules/identity"

  name_prefix     = var.project_prefix
  data_bucket_arn = module.storage.data_lake_bucket_arn
  allowed_prefix  = var.allowed_s3_prefix
}

module "kinesis" {
  source = "../../modules/kinesis"

  name_prefix          = var.project_prefix
  environment          = var.environment
  shard_count          = 2
  data_lake_bucket_arn = module.storage.data_lake_bucket_arn
  buffering_size       = 5
  buffering_interval   = 60
}


