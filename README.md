# AWS WordPress Backup IAM S3 Terraform Module

This Terraform module creates an S3 bucket and IAM user with appropriate permissions for WordPress Updraft Plus plugin backups. The IAM user has programmatic access only (no console login) and is configured with minimal permissions to write backups to the S3 bucket.

## Features

- Creates an S3 bucket with a standardized naming convention: `backup-<wordpress_instance_name>-<environment>-<account_id>`
- Creates an IAM user with programmatic access only (no console login)
- Configures IAM policy allowing WordPress Updraft plugin to write to the bucket
- Enables S3 bucket versioning (configurable)
- Outputs IAM credentials for use with WordPress Updraft plugin

## Usage

### Basic Example

```hcl
module "wordpress_backup" {
  source = "./aws-wpbackup-iam-s3-tf"

  wordpress_instance_name = "mywebsite"
  account_id    = "123456789012"
  environment   = "prod"
}
```

### Advanced Example

```hcl
module "wordpress_backup" {
  source = "./aws-wpbackup-iam-s3-tf"

  wordpress_instance_name    = "mywebsite"
  account_id       = "123456789012"
  environment      = "prod"
  enable_versioning = true

  tags = {
    Project     = "WordPress"
    ManagedBy   = "Terraform"
    CostCenter  = "Engineering"
  }
}
```

### Terragrunt Example

Since you're using Terragrunt, you can pass the environment from your locals:

```hcl
# terragrunt.hcl
locals {
  environment = "prod"
}

terraform {
  source = "../../modules/aws-wpbackup-iam-s3-tf"
}

inputs = {
  wordpress_instance_name    = "mywebsite"
  account_id       = "123456789012"
  environment      = local.environment  # Pass from Terragrunt locals
  enable_versioning = true

  tags = {
    Environment = local.environment
    ManagedBy   = "Terragrunt"
  }
}
```

### Using the Outputs

After applying the Terraform configuration, you can retrieve the credentials:

```hcl
# Get the access key ID
terraform output access_key_id

# Get the secret access key (sensitive)
terraform output -raw secret_access_key

# Get the bucket name
terraform output bucket_name
```

## Requirements

| Name      | Version |
| --------- | ------- |
| terraform | >= 1.0  |
| aws       | ~> 5.0  |

## Providers

| Name | Version |
| ---- | ------- |
| aws  | ~> 5.0  |

## Resources Created

- `aws_s3_bucket.backup` - S3 bucket for storing backups
- `aws_s3_bucket_versioning.backup` - Versioning configuration
- `aws_iam_user.backup` - IAM user for programmatic access
- `aws_iam_access_key.backup` - Access key for the IAM user
- `aws_iam_user_policy.backup` - Policy allowing S3 operations on the bucket

## Inputs

| Name                    | Description                                                                                                                                                                          | Type          | Default | Required |
| ----------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ------------- | ------- | :------: |
| wordpress_instance_name | Name of the WordPress instance (used in bucket and resource naming). Must contain only lowercase letters, numbers, and hyphens.                                                      | `string`      | n/a     |   yes    |
| account_id              | AWS account ID (12 digits). Used in bucket naming.                                                                                                                                   | `string`      | n/a     |   yes    |
| environment             | Environment name (e.g., dev, staging, prod) - used for tagging and resource naming. Can be passed from Terragrunt locals. Must contain only lowercase letters, numbers, and hyphens. | `string`      | n/a     |   yes    |
| enable_versioning       | Enable versioning on the S3 bucket                                                                                                                                                   | `bool`        | `true`  |    no    |
| tags                    | A map of tags to assign to the resources                                                                                                                                             | `map(string)` | `{}`    |    no    |

## Outputs

| Name              | Description                                                                                |
| ----------------- | ------------------------------------------------------------------------------------------ |
| bucket_name       | Name of the S3 bucket created for backups                                                  |
| bucket_arn        | ARN of the S3 bucket                                                                       |
| iam_user_name     | Name of the IAM user created for backups                                                   |
| iam_user_arn      | ARN of the IAM user                                                                        |
| access_key_id     | AWS Access Key ID for the IAM user (use with WordPress Updraft plugin) - **Sensitive**     |
| secret_access_key | AWS Secret Access Key for the IAM user (use with WordPress Updraft plugin) - **Sensitive** |
| s3_region         | AWS region where the S3 bucket is located                                                  |

