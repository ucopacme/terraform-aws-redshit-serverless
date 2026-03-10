# terraform-redshift-serverless

Terraform module to deploy AWS Redshift Serverless infrastructure, converted from the AWS Redshift Immersion Day CloudFormation template.

## Resources Created

| Resource | Description |
|---|---|
| `aws_vpc` | VPC with DNS support enabled |
| `aws_subnet` x3 | Public subnets across 3 AZs |
| `aws_internet_gateway` | Internet Gateway |
| `aws_route_table` | Route table with IGW route |
| `aws_security_group` | Self-referencing security group |
| `aws_iam_role` | RedshiftServerlessImmersionRole |
| `aws_redshiftserverless_namespace` | Primary namespace |
| `aws_redshiftserverless_workgroup` | Primary workgroup |
| `aws_redshiftserverless_namespace` | Consumer namespace (data sharing) |
| `aws_redshiftserverless_workgroup` | Consumer workgroup (data sharing) |
| `aws_secretsmanager_secret` | Redshift credentials secret |
| `aws_s3_bucket` | CSV file store bucket |
| `aws_s3_bucket` | Stage bucket |

## Usage

```hcl
module "redshift_serverless" {
  source = "./terraform-redshift-serverless"

  name           = "my-redshift"
  database_name  = "dev"
  admin_username = "awsuser"
  admin_password = "Awsuser123"
  base_rpu       = 32

  tags = {
    Environment = "dev"
    ManagedBy   = "terraform"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|---|---|---|---|---|
| `name` | Base name prefix for all resources | `string` | `redshift-serverless` | no |
| `database_name` | Name of the initial database | `string` | `dev` | no |
| `admin_username` | Admin username | `string` | `awsuser` | no |
| `admin_password` | Admin password | `string` | `Awsuser123` | yes (sensitive) |
| `base_rpu` | Base RPU for workgroup (32-512, multiples of 8) | `number` | `32` | no |
| `tags` | Tags to apply to all resources | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|---|---|
| `vpc_id` | VPC ID |
| `security_group_id` | Security Group ID |
| `redshift_role_arn` | IAM Role ARN |
| `primary_namespace_name` | Primary namespace name |
| `primary_workgroup_name` | Primary workgroup name |
| `primary_endpoint` | Primary endpoint address:port |
| `consumer_namespace_name` | Consumer namespace name |
| `consumer_workgroup_name` | Consumer workgroup name |
| `consumer_endpoint` | Consumer endpoint address:port |
| `s3_csv_bucket_name` | CSV S3 bucket name |
| `s3_stage_bucket_name` | Stage S3 bucket name |
| `secret_arn` | Secrets Manager secret ARN |
| `subnet_ids` | List of subnet IDs |

## Requirements

| Name | Version |
|---|---|
| terraform | >= 1.3.0 |
| aws provider | >= 5.0.0 |
| random provider | >= 3.0.0 |

## Notes

- The `admin_password` is sensitive — use AWS Secrets Manager or SSM Parameter Store in production instead of hardcoding it.
- `base_rpu` must be a multiple of 8 between 32 and 512.
- The EC2 instance and DMS replication instance from the original CloudFormation template are not included — add separately if needed for Labs 11, 12, and 18.
- The consumer cluster provisioned Redshift cluster from the original CFN is replaced with a serverless consumer workgroup.
