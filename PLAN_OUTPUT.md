# Evidencia de Despliegue - Terraform + LocalStack

## 1. Salida de tflocal plan
```text

Warning: Deprecated Parameter

The parameter "dynamodb_table" is deprecated. Use parameter "use_lockfile"
instead.
module.identity.data.aws_iam_policy_document.control_plane_audit: Reading...
module.identity.data.aws_iam_policy_document.control_plane_assume_role: Reading...
module.identity.data.aws_iam_policy_document.processing_assume_role: Reading...
module.identity.data.aws_iam_policy_document.control_plane_assume_role: Read complete after 0s [id=3035652972]
module.identity.data.aws_iam_policy_document.control_plane_audit: Read complete after 0s [id=791862350]
module.identity.data.aws_iam_policy_document.processing_assume_role: Read complete after 0s [id=1237821689]

Terraform used the selected providers to generate the following execution
plan. Resource actions are indicated with the following symbols:
  + create
 <= read (data resources)

Terraform will perform the following actions:

  # module.identity.data.aws_iam_policy_document.processing_s3_access will be read during apply
  # (config refers to values not yet known)
 <= data "aws_iam_policy_document" "processing_s3_access" {
      + id            = (known after apply)
      + json          = (known after apply)
      + minified_json = (known after apply)

      + statement {
          + actions   = [
              + "s3:ListBucket",
            ]
          + effect    = "Allow"
          + resources = [
              + (known after apply),
            ]
          + sid       = "AllowListBucketOnPrefix"

          + condition {
              + test     = "StringLike"
              + values   = [
                  + "silver/",
                  + "silver/*",
                ]
              + variable = "s3:prefix"
            }
        }
      + statement {
          + actions   = [
              + "s3:GetObject",
              + "s3:PutObject",
            ]
          + effect    = "Allow"
          + resources = [
              + (known after apply),
            ]
          + sid       = "AllowReadWriteOnSpecificPrefix"
        }
    }

  # module.identity.aws_iam_policy.control_plane_audit_policy will be created
  + resource "aws_iam_policy" "control_plane_audit_policy" {
      + arn              = (known after apply)
      + attachment_count = (known after apply)
      + description      = "Permisos de solo lectura de configuraci+¦n para auditor+¡a"
      + id               = (known after apply)
      + name             = "dev-dataplatform-2026-control-plane-audit-policy"
      + name_prefix      = (known after apply)
      + path             = "/"
      + policy           = jsonencode(
            {
              + Statement = [
                  + {
                      + Action   = [
                          + "s3:ListAllMyBuckets",
                          + "s3:GetPublicAccessBlock",
                          + "s3:GetEncryptionConfiguration",
                          + "s3:GetBucket*",
                          + "iam:List*",
                          + "iam:Get*",
                          + "glue:Get*",
                          + "ec2:Describe*",
                        ]
                      + Effect   = "Allow"
                      + Resource = "*"
                      + Sid      = "ReadOnlyAuditPermissions"
                    },
                ]
              + Version   = "2012-10-17"
            }
        )
      + policy_id        = (known after apply)
      + tags             = {
          + "Name" = "dev-dataplatform-2026-control-plane-audit-policy"
        }
      + tags_all         = {
          + "Environment" = "dev"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "dev-dataplatform-2026-control-plane-audit-policy"
          + "Owner"       = "EquipoDatos"
          + "Project"     = "DataPlatform"
        }
    }

  # module.identity.aws_iam_policy.data_processing_s3_policy will be created
  + resource "aws_iam_policy" "data_processing_s3_policy" {
      + arn              = (known after apply)
      + attachment_count = (known after apply)
      + description      = "Permite +¦nicamente listar el bucket y leer/escribir objetos en silver/"
      + id               = (known after apply)
      + name             = "dev-dataplatform-2026-data-processing-s3-policy"
      + name_prefix      = (known after apply)
      + path             = "/"
      + policy           = (known after apply)
      + policy_id        = (known after apply)
      + tags             = {
          + "Name" = "dev-dataplatform-2026-data-processing-s3-policy"
        }
      + tags_all         = {
          + "Environment" = "dev"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "dev-dataplatform-2026-data-processing-s3-policy"
          + "Owner"       = "EquipoDatos"
          + "Project"     = "DataPlatform"
        }
    }

  # module.identity.aws_iam_role.control_plane_audit_role will be created
  + resource "aws_iam_role" "control_plane_audit_role" {
      + arn                   = (known after apply)
      + assume_role_policy    = jsonencode(
            {
              + Statement = [
                  + {
                      + Action    = "sts:AssumeRole"
                      + Effect    = "Allow"
                      + Principal = {
                          + Service = [
                              + "glue.amazonaws.com",
                              + "ecs-tasks.amazonaws.com",
                              + "ec2.amazonaws.com",
                            ]
                        }
                    },
                ]
              + Version   = "2012-10-17"
            }
        )
      + create_date           = (known after apply)
      + force_detach_policies = false
      + id                    = (known after apply)
      + managed_policy_arns   = (known after apply)
      + max_session_duration  = 3600
      + name                  = "dev-dataplatform-2026-control-plane-audit-role"
      + name_prefix           = (known after apply)
      + path                  = "/"
      + tags                  = {
          + "Name" = "dev-dataplatform-2026-control-plane-audit-role"
        }
      + tags_all              = {
          + "Environment" = "dev"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "dev-dataplatform-2026-control-plane-audit-role"
          + "Owner"       = "EquipoDatos"
          + "Project"     = "DataPlatform"
        }
      + unique_id             = (known after apply)

      + inline_policy (known after apply)
    }

  # module.identity.aws_iam_role.data_processing_role will be created
  + resource "aws_iam_role" "data_processing_role" {
      + arn                   = (known after apply)
      + assume_role_policy    = jsonencode(
            {
              + Statement = [
                  + {
                      + Action    = "sts:AssumeRole"
                      + Effect    = "Allow"
                      + Principal = {
                          + Service = [
                              + "lambda.amazonaws.com",
                              + "kinesisanalytics.amazonaws.com",
                            ]
                        }
                    },
                ]
              + Version   = "2012-10-17"
            }
        )
      + create_date           = (known after apply)
      + force_detach_policies = false
      + id                    = (known after apply)
      + managed_policy_arns   = (known after apply)
      + max_session_duration  = 3600
      + name                  = "dev-dataplatform-2026-data-processing-role"
      + name_prefix           = (known after apply)
      + path                  = "/"
      + tags                  = {
          + "Name" = "dev-dataplatform-2026-data-processing-role"
        }
      + tags_all              = {
          + "Environment" = "dev"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "dev-dataplatform-2026-data-processing-role"
          + "Owner"       = "EquipoDatos"
          + "Project"     = "DataPlatform"
        }
      + unique_id             = (known after apply)

      + inline_policy (known after apply)
    }

  # module.identity.aws_iam_role_policy_attachment.control_plane_audit_attach will be created
  + resource "aws_iam_role_policy_attachment" "control_plane_audit_attach" {
      + id         = (known after apply)
      + policy_arn = (known after apply)
      + role       = "dev-dataplatform-2026-control-plane-audit-role"
    }

  # module.identity.aws_iam_role_policy_attachment.data_processing_attach will be created
  + resource "aws_iam_role_policy_attachment" "data_processing_attach" {
      + id         = (known after apply)
      + policy_arn = (known after apply)
      + role       = "dev-dataplatform-2026-data-processing-role"
    }

  # module.identity.aws_iam_role_policy_attachment.lambda_vpc_execution will be created
  + resource "aws_iam_role_policy_attachment" "lambda_vpc_execution" {
      + id         = (known after apply)
      + policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
      + role       = "dev-dataplatform-2026-data-processing-role"
    }

  # module.network.aws_route_table.private_rt will be created
  + resource "aws_route_table" "private_rt" {
      + arn              = (known after apply)
      + id               = (known after apply)
      + owner_id         = (known after apply)
      + propagating_vgws = (known after apply)
      + route            = (known after apply)
      + tags             = {
          + "Name" = "dev-private-rt"
        }
      + tags_all         = {
          + "Environment" = "dev"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "dev-private-rt"
          + "Owner"       = "EquipoDatos"
          + "Project"     = "DataPlatform"
        }
      + vpc_id           = (known after apply)
    }

  # module.network.aws_route_table_association.private_rta["us-east-1a"] will be created
  + resource "aws_route_table_association" "private_rta" {
      + id             = (known after apply)
      + route_table_id = (known after apply)
      + subnet_id      = (known after apply)
    }

  # module.network.aws_route_table_association.private_rta["us-east-1b"] will be created
  + resource "aws_route_table_association" "private_rta" {
      + id             = (known after apply)
      + route_table_id = (known after apply)
      + subnet_id      = (known after apply)
    }

  # module.network.aws_subnet.private_subnet["us-east-1a"] will be created
  + resource "aws_subnet" "private_subnet" {
      + arn                                            = (known after apply)
      + assign_ipv6_address_on_creation                = false
      + availability_zone                              = "us-east-1a"
      + availability_zone_id                           = (known after apply)
      + cidr_block                                     = "10.0.1.0/24"
      + enable_dns64                                   = false
      + enable_resource_name_dns_a_record_on_launch    = false
      + enable_resource_name_dns_aaaa_record_on_launch = false
      + id                                             = (known after apply)
      + ipv6_cidr_block_association_id                 = (known after apply)
      + ipv6_native                                    = false
      + map_public_ip_on_launch                        = false
      + owner_id                                       = (known after apply)
      + private_dns_hostname_type_on_launch            = (known after apply)
      + tags                                           = {
          + "Name" = "dev-private-us-east-1a"
        }
      + tags_all                                       = {
          + "Environment" = "dev"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "dev-private-us-east-1a"
          + "Owner"       = "EquipoDatos"
          + "Project"     = "DataPlatform"
        }
      + vpc_id                                         = (known after apply)
    }

  # module.network.aws_subnet.private_subnet["us-east-1b"] will be created
  + resource "aws_subnet" "private_subnet" {
      + arn                                            = (known after apply)
      + assign_ipv6_address_on_creation                = false
      + availability_zone                              = "us-east-1b"
      + availability_zone_id                           = (known after apply)
      + cidr_block                                     = "10.0.2.0/24"
      + enable_dns64                                   = false
      + enable_resource_name_dns_a_record_on_launch    = false
      + enable_resource_name_dns_aaaa_record_on_launch = false
      + id                                             = (known after apply)
      + ipv6_cidr_block_association_id                 = (known after apply)
      + ipv6_native                                    = false
      + map_public_ip_on_launch                        = false
      + owner_id                                       = (known after apply)
      + private_dns_hostname_type_on_launch            = (known after apply)
      + tags                                           = {
          + "Name" = "dev-private-us-east-1b"
        }
      + tags_all                                       = {
          + "Environment" = "dev"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "dev-private-us-east-1b"
          + "Owner"       = "EquipoDatos"
          + "Project"     = "DataPlatform"
        }
      + vpc_id                                         = (known after apply)
    }

  # module.network.aws_vpc.data_vpc will be created
  + resource "aws_vpc" "data_vpc" {
      + arn                                  = (known after apply)
      + cidr_block                           = "10.0.0.0/16"
      + default_network_acl_id               = (known after apply)
      + default_route_table_id               = (known after apply)
      + default_security_group_id            = (known after apply)
      + dhcp_options_id                      = (known after apply)
      + enable_dns_hostnames                 = true
      + enable_dns_support                   = true
      + enable_network_address_usage_metrics = (known after apply)
      + id                                   = (known after apply)
      + instance_tenancy                     = "default"
      + ipv6_association_id                  = (known after apply)
      + ipv6_cidr_block                      = (known after apply)
      + ipv6_cidr_block_network_border_group = (known after apply)
      + main_route_table_id                  = (known after apply)
      + owner_id                             = (known after apply)
      + tags                                 = {
          + "Name" = "dev-data-vpc"
        }
      + tags_all                             = {
          + "Environment" = "dev"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "dev-data-vpc"
          + "Owner"       = "EquipoDatos"
          + "Project"     = "DataPlatform"
        }
    }

  # module.network.aws_vpc_endpoint.s3 will be created
  + resource "aws_vpc_endpoint" "s3" {
      + arn                   = (known after apply)
      + cidr_blocks           = (known after apply)
      + dns_entry             = (known after apply)
      + id                    = (known after apply)
      + ip_address_type       = (known after apply)
      + network_interface_ids = (known after apply)
      + owner_id              = (known after apply)
      + policy                = (known after apply)
      + prefix_list_id        = (known after apply)
      + private_dns_enabled   = (known after apply)
      + requester_managed     = (known after apply)
      + route_table_ids       = (known after apply)
      + security_group_ids    = (known after apply)
      + service_name          = "com.amazonaws.us-east-1.s3"
      + service_region        = (known after apply)
      + state                 = (known after apply)
      + subnet_ids            = (known after apply)
      + tags                  = {
          + "Name" = "dev-s3-gateway-endpoint"
        }
      + tags_all              = {
          + "Environment" = "dev"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "dev-s3-gateway-endpoint"
          + "Owner"       = "EquipoDatos"
          + "Project"     = "DataPlatform"
        }
      + vpc_endpoint_type     = "Gateway"
      + vpc_id                = (known after apply)

      + dns_options (known after apply)

      + subnet_configuration (known after apply)
    }

  # module.network.aws_vpc_endpoint_route_table_association.s3_private_rta will be created
  + resource "aws_vpc_endpoint_route_table_association" "s3_private_rta" {
      + id              = (known after apply)
      + route_table_id  = (known after apply)
      + vpc_endpoint_id = (known after apply)
    }

  # module.storage.data.aws_iam_policy_document.bucket_policy will be read during apply
  # (config refers to values not yet known)
 <= data "aws_iam_policy_document" "bucket_policy" {
      + id            = (known after apply)
      + json          = (known after apply)
      + minified_json = (known after apply)

      + statement {
          + actions   = [
              + "s3:*",
            ]
          + effect    = "Deny"
          + resources = [
              + (known after apply),
              + (known after apply),
            ]
          + sid       = "DenyInsecureTransport"

          + condition {
              + test     = "Bool"
              + values   = [
                  + "false",
                ]
              + variable = "aws:SecureTransport"
            }

          + principals {
              + identifiers = [
                  + "*",
                ]
              + type        = "*"
            }
        }
      + statement {
          + actions   = [
              + "s3:DeleteObject",
              + "s3:GetObject",
              + "s3:PutObject",
            ]
          + effect    = "Deny"
          + resources = [
              + (known after apply),
            ]
          + sid       = "DenyDataAccessOutsideVPC"

          + condition {
              + test     = "BoolIfExists"
              + values   = [
                  + "false",
                ]
              + variable = "aws:PrincipalIsAWSService"
            }
          + condition {
              + test     = "StringNotEquals"
              + values   = [
                  + (known after apply),
                ]
              + variable = "aws:SourceVpc"
            }

          + principals {
              + identifiers = [
                  + "*",
                ]
              + type        = "*"
            }
        }
    }

  # module.storage.aws_s3_bucket.data_lake will be created
  + resource "aws_s3_bucket" "data_lake" {
      + acceleration_status         = (known after apply)
      + acl                         = (known after apply)
      + arn                         = (known after apply)
      + bucket                      = "dev-dataplatform-2026-data-lake"
      + bucket_domain_name          = (known after apply)
      + bucket_prefix               = (known after apply)
      + bucket_regional_domain_name = (known after apply)
      + force_destroy               = true
      + hosted_zone_id              = (known after apply)
      + id                          = (known after apply)
      + object_lock_enabled         = (known after apply)
      + policy                      = (known after apply)
      + region                      = (known after apply)
      + request_payer               = (known after apply)
      + tags                        = {
          + "Name" = "dev-dataplatform-2026-data-lake"
        }
      + tags_all                    = {
          + "Environment" = "dev"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "dev-dataplatform-2026-data-lake"
          + "Owner"       = "EquipoDatos"
          + "Project"     = "DataPlatform"
        }
      + website_domain              = (known after apply)
      + website_endpoint            = (known after apply)

      + cors_rule (known after apply)

      + grant (known after apply)

      + lifecycle_rule (known after apply)

      + logging (known after apply)

      + object_lock_configuration (known after apply)

      + replication_configuration (known after apply)

      + server_side_encryption_configuration (known after apply)

      + versioning (known after apply)

      + website (known after apply)
    }

  # module.storage.aws_s3_bucket_policy.vpc_only_access will be created
  + resource "aws_s3_bucket_policy" "vpc_only_access" {
      + bucket = (known after apply)
      + id     = (known after apply)
      + policy = (known after apply)
    }

  # module.storage.aws_s3_bucket_public_access_block.security will be created
  + resource "aws_s3_bucket_public_access_block" "security" {
      + block_public_acls       = true
      + block_public_policy     = true
      + bucket                  = (known after apply)
      + id                      = (known after apply)
      + ignore_public_acls      = true
      + restrict_public_buckets = true
    }

  # module.storage.aws_s3_bucket_server_side_encryption_configuration.encryption will be created
  + resource "aws_s3_bucket_server_side_encryption_configuration" "encryption" {
      + bucket = (known after apply)
      + id     = (known after apply)

      + rule {
          + bucket_key_enabled = true

          + apply_server_side_encryption_by_default {
              + sse_algorithm     = "AES256"
                # (1 unchanged attribute hidden)
            }
        }
    }

  # module.storage.aws_s3_bucket_versioning.versioning will be created
  + resource "aws_s3_bucket_versioning" "versioning" {
      + bucket = (known after apply)
      + id     = (known after apply)

      + versioning_configuration {
          + mfa_delete = (known after apply)
          + status     = "Enabled"
        }
    }

Plan: 20 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + control_plane_audit_role_arn = (known after apply)
  + data_lake_bucket_id          = (known after apply)
  + data_processing_role_arn     = (known after apply)
  + private_subnet_ids           = [
      + (known after apply),
      + (known after apply),
    ]
  + vpc_id                       = (known after apply)

ÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇÔöÇ

Note: You didn't use the -out option to save this plan, so Terraform can't
guarantee to take exactly these actions if you run "terraform apply" now.
```

