###############################################################
# Redshift Serverless Infrastructure
###############################################################

###############################################################
# IAM Role
###############################################################
resource "aws_iam_role" "redshift" {
  name = "${var.name}-redshift-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = { Service = "redshift.amazonaws.com" }
        Action    = "sts:AssumeRole"
      },
      {
        Effect    = "Allow"
        Principal = { Service = "redshift-serverless.amazonaws.com" }
        Action    = "sts:AssumeRole"
      },
      {
        Effect    = "Allow"
        Principal = { Service = "sagemaker.amazonaws.com" }
        Action    = "sts:AssumeRole"
      },
      {
        Effect    = "Allow"
        Principal = { Service = "events.amazonaws.com" }
        Action    = "sts:AssumeRole"
      },
      {
        Effect    = "Allow"
        Principal = { Service = "scheduler.redshift.amazonaws.com" }
        Action    = "sts:AssumeRole"
      }
    ]
  })

  tags = var.tags
}

locals {
  managed_policies = [
    "arn:aws:iam::aws:policy/AWSGlueConsoleFullAccess",
    "arn:aws:iam::aws:policy/AmazonRedshiftFullAccess",
    "arn:aws:iam::aws:policy/AmazonSageMakerFullAccess",
    "arn:aws:iam::aws:policy/AmazonKinesisFullAccess",
    "arn:aws:iam::aws:policy/AmazonBedrockFullAccess",
  ]
}

resource "aws_iam_role_policy_attachment" "redshift" {
  for_each   = toset(local.managed_policies)
  role       = aws_iam_role.redshift.name
  policy_arn = each.value
}

resource "aws_iam_role_policy" "s3_access" {
  name = "${var.name}-s3-access"
  role = aws_iam_role.redshift.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:ListBucket",
          "s3:DeleteObject"
        ]
        Resource = flatten([
          var.s3_bucket_arns,
          [for arn in var.s3_bucket_arns : "${arn}/*"]
        ])
      }
    ]
  })
}

###############################################################
# Redshift Serverless - Primary Namespace & Workgroup
###############################################################
resource "aws_redshiftserverless_namespace" "primary" {
  namespace_name                   = "${var.name}-namespace"
  db_name                          = var.database_name
  manage_admin_password            = true
  admin_password_secret_kms_key_id = var.kms_key_id
  iam_roles                        = [aws_iam_role.redshift.arn]
  default_iam_role_arn             = aws_iam_role.redshift.arn
  tags                             = var.tags
}

resource "aws_redshiftserverless_workgroup" "primary" {
  namespace_name       = aws_redshiftserverless_namespace.primary.namespace_name
  workgroup_name       = "${var.name}-workgroup"
  base_capacity        = var.base_rpu
  publicly_accessible  = false
  subnet_ids           = var.subnet_ids
  security_group_ids   = var.security_group_ids
  enhanced_vpc_routing = var.enhanced_vpc_routing
  tags                 = var.tags

  # Dynamic config parameters
  dynamic "config_parameter" {
    for_each = var.config_parameters
    content {
      parameter_key   = config_parameter.value.parameter_key
      parameter_value = config_parameter.value.parameter_value
    }
  }

  depends_on = [aws_redshiftserverless_namespace.primary]
}




