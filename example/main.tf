###############################################################
# Example usage of the redshift-serverless module
# Uses existing VPC and Security Group
###############################################################

provider "aws" {
  region = "us-west-2"
}

# Reference your existing VPC and Security Group
data "aws_vpc" "existing" {
  id = "vpc-xxxxxxxxxxxxxxxxx"  # Replace with your VPC ID
}

data "aws_subnets" "existing" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.existing.id]
  }
}

data "aws_security_group" "existing" {
  id = "sg-xxxxxxxxxxxxxxxxx"  # Replace with your Security Group ID
}

module "redshift_serverless" {
  source = "./terraform-redshift-serverless"

  name               = "my-redshift"
  database_name      = "dev"
  base_rpu           = 32
  subnet_ids         = data.aws_subnets.existing.ids
  security_group_ids = [data.aws_security_group.existing.id]

  tags = {
    Environment = "dev"
    Project     = "redshift-immersion"
    ManagedBy   = "terraform"
  }
}

###############################################################
# Outputs
###############################################################

output "primary_endpoint" {
  value = module.redshift_serverless.primary_endpoint
}

output "redshift_role_arn" {
  value = module.redshift_serverless.redshift_role_arn
}

output "admin_password_secret_arn" {
  description = "ARN of the AWS managed admin password secret"
  value       = module.redshift_serverless.primary_admin_password_secret_arn
}