## 2. Salida de tflocal apply
```text

Warning: Deprecated Parameter

The parameter "dynamodb_table" is deprecated. Use parameter "use_lockfile"
instead.
module.identity.data.aws_iam_policy_document.control_plane_audit: Reading...
module.identity.data.aws_iam_policy_document.processing_assume_role: Reading...
module.identity.data.aws_iam_policy_document.control_plane_assume_role: Reading...
module.identity.data.aws_iam_policy_document.processing_assume_role: Read complete after 0s [id=1237821689]
module.identity.data.aws_iam_policy_document.control_plane_assume_role: Read complete after 0s [id=3035652972]
module.identity.data.aws_iam_policy_document.control_plane_audit: Read complete after 0s [id=791862350]

Terraform used the selected providers to generate the following execution
plan. Resource actions are indicated with the following symbols:
  + create
 <= read (data resources)

Terraform will perform the following actions:

  # module.identity.data.aws_iam_policy_document.processing_s3_access will be read during apply
  # (config refers to values not yet known)
 <= data "aws_iam_policy_document" "processing_s3_access" {
      + id            = (known after apply)
      + json          = (known after apply)
      + minified_json = (known after apply)

      + statement {
          + actions   = [
              + "s3:ListBucket",
            ]
          + effect    = "Allow"
          + resources = [
              + (known after apply),
            ]
          + sid       = "AllowListBucketOnPrefix"

          + condition {
              + test     = "StringLike"
              + values   = [
                  + "silver/",
                  + "silver/*",
                ]
              + variable = "s3:prefix"
            }
        }
      + statement {
          + actions   = [
              + "s3:GetObject",
              + "s3:PutObject",
            ]
          + effect    = "Allow"
          + resources = [
              + (known after apply),
            ]
          + sid       = "AllowReadWriteOnSpecificPrefix"
        }
    }

  # module.identity.aws_iam_policy.control_plane_audit_policy will be created
  + resource "aws_iam_policy" "control_plane_audit_policy" {
      + arn              = (known after apply)
      + attachment_count = (known after apply)
      + description      = "Permisos de solo lectura de configuraci+¦n para auditor+¡a"
      + id               = (known after apply)
      + name             = "dev-dataplatform-2026-control-plane-audit-policy"
      + name_prefix      = (known after apply)
      + path             = "/"
      + policy           = jsonencode(
            {
              + Statement = [
                  + {
                      + Action   = [
                          + "s3:ListAllMyBuckets",
                          + "s3:GetPublicAccessBlock",
                          + "s3:GetEncryptionConfiguration",
                          + "s3:GetBucket*",
                          + "iam:List*",
                          + "iam:Get*",
                          + "glue:Get*",
                          + "ec2:Describe*",
                        ]
                      + Effect   = "Allow"
                      + Resource = "*"
                      + Sid      = "ReadOnlyAuditPermissions"
                    },
                ]
              + Version   = "2012-10-17"
            }
        )
      + policy_id        = (known after apply)
      + tags             = {
          + "Name" = "dev-dataplatform-2026-control-plane-audit-policy"
        }
      + tags_all         = {
          + "Environment" = "dev"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "dev-dataplatform-2026-control-plane-audit-policy"
          + "Owner"       = "EquipoDatos"
          + "Project"     = "DataPlatform"
        }
    }

  # module.identity.aws_iam_policy.data_processing_s3_policy will be created
  + resource "aws_iam_policy" "data_processing_s3_policy" {
      + arn              = (known after apply)
      + attachment_count = (known after apply)
      + description      = "Permite +¦nicamente listar el bucket y leer/escribir objetos en silver/"
      + id               = (known after apply)
      + name             = "dev-dataplatform-2026-data-processing-s3-policy"
      + name_prefix      = (known after apply)
      + path             = "/"
      + policy           = (known after apply)
      + policy_id        = (known after apply)
      + tags             = {
          + "Name" = "dev-dataplatform-2026-data-processing-s3-policy"
        }
      + tags_all         = {
          + "Environment" = "dev"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "dev-dataplatform-2026-data-processing-s3-policy"
          + "Owner"       = "EquipoDatos"
          + "Project"     = "DataPlatform"
        }
    }

  # module.identity.aws_iam_role.control_plane_audit_role will be created
  + resource "aws_iam_role" "control_plane_audit_role" {
      + arn                   = (known after apply)
      + assume_role_policy    = jsonencode(
            {
              + Statement = [
                  + {
                      + Action    = "sts:AssumeRole"
                      + Effect    = "Allow"
                      + Principal = {
                          + Service = [
                              + "glue.amazonaws.com",
                              + "ecs-tasks.amazonaws.com",
                              + "ec2.amazonaws.com",
                            ]
                        }
                    },
                ]
              + Version   = "2012-10-17"
            }
        )
      + create_date           = (known after apply)
      + force_detach_policies = false
      + id                    = (known after apply)
      + managed_policy_arns   = (known after apply)
      + max_session_duration  = 3600
      + name                  = "dev-dataplatform-2026-control-plane-audit-role"
      + name_prefix           = (known after apply)
      + path                  = "/"
      + tags                  = {
          + "Name" = "dev-dataplatform-2026-control-plane-audit-role"
        }
      + tags_all              = {
          + "Environment" = "dev"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "dev-dataplatform-2026-control-plane-audit-role"
          + "Owner"       = "EquipoDatos"
          + "Project"     = "DataPlatform"
        }
      + unique_id             = (known after apply)

      + inline_policy (known after apply)
    }

  # module.identity.aws_iam_role.data_processing_role will be created
  + resource "aws_iam_role" "data_processing_role" {
      + arn                   = (known after apply)
      + assume_role_policy    = jsonencode(
            {
              + Statement = [
                  + {
                      + Action    = "sts:AssumeRole"
                      + Effect    = "Allow"
                      + Principal = {
                          + Service = [
                              + "lambda.amazonaws.com",
                              + "kinesisanalytics.amazonaws.com",
                            ]
                        }
                    },
                ]
              + Version   = "2012-10-17"
            }
        )
      + create_date           = (known after apply)
      + force_detach_policies = false
      + id                    = (known after apply)
      + managed_policy_arns   = (known after apply)
      + max_session_duration  = 3600
      + name                  = "dev-dataplatform-2026-data-processing-role"
      + name_prefix           = (known after apply)
      + path                  = "/"
      + tags                  = {
          + "Name" = "dev-dataplatform-2026-data-processing-role"
        }
      + tags_all              = {
          + "Environment" = "dev"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "dev-dataplatform-2026-data-processing-role"
          + "Owner"       = "EquipoDatos"
          + "Project"     = "DataPlatform"
        }
      + unique_id             = (known after apply)

      + inline_policy (known after apply)
    }

  # module.identity.aws_iam_role_policy_attachment.control_plane_audit_attach will be created
  + resource "aws_iam_role_policy_attachment" "control_plane_audit_attach" {
      + id         = (known after apply)
      + policy_arn = (known after apply)
      + role       = "dev-dataplatform-2026-control-plane-audit-role"
    }

  # module.identity.aws_iam_role_policy_attachment.data_processing_attach will be created
  + resource "aws_iam_role_policy_attachment" "data_processing_attach" {
      + id         = (known after apply)
      + policy_arn = (known after apply)
      + role       = "dev-dataplatform-2026-data-processing-role"
    }

  # module.identity.aws_iam_role_policy_attachment.lambda_vpc_execution will be created
  + resource "aws_iam_role_policy_attachment" "lambda_vpc_execution" {
      + id         = (known after apply)
      + policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
      + role       = "dev-dataplatform-2026-data-processing-role"
    }

  # module.network.aws_route_table.private_rt will be created
  + resource "aws_route_table" "private_rt" {
      + arn              = (known after apply)
      + id               = (known after apply)
      + owner_id         = (known after apply)
      + propagating_vgws = (known after apply)
      + route            = (known after apply)
      + tags             = {
          + "Name" = "dev-private-rt"
        }
      + tags_all         = {
          + "Environment" = "dev"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "dev-private-rt"
          + "Owner"       = "EquipoDatos"
          + "Project"     = "DataPlatform"
        }
      + vpc_id           = (known after apply)
    }

  # module.network.aws_route_table_association.private_rta["us-east-1a"] will be created
  + resource "aws_route_table_association" "private_rta" {
      + id             = (known after apply)
      + route_table_id = (known after apply)
      + subnet_id      = (known after apply)
    }

  # module.network.aws_route_table_association.private_rta["us-east-1b"] will be created
  + resource "aws_route_table_association" "private_rta" {
      + id             = (known after apply)
      + route_table_id = (known after apply)
      + subnet_id      = (known after apply)
    }

  # module.network.aws_subnet.private_subnet["us-east-1a"] will be created
  + resource "aws_subnet" "private_subnet" {
      + arn                                            = (known after apply)
      + assign_ipv6_address_on_creation                = false
      + availability_zone                              = "us-east-1a"
      + availability_zone_id                           = (known after apply)
      + cidr_block                                     = "10.0.1.0/24"
      + enable_dns64                                   = false
      + enable_resource_name_dns_a_record_on_launch    = false
      + enable_resource_name_dns_aaaa_record_on_launch = false
      + id                                             = (known after apply)
      + ipv6_cidr_block_association_id                 = (known after apply)
      + ipv6_native                                    = false
      + map_public_ip_on_launch                        = false
      + owner_id                                       = (known after apply)
      + private_dns_hostname_type_on_launch            = (known after apply)
      + tags                                           = {
          + "Name" = "dev-private-us-east-1a"
        }
      + tags_all                                       = {
          + "Environment" = "dev"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "dev-private-us-east-1a"
          + "Owner"       = "EquipoDatos"
          + "Project"     = "DataPlatform"
        }
      + vpc_id                                         = (known after apply)
    }

  # module.network.aws_subnet.private_subnet["us-east-1b"] will be created
  + resource "aws_subnet" "private_subnet" {
      + arn                                            = (known after apply)
      + assign_ipv6_address_on_creation                = false
      + availability_zone                              = "us-east-1b"
      + availability_zone_id                           = (known after apply)
      + cidr_block                                     = "10.0.2.0/24"
      + enable_dns64                                   = false
      + enable_resource_name_dns_a_record_on_launch    = false
      + enable_resource_name_dns_aaaa_record_on_launch = false
      + id                                             = (known after apply)
      + ipv6_cidr_block_association_id                 = (known after apply)
      + ipv6_native                                    = false
      + map_public_ip_on_launch                        = false
      + owner_id                                       = (known after apply)
      + private_dns_hostname_type_on_launch            = (known after apply)
      + tags                                           = {
          + "Name" = "dev-private-us-east-1b"
        }
      + tags_all                                       = {
          + "Environment" = "dev"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "dev-private-us-east-1b"
          + "Owner"       = "EquipoDatos"
          + "Project"     = "DataPlatform"
        }
      + vpc_id                                         = (known after apply)
    }

  # module.network.aws_vpc.data_vpc will be created
  + resource "aws_vpc" "data_vpc" {
      + arn                                  = (known after apply)
      + cidr_block                           = "10.0.0.0/16"
      + default_network_acl_id               = (known after apply)
      + default_route_table_id               = (known after apply)
      + default_security_group_id            = (known after apply)
      + dhcp_options_id                      = (known after apply)
      + enable_dns_hostnames                 = true
      + enable_dns_support                   = true
      + enable_network_address_usage_metrics = (known after apply)
      + id                                   = (known after apply)
      + instance_tenancy                     = "default"
      + ipv6_association_id                  = (known after apply)
      + ipv6_cidr_block                      = (known after apply)
      + ipv6_cidr_block_network_border_group = (known after apply)
      + main_route_table_id                  = (known after apply)
      + owner_id                             = (known after apply)
      + tags                                 = {
          + "Name" = "dev-data-vpc"
        }
      + tags_all                             = {
          + "Environment" = "dev"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "dev-data-vpc"
          + "Owner"       = "EquipoDatos"
          + "Project"     = "DataPlatform"
        }
    }

  # module.network.aws_vpc_endpoint.s3 will be created
  + resource "aws_vpc_endpoint" "s3" {
      + arn                   = (known after apply)
      + cidr_blocks           = (known after apply)
      + dns_entry             = (known after apply)
      + id                    = (known after apply)
      + ip_address_type       = (known after apply)
      + network_interface_ids = (known after apply)
      + owner_id              = (known after apply)
      + policy                = (known after apply)
      + prefix_list_id        = (known after apply)
      + private_dns_enabled   = (known after apply)
      + requester_managed     = (known after apply)
      + route_table_ids       = (known after apply)
      + security_group_ids    = (known after apply)
      + service_name          = "com.amazonaws.us-east-1.s3"
      + service_region        = (known after apply)
      + state                 = (known after apply)
      + subnet_ids            = (known after apply)
      + tags                  = {
          + "Name" = "dev-s3-gateway-endpoint"
        }
      + tags_all              = {
          + "Environment" = "dev"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "dev-s3-gateway-endpoint"
          + "Owner"       = "EquipoDatos"
          + "Project"     = "DataPlatform"
        }
      + vpc_endpoint_type     = "Gateway"
      + vpc_id                = (known after apply)

      + dns_options (known after apply)

      + subnet_configuration (known after apply)
    }

  # module.network.aws_vpc_endpoint_route_table_association.s3_private_rta will be created
  + resource "aws_vpc_endpoint_route_table_association" "s3_private_rta" {
      + id              = (known after apply)
      + route_table_id  = (known after apply)
      + vpc_endpoint_id = (known after apply)
    }

  # module.storage.data.aws_iam_policy_document.bucket_policy will be read during apply
  # (config refers to values not yet known)
 <= data "aws_iam_policy_document" "bucket_policy" {
      + id            = (known after apply)
      + json          = (known after apply)
      + minified_json = (known after apply)

      + statement {
          + actions   = [
              + "s3:*",
            ]
          + effect    = "Deny"
          + resources = [
              + (known after apply),
              + (known after apply),
            ]
          + sid       = "DenyInsecureTransport"

          + condition {
              + test     = "Bool"
              + values   = [
                  + "false",
                ]
              + variable = "aws:SecureTransport"
            }

          + principals {
              + identifiers = [
                  + "*",
                ]
              + type        = "*"
            }
        }
      + statement {
          + actions   = [
              + "s3:DeleteObject",
              + "s3:GetObject",
              + "s3:PutObject",
            ]
          + effect    = "Deny"
          + resources = [
              + (known after apply),
            ]
          + sid       = "DenyDataAccessOutsideVPC"

          + condition {
              + test     = "BoolIfExists"
              + values   = [
                  + "false",
                ]
              + variable = "aws:PrincipalIsAWSService"
            }
          + condition {
              + test     = "StringNotEquals"
              + values   = [
                  + (known after apply),
                ]
              + variable = "aws:SourceVpc"
            }

          + principals {
              + identifiers = [
                  + "*",
                ]
              + type        = "*"
            }
        }
    }

  # module.storage.aws_s3_bucket.data_lake will be created
  + resource "aws_s3_bucket" "data_lake" {
      + acceleration_status         = (known after apply)
      + acl                         = (known after apply)
      + arn                         = (known after apply)
      + bucket                      = "dev-dataplatform-2026-data-lake"
      + bucket_domain_name          = (known after apply)
      + bucket_prefix               = (known after apply)
      + bucket_regional_domain_name = (known after apply)
      + force_destroy               = true
      + hosted_zone_id              = (known after apply)
      + id                          = (known after apply)
      + object_lock_enabled         = (known after apply)
      + policy                      = (known after apply)
      + region                      = (known after apply)
      + request_payer               = (known after apply)
      + tags                        = {
          + "Name" = "dev-dataplatform-2026-data-lake"
        }
      + tags_all                    = {
          + "Environment" = "dev"
          + "ManagedBy"   = "Terraform"
          + "Name"        = "dev-dataplatform-2026-data-lake"
          + "Owner"       = "EquipoDatos"
          + "Project"     = "DataPlatform"
        }
      + website_domain              = (known after apply)
      + website_endpoint            = (known after apply)

      + cors_rule (known after apply)

      + grant (known after apply)

      + lifecycle_rule (known after apply)

      + logging (known after apply)

      + object_lock_configuration (known after apply)

      + replication_configuration (known after apply)

      + server_side_encryption_configuration (known after apply)

      + versioning (known after apply)

      + website (known after apply)
    }

  # module.storage.aws_s3_bucket_policy.vpc_only_access will be created
  + resource "aws_s3_bucket_policy" "vpc_only_access" {
      + bucket = (known after apply)
      + id     = (known after apply)
      + policy = (known after apply)
    }

  # module.storage.aws_s3_bucket_public_access_block.security will be created
  + resource "aws_s3_bucket_public_access_block" "security" {
      + block_public_acls       = true
      + block_public_policy     = true
      + bucket                  = (known after apply)
      + id                      = (known after apply)
      + ignore_public_acls      = true
      + restrict_public_buckets = true
    }

  # module.storage.aws_s3_bucket_server_side_encryption_configuration.encryption will be created
  + resource "aws_s3_bucket_server_side_encryption_configuration" "encryption" {
      + bucket = (known after apply)
      + id     = (known after apply)

      + rule {
          + bucket_key_enabled = true

          + apply_server_side_encryption_by_default {
              + sse_algorithm     = "AES256"
                # (1 unchanged attribute hidden)
            }
        }
    }

  # module.storage.aws_s3_bucket_versioning.versioning will be created
  + resource "aws_s3_bucket_versioning" "versioning" {
      + bucket = (known after apply)
      + id     = (known after apply)

      + versioning_configuration {
          + mfa_delete = (known after apply)
          + status     = "Enabled"
        }
    }

Plan: 20 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + control_plane_audit_role_arn = (known after apply)
  + data_lake_bucket_id          = (known after apply)
  + data_processing_role_arn     = (known after apply)
  + private_subnet_ids           = [
      + (known after apply),
      + (known after apply),
    ]
  + vpc_id                       = (known after apply)
module.identity.aws_iam_role.data_processing_role: Creating...
module.identity.aws_iam_policy.control_plane_audit_policy: Creating...
module.identity.aws_iam_role.control_plane_audit_role: Creating...
module.network.aws_vpc.data_vpc: Creating...
module.storage.aws_s3_bucket.data_lake: Creating...
module.identity.aws_iam_policy.control_plane_audit_policy: Creation complete after 0s [id=arn:aws:iam::000000000000:policy/dev-dataplatform-2026-control-plane-audit-policy]
module.identity.aws_iam_role.data_processing_role: Creation complete after 0s [id=dev-dataplatform-2026-data-processing-role]
module.identity.aws_iam_role_policy_attachment.lambda_vpc_execution: Creating...
module.identity.aws_iam_role.control_plane_audit_role: Creation complete after 0s [id=dev-dataplatform-2026-control-plane-audit-role]
module.identity.aws_iam_role_policy_attachment.control_plane_audit_attach: Creating...
module.storage.aws_s3_bucket.data_lake: Creation complete after 0s [id=dev-dataplatform-2026-data-lake]
module.storage.aws_s3_bucket_public_access_block.security: Creating...
module.storage.aws_s3_bucket_server_side_encryption_configuration.encryption: Creating...
module.storage.aws_s3_bucket_versioning.versioning: Creating...
module.identity.data.aws_iam_policy_document.processing_s3_access: Reading...
module.identity.data.aws_iam_policy_document.processing_s3_access: Read complete after 0s [id=3833649898]
module.identity.aws_iam_policy.data_processing_s3_policy: Creating...
module.storage.aws_s3_bucket_server_side_encryption_configuration.encryption: Creation complete after 1s [id=dev-dataplatform-2026-data-lake]
module.identity.aws_iam_role_policy_attachment.lambda_vpc_execution: Creation complete after 1s [id=dev-dataplatform-2026-data-processing-role-20261125212528490200000001]
module.identity.aws_iam_role_policy_attachment.control_plane_audit_attach: Creation complete after 1s [id=dev-dataplatform-2026-control-plane-audit-role-20261125212528499200000002]
module.storage.aws_s3_bucket_public_access_block.security: Creation complete after 1s [id=dev-dataplatform-2026-data-lake]
module.identity.aws_iam_policy.data_processing_s3_policy: Creation complete after 0s [id=arn:aws:iam::000000000000:policy/dev-dataplatform-2026-data-processing-s3-policy]
module.identity.aws_iam_role_policy_attachment.data_processing_attach: Creating...
module.identity.aws_iam_role_policy_attachment.data_processing_attach: Creation complete after 0s [id=dev-dataplatform-2026-data-processing-role-20261125212528700500000003]
module.storage.aws_s3_bucket_versioning.versioning: Creation complete after 2s [id=dev-dataplatform-2026-data-lake]
module.network.aws_vpc.data_vpc: Still creating... [00m10s elapsed]
module.network.aws_vpc.data_vpc: Creation complete after 11s [id=vpc-a70de6b4a76d523a3]
module.network.aws_route_table.private_rt: Creating...
module.storage.data.aws_iam_policy_document.bucket_policy: Reading...
module.network.aws_subnet.private_subnet["us-east-1a"]: Creating...
module.network.aws_subnet.private_subnet["us-east-1b"]: Creating...
module.network.aws_vpc_endpoint.s3: Creating...
module.storage.data.aws_iam_policy_document.bucket_policy: Read complete after 0s [id=751749884]
module.storage.aws_s3_bucket_policy.vpc_only_access: Creating...
module.storage.aws_s3_bucket_policy.vpc_only_access: Creation complete after 0s [id=dev-dataplatform-2026-data-lake]
module.network.aws_subnet.private_subnet["us-east-1a"]: Creation complete after 0s [id=subnet-59e429e156f2de5a8]
module.network.aws_subnet.private_subnet["us-east-1b"]: Creation complete after 0s [id=subnet-589f40f5d29843fbf]
module.network.aws_route_table.private_rt: Creation complete after 0s [id=rtb-1a305408cc0ca9df1]
module.network.aws_route_table_association.private_rta["us-east-1b"]: Creating...
module.network.aws_route_table_association.private_rta["us-east-1a"]: Creating...
module.network.aws_route_table_association.private_rta["us-east-1b"]: Creation complete after 0s [id=rtbassoc-e6341566c42a0469e]
module.network.aws_route_table_association.private_rta["us-east-1a"]: Creation complete after 0s [id=rtbassoc-2a814426a13c2d3a4]
module.network.aws_vpc_endpoint.s3: Creation complete after 5s [id=vpce-50e69459cebab9bf2]
module.network.aws_vpc_endpoint_route_table_association.s3_private_rta: Creating...
module.network.aws_vpc_endpoint_route_table_association.s3_private_rta: Creation complete after 0s [id=a-vpce-50e69459cebab9bf22783856819]

Apply complete! Resources: 20 added, 0 changed, 0 destroyed.

Outputs:

control_plane_audit_role_arn = "arn:aws:iam::000000000000:role/dev-dataplatform-2026-control-plane-audit-role"
data_lake_bucket_id = "dev-dataplatform-2026-data-lake"
data_processing_role_arn = "arn:aws:iam::000000000000:role/dev-dataplatform-2026-data-processing-role"
private_subnet_ids = [
  "subnet-59e429e156f2de5a8",
  "subnet-589f40f5d29843fbf",
]
vpc_id = "vpc-a70de6b4a76d523a3"
```

