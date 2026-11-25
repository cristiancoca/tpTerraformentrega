# ==============================================================================
# 1. ROL DE EJECUCIÓN PARA PROCESAMIENTO DE DATOS (Lambda / Flink)
# ==============================================================================
data "aws_iam_policy_document" "processing_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type = "Service"
      identifiers = [
        "lambda.amazonaws.com",
        "kinesisanalytics.amazonaws.com"
      ]
    }
  }
}

resource "aws_iam_role" "data_processing_role" {
  name               = "${var.name_prefix}-data-processing-role"
  assume_role_policy = data.aws_iam_policy_document.processing_assume_role.json

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-data-processing-role"
  })
}

# Política estricta: únicamente ListBucket, GetObject y PutObject sobre el prefijo validado (ej. silver/)
data "aws_iam_policy_document" "processing_s3_access" {
  statement {
    sid       = "AllowListBucketOnPrefix"
    effect    = "Allow"
    actions   = ["s3:ListBucket"]
    resources = [var.data_bucket_arn]

    condition {
      test     = "StringLike"
      variable = "s3:prefix"
      values = [
        var.allowed_prefix,
        "${var.allowed_prefix}*"
      ]
    }
  }

  statement {
    sid    = "AllowReadWriteOnSpecificPrefix"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject"
    ]
    resources = ["${var.data_bucket_arn}/${var.allowed_prefix}*"]
  }
}

resource "aws_iam_policy" "data_processing_s3_policy" {
  name        = "${var.name_prefix}-data-processing-s3-policy"
  description = "Permite únicamente listar el bucket y leer/escribir objetos en ${var.allowed_prefix}"
  policy      = data.aws_iam_policy_document.processing_s3_access.json

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-data-processing-s3-policy"
  })
}

resource "aws_iam_role_policy_attachment" "data_processing_attach" {
  role       = aws_iam_role.data_processing_role.name
  policy_arn = aws_iam_policy.data_processing_s3_policy.arn
}

resource "aws_iam_role_policy_attachment" "lambda_vpc_execution" {
  role       = aws_iam_role.data_processing_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaVPCAccessExecutionRole"
}

# ==============================================================================
# 2. ROL DE PLANO DE CONTROL (Solo lectura de metadatos para auditoría)
# ==============================================================================
data "aws_iam_policy_document" "control_plane_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type = "Service"
      identifiers = [
        "ec2.amazonaws.com",
        "ecs-tasks.amazonaws.com",
        "glue.amazonaws.com"
      ]
    }
  }
}

resource "aws_iam_role" "control_plane_audit_role" {
  name               = "${var.name_prefix}-control-plane-audit-role"
  assume_role_policy = data.aws_iam_policy_document.control_plane_assume_role.json

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-control-plane-audit-role"
  })
}

data "aws_iam_policy_document" "control_plane_audit" {
  statement {
    sid    = "ReadOnlyAuditPermissions"
    effect = "Allow"
    actions = [
      "s3:GetBucket*",
      "s3:GetEncryptionConfiguration",
      "s3:GetPublicAccessBlock",
      "s3:ListAllMyBuckets",
      "ec2:Describe*",
      "iam:Get*",
      "iam:List*",
      "glue:Get*"
    ]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "control_plane_audit_policy" {
  name        = "${var.name_prefix}-control-plane-audit-policy"
  description = "Permisos de solo lectura de configuración para auditoría"
  policy      = data.aws_iam_policy_document.control_plane_audit.json

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-control-plane-audit-policy"
  })
}

resource "aws_iam_role_policy_attachment" "control_plane_audit_attach" {
  role       = aws_iam_role.control_plane_audit_role.name
  policy_arn = aws_iam_policy.control_plane_audit_policy.arn
}


