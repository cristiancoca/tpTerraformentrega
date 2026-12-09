locals {
  common_tags = merge(var.tags, {
    Environment = var.environment
    ManagedBy   = "Terraform"
    Layer       = "Ingestion-RealTime"
  })
}

# ==============================================================================
# 1. KINESIS DATA STREAM (Backbone de Ingesta Real-Time)
# ==============================================================================
resource "aws_kinesis_stream" "ingestion_stream" {
  name             = "${var.name_prefix}-ingestion-stream"
  shard_count      = var.shard_count
  retention_period = var.retention_period

  stream_mode_details {
    stream_mode = "PROVISIONED"
  }

  encryption_type = "KMS"
  kms_key_id      = "alias/aws/kinesis"

  shard_level_metrics = [
    "IncomingBytes",
    "IncomingRecords",
    "OutgoingBytes",
    "OutgoingRecords",
    "ReadProvisionedThroughputExceeded",
    "WriteProvisionedThroughputExceeded"
  ]

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-ingestion-stream"
  })
}

# ==============================================================================
# 2. SEGURIDAD E IAM PARA KINESIS DATA FIREHOSE
# ==============================================================================
resource "aws_cloudwatch_log_group" "firehose_logs" {
  name              = "/aws/kinesisfirehose/${var.name_prefix}-delivery-stream"
  retention_in_days = 7
  tags              = local.common_tags
}

resource "aws_cloudwatch_log_stream" "firehose_s3_log_stream" {
  name           = "S3Delivery"
  log_group_name = aws_cloudwatch_log_group.firehose_logs.name
}

data "aws_iam_policy_document" "firehose_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["firehose.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "firehose_role" {
  name               = "${var.name_prefix}-firehose-delivery-role"
  assume_role_policy = data.aws_iam_policy_document.firehose_assume_role.json

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-firehose-delivery-role"
  })
}

#data "aws_kms_key" "kinesis" {
#  key_id = "alias/aws/kinesis"
#  depends_on = [aws_kinesis_stream.ingestion_stream]
#}


data "aws_iam_policy_document" "firehose_permissions" {
  # Leer desde el Kinesis Data Stream origen
  statement {
    sid    = "ReadFromKinesisStream"
    effect = "Allow"
    actions = [
      "kinesis:DescribeStream",
      "kinesis:GetShardIterator",
      "kinesis:GetRecords",
      "kinesis:ListShards"
    ]
    resources = [aws_kinesis_stream.ingestion_stream.arn]
  }

  # Escribir objetos en el Bucket S3 del Data Lake
  statement {
    sid    = "WriteToDataLakeS3"
    effect = "Allow"
    actions = [
      "s3:AbortMultipartUpload",
      "s3:GetBucketLocation",
      "s3:GetObject",
      "s3:ListBucket",
      "s3:ListBucketMultipartUploads",
      "s3:PutObject"
    ]
    resources = [
      var.data_lake_bucket_arn,
      "${var.data_lake_bucket_arn}/*"
    ]
  }

  # Escribir logs en CloudWatch
  statement {
    sid    = "WriteLogsToCloudWatch"
    effect = "Allow"
    actions = [
      "logs:PutLogEvents",
      "logs:CreateLogStream"
    ]
    resources = [
      "${aws_cloudwatch_log_group.firehose_logs.arn}:*"
    ]
  }

  # Permiso para descifrar mensajes KMS del stream
  statement {
    sid    = "DecryptKinesisKMS"
    effect = "Allow"
    actions = [
      "kms:Decrypt",
      "kms:GenerateDataKey"
    ]
    resources = ["*"]
    # En AWS real dejar resources = [data.aws_kms_key.kinesis.arn]
  }
}

resource "aws_iam_policy" "firehose_policy" {
  name        = "${var.name_prefix}-firehose-delivery-policy"
  description = "Permite a Firehose leer del stream Kinesis, escribir en S3 y registrar logs en CloudWatch"
  policy      = data.aws_iam_policy_document.firehose_permissions.json

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-firehose-delivery-policy"
  })
}

resource "aws_iam_role_policy_attachment" "firehose_attach" {
  role       = aws_iam_role.firehose_role.name
  policy_arn = aws_iam_policy.firehose_policy.arn
}

# ==============================================================================
# 3. KINESIS DATA FIREHOSE (Persistencia Near Real-Time en S3 Bronze)
# ==============================================================================
resource "aws_kinesis_firehose_delivery_stream" "s3_delivery_stream" {
  name        = "${var.name_prefix}-s3-delivery-stream"
  destination = "extended_s3"

  kinesis_source_configuration {
    kinesis_stream_arn = aws_kinesis_stream.ingestion_stream.arn
    role_arn           = aws_iam_role.firehose_role.arn
  }

  extended_s3_configuration {
    role_arn   = aws_iam_role.firehose_role.arn
    bucket_arn = var.data_lake_bucket_arn

    prefix              = "ingesta/year=!{timestamp:yyyy}/month=!{timestamp:MM}/day=!{timestamp:dd}/"
    error_output_prefix = "ingesta-errors/!{firehose:error-output-type}/year=!{timestamp:yyyy}/month=!{timestamp:MM}/day=!{timestamp:dd}/"

    buffering_size     = var.buffering_size
    buffering_interval = var.buffering_interval
    compression_format = "GZIP"

    cloudwatch_logging_options {
      enabled         = true
      log_group_name  = aws_cloudwatch_log_group.firehose_logs.name
      log_stream_name = aws_cloudwatch_log_stream.firehose_s3_log_stream.name
    }
  }

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-s3-delivery-stream"
  })

  depends_on = [aws_iam_role_policy_attachment.firehose_attach]
}

# ==============================================================================
# 4. OBSERVABILIDAD DE INGESTA (Alarmas de CloudWatch)
# ==============================================================================
resource "aws_cloudwatch_metric_alarm" "write_throughput_exceeded" {
  alarm_name          = "${var.name_prefix}-kinesis-write-throttling"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "WriteProvisionedThroughputExceeded"
  namespace           = "AWS/Kinesis"
  period              = 60
  statistic           = "Sum"
  threshold           = 0
  alarm_description   = "Alerta cuando se excede la capacidad de escritura aprovisionada en Kinesis."
  treat_missing_data  = "notBreaching"

  dimensions = {
    StreamName = aws_kinesis_stream.ingestion_stream.name
  }

  tags = local.common_tags
}

resource "aws_cloudwatch_metric_alarm" "read_throughput_exceeded" {
  alarm_name          = "${var.name_prefix}-kinesis-read-throttling"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "ReadProvisionedThroughputExceeded"
  namespace           = "AWS/Kinesis"
  period              = 60
  statistic           = "Sum"
  threshold           = 0
  alarm_description   = "Alerta cuando los consumidores exceden la capacidad de lectura aprovisionada en Kinesis."
  treat_missing_data  = "notBreaching"

  dimensions = {
    StreamName = aws_kinesis_stream.ingestion_stream.name
  }

  tags = local.common_tags
}