## 3. Verificación del S3 Gateway Endpoint
```json
{
    "VpcEndpoints": [
        {
            "VpcEndpointId": "vpce-f1499b485afb7ac0e",
            "VpcEndpointType": "Gateway",
            "VpcId": "vpc-07406e1675d19c15c",
            "ServiceName": "com.amazonaws.us-east-1.s3",
            "State": "deleted",
            "PolicyDocument": "{\"Statement\": [{\"Effect\": \"Allow\", \"Principal\": \"*\", \"Action\": \"*\", \"Resource\": \"*\"}]}",
            "RouteTableIds": [],
            "SubnetIds": [],
            "Groups": [],
            "IpAddressType": "ipv4",
            "DnsOptions": {
                "DnsRecordIpType": "ipv4"
            },
            "PrivateDnsEnabled": false,
            "RequesterManaged": false,
            "NetworkInterfaceIds": [],
            "DnsEntries": [],
            "CreationTimestamp": "2026-11-25T20:39:39+00:00",
            "Tags": [
                {
                    "Key": "Project",
                    "Value": "DataPlatform"
                },
                {
                    "Key": "Environment",
                    "Value": "dev"
                },
                {
                    "Key": "ManagedBy",
                    "Value": "Terraform"
                },
                {
                    "Key": "Owner",
                    "Value": "EquipoDatos"
                },
                {
                    "Key": "Name",
                    "Value": "dev-s3-gateway-endpoint"
                }
            ],
            "OwnerId": "000000000000"
        },
        {
            "VpcEndpointId": "vpce-50e69459cebab9bf2",
            "VpcEndpointType": "Gateway",
            "VpcId": "vpc-a70de6b4a76d523a3",
            "ServiceName": "com.amazonaws.us-east-1.s3",
            "State": "available",
            "PolicyDocument": "{\"Statement\": [{\"Effect\": \"Allow\", \"Principal\": \"*\", \"Action\": \"*\", \"Resource\": \"*\"}]}",
            "RouteTableIds": [
                "rtb-1a305408cc0ca9df1"
            ],
            "SubnetIds": [],
            "Groups": [],
            "IpAddressType": "ipv4",
            "DnsOptions": {
                "DnsRecordIpType": "ipv4"
            },
            "PrivateDnsEnabled": false,
            "RequesterManaged": false,
            "NetworkInterfaceIds": [],
            "DnsEntries": [],
            "CreationTimestamp": "2026-11-25T21:25:38+00:00",
            "Tags": [
                {
                    "Key": "Environment",
                    "Value": "dev"
                },
                {
                    "Key": "ManagedBy",
                    "Value": "Terraform"
                },
                {
                    "Key": "Owner",
                    "Value": "EquipoDatos"
                },
                {
                    "Key": "Name",
                    "Value": "dev-s3-gateway-endpoint"
                },
                {
                    "Key": "Project",
                    "Value": "DataPlatform"
                }
            ],
            "OwnerId": "000000000000"
        }
    ]
}
```