## WordPress Updraft Plus Configuration

After applying this module, configure WordPress Updraft Plus with the following settings:

1. **Storage Type**: Amazon S3
2. **S3 Location**: Use the `bucket_name` output value
3. **S3 Access Key**: Use the `access_key_id` output value
4. **S3 Secret Key**: Use the `secret_access_key` output value
5. **S3 Region**: Use the `s3_region` output value

### Example Configuration Script

```bash
# Get the values
BUCKET_NAME=$(terraform output -raw bucket_name)
ACCESS_KEY=$(terraform output -raw access_key_id)
SECRET_KEY=$(terraform output -raw secret_access_key)
REGION=$(terraform output -raw s3_region)

# Use these values in your WordPress Updraft Plus settings
echo "Bucket: $BUCKET_NAME"
echo "Access Key: $ACCESS_KEY"
echo "Secret Key: $SECRET_KEY"
echo "Region: $REGION"
```

## IAM Permissions

The IAM policy consists of three statements:

### Statement 1: Bucket-Level Operations

These permissions apply to the bucket itself:

- `s3:ListBucket` - List objects in the bucket
- `s3:GetBucketLocation` - Get the bucket's region
- `s3:ListBucketMultipartUploads` - List in-progress multipart uploads

**Resource**: `arn:aws:s3:::backup-<wordpress_instance_name>-<environment>-<account_id>`

### Statement 2: Object-Level Operations

These permissions apply to objects within the bucket:

- `s3:PutObject` - Upload backup files
- `s3:PutObjectAcl` - Set ACL on uploaded objects
- `s3:PutObjectVersionAcl` - Set ACL on object versions
- `s3:GetObject` - Download/retrieve backup files
- `s3:GetObjectAcl` - Get ACL of objects
- `s3:GetObjectVersion` - Get object versions
- `s3:GetObjectVersionAcl` - Get ACL of object versions
- `s3:DeleteObject` - Delete backup files
- `s3:DeleteObjectVersion` - Delete object versions
- `s3:AbortMultipartUpload` - Abort multipart uploads

**Resource**: `arn:aws:s3:::backup-<wordpress_instance_name>-<environment>-<account_id>/*`

### Statement 3: List All Buckets

- `s3:ListAllMyBuckets` - List all buckets (required by some S3 clients)

**Resource**: `*`

The bucket-level and object-level permissions are scoped **only** to the specific S3 bucket created by this module, following the principle of least privilege.

## Security Features

- **No Console Access**: The IAM user cannot log into the AWS Console
- **Versioning**: Optional versioning to protect against accidental deletion
- **Least Privilege**: IAM policy grants only the minimum permissions needed
- **Force Destroy**: Bucket can be destroyed even if it contains objects (configurable)

## Bucket Naming Convention

The S3 bucket follows this naming pattern:

```
backup-<wordpress_instance_name>-<environment>-<account_id>
```

Example:

- WordPress Instance: `mywebsite`
- Environment: `prod`
- Account ID: `123456789012`
- Result: `backup-mywebsite-prod-123456789012`

The IAM user and policy names follow these patterns:

- **IAM User**: `backup-<wordpress_instance_name>-<environment>-user` (e.g., `backup-mywebsite-prod-user`)
- **IAM Policy**: `backup-<wordpress_instance_name>-<environment>-policy` (e.g., `backup-mywebsite-prod-policy`)

## Notes

- The bucket name is automatically constructed from `wordpress_instance_name`, `environment`, and `account_id`
- The bucket name must be globally unique across all AWS accounts
- IAM user and policy names are constructed from `wordpress_instance_name` and `environment` (not from the bucket name)
- All resource names use lowercase with hyphens for consistency
- Sensitive outputs (credentials) are marked as sensitive in Terraform
- The `environment` variable is required (no default) - you can pass it from Terragrunt locals
- The bucket has `force_destroy = true` enabled, allowing it to be destroyed even if it contains objects

## License

This module is provided as-is for use in your infrastructure.
