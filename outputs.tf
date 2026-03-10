###############################################################
# Outputs
###############################################################

output "redshift_role_arn" {
  description = "ARN of the Redshift IAM Role"
  value       = aws_iam_role.redshift.arn
}

output "redshift_role_name" {
  description = "Name of the Redshift IAM Role"
  value       = aws_iam_role.redshift.name
}

output "primary_namespace_name" {
  description = "Primary Redshift Serverless Namespace name"
  value       = aws_redshiftserverless_namespace.primary.namespace_name
}

output "primary_workgroup_name" {
  description = "Primary Redshift Serverless Workgroup name"
  value       = aws_redshiftserverless_workgroup.primary.workgroup_name
}

output "primary_endpoint" {
  description = "Primary Redshift Serverless endpoint"
  value       = "${aws_redshiftserverless_workgroup.primary.endpoint[0].address}:5439"
}

output "primary_admin_password_secret_arn" {
  description = "ARN of the AWS managed admin password secret for the primary namespace"
  value       = aws_redshiftserverless_namespace.primary.admin_password_secret_arn
}


