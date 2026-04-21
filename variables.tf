###############################################################
# Variables
###############################################################

variable "name" {
  description = "Base name prefix for all resources"
  type        = string
  default     = "redshift-serverless"
}

variable "database_name" {
  description = "The name of the first database to be created when the namespace is created"
  type        = string
  default     = "dev"
  validation {
    condition     = can(regex("^([a-z]|[0-9])+$", var.database_name))
    error_message = "Database name must contain only lowercase letters and numbers."
  }
}

variable "kms_key_id" {
  description = "Optional KMS key ID to encrypt the managed admin password secret. Leave null to use AWS managed key."
  type        = string
  default     = null
}

variable "base_rpu" {
  description = "Base RPU for Redshift Serverless Workgroup (must be a multiple of 4, between 4 and 512)"
  type        = number
  default     = 32
  validation {
    condition     = var.base_rpu >= 4 && var.base_rpu <= 512 && var.base_rpu % 4 == 0
    error_message = "base_rpu must be a multiple of 4 between 4 and 512."
  }
}

variable "subnet_ids" {
  description = "List of existing subnet IDs to use for the Redshift Serverless workgroups"
  type        = list(string)
}

variable "security_group_ids" {
  description = "List of existing security group IDs to attach to the Redshift Serverless workgroups"
  type        = list(string)
}

variable "tags" {
  description = "A map of tags to apply to all resources"
  type        = map(string)
  default     = {}
}

variable "s3_bucket_arns" {
  description = "List of S3 bucket ARNs that Redshift needs access to"
  type        = list(string)
  default     = []
}

variable "require_ssl" {
  description = "Require SSL for all connections to the Redshift Serverless workgroup"
  type        = bool
  default     = true
}

variable "enhanced_vpc_routing" {
  description = "Enable enhanced VPC routing to route traffic through VPC instead of the internet"
  type        = bool
  default     = true
}
variable "config_parameters" {
  description = "List of Redshift Serverless config parameters"
  type = list(object({
    parameter_key   = string
    parameter_value = string
  }))
  default = []
}
