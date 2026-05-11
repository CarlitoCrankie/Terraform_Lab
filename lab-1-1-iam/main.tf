# DataEngineerRole
resource "aws_iam_role" "data_engineer" {
  name               = "DataEngineerRole"
  description        = "Role for data engineers: S3, Glue, Redshift, EMR, Kinesis, Lambda, CloudWatch"
  assume_role_policy = local.ec2_trust_policy
  tags               = local.common_tags
}

resource "aws_iam_role_policy_attachment" "data_engineer" {
  for_each = toset([
    "arn:aws:iam::aws:policy/AmazonS3FullAccess",
    "arn:aws:iam::aws:policy/AWSGlueConsoleFullAccess",
    "arn:aws:iam::aws:policy/AmazonRedshiftFullAccess",
    "arn:aws:iam::aws:policy/AmazonEMRFullAccessPolicy_v2",
    "arn:aws:iam::aws:policy/AmazonKinesisFullAccess",
    "arn:aws:iam::aws:policy/AWSLambda_FullAccess",
    "arn:aws:iam::aws:policy/CloudWatchLogsFullAccess",
  ])
  role       = aws_iam_role.data_engineer.name
  policy_arn = each.value
}

# GlueServiceRole
resource "aws_iam_role" "glue_service" {
  name               = "GlueServiceRole"
  description        = "Service role for AWS Glue: S3, CloudWatch Logs, Secrets Manager"
  assume_role_policy = local.glue_trust_policy
  tags               = local.common_tags
}

resource "aws_iam_role_policy_attachment" "glue_service" {
  for_each = toset([
    "arn:aws:iam::aws:policy/service-role/AWSGlueServiceRole",
    "arn:aws:iam::aws:policy/AmazonS3FullAccess",
    "arn:aws:iam::aws:policy/CloudWatchLogsFullAccess",
    "arn:aws:iam::aws:policy/SecretsManagerReadWrite",
  ])
  role       = aws_iam_role.glue_service.name
  policy_arn = each.value
}

# LambdaExecutionRole
resource "aws_iam_role" "lambda_execution" {
  name               = "LambdaExecutionRole"
  description        = "Execution role for Lambda: S3, DynamoDB, Kinesis, CloudWatch, Secrets Manager"
  assume_role_policy = local.lambda_trust_policy
  tags               = local.common_tags
}

resource "aws_iam_role_policy_attachment" "lambda_execution" {
  for_each = toset([
    "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole",
    "arn:aws:iam::aws:policy/AmazonS3FullAccess",
    "arn:aws:iam::aws:policy/AmazonDynamoDBFullAccess",
    "arn:aws:iam::aws:policy/AmazonKinesisFullAccess",
    "arn:aws:iam::aws:policy/SecretsManagerReadWrite",
  ])
  role       = aws_iam_role.lambda_execution.name
  policy_arn = each.value
}

# RedshiftServiceRole
resource "aws_iam_role" "redshift" {
  name               = "RedshiftIAMRole"
  description        = "Service role for Redshift to read S3 and write CloudWatch Logs"
  assume_role_policy = local.redshift_trust_policy
  tags               = local.common_tags
}

resource "aws_iam_role_policy_attachment" "redshift" {
  for_each = toset([
    "arn:aws:iam::aws:policy/AmazonS3FullAccess",
    "arn:aws:iam::aws:policy/CloudWatchLogsFullAccess",
  ])
  role       = aws_iam_role.redshift.name
  policy_arn = each.value
}

# AnalystReadOnlyRole
resource "aws_iam_role" "analyst_readonly" {
  name               = "AnalystReadOnlyRole"
  description        = "Read-only role for analysts: Redshift read, Athena, QuickSight, S3 read"
  assume_role_policy = local.ec2_trust_policy
  tags               = local.common_tags
}

resource "aws_iam_role_policy_attachment" "analyst_readonly" {
  for_each = toset([
    "arn:aws:iam::aws:policy/AmazonAthenaFullAccess",
    "arn:aws:iam::aws:policy/AmazonRedshiftReadOnlyAccess",
    "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess",
  ])
  role       = aws_iam_role.analyst_readonly.name
  policy_arn = each.value
}