# Construct bucket name from wordpress_instance_name, environment, and account_id
locals {
  bucket_name = "backup-${var.wordpress_instance_name}-${var.environment}-${var.account_id}"
}

# Create S3 bucket for WordPress backups
resource "aws_s3_bucket" "backup" {
  bucket        = local.bucket_name
  force_destroy = true

  tags = merge(
    var.tags,
    {
      Name        = local.bucket_name
      Environment = var.environment
      Purpose     = "WordPress Updraft Backups"
    }
  )
}

# Enable versioning for the bucket
resource "aws_s3_bucket_versioning" "backup" {
  bucket = aws_s3_bucket.backup.id

  versioning_configuration {
    status = var.enable_versioning ? "Enabled" : "Disabled"
  }
}

# IAM user for WordPress Updraft plugin
resource "aws_iam_user" "backup" {
  name = "backup-${var.wordpress_instance_name}-${var.environment}-user"
  path = "/"

  tags = merge(
    var.tags,
    {
      Name        = "backup-${var.wordpress_instance_name}-${var.environment}-user"
      Environment = var.environment
      Purpose     = "WordPress Updraft Backups"
    }
  )
}

# IAM access key for the user (no console access)
resource "aws_iam_access_key" "backup" {
  user = aws_iam_user.backup.name
}

# IAM policy for WordPress Updraft plugin
# Allows write operations to the specific backup bucket
resource "aws_iam_user_policy" "backup" {
  name = "backup-${var.wordpress_instance_name}-${var.environment}-policy"
  user = aws_iam_user.backup.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:ListBucket",
          "s3:GetBucketLocation",
          "s3:ListBucketMultipartUploads"
        ]
        Resource  = aws_s3_bucket.backup.arn
        Condition = {}
      },
      {
        Effect = "Allow"
        Action = [
          "s3:AbortMultipartUpload",
          "s3:DeleteObject",
          "s3:DeleteObjectVersion",
          "s3:GetObject",
          "s3:GetObjectAcl",
          "s3:GetObjectVersion",
          "s3:GetObjectVersionAcl",
          "s3:PutObject",
          "s3:PutObjectAcl",
          "s3:PutObjectVersionAcl"
        ]
        Resource  = "${aws_s3_bucket.backup.arn}/*"
        Condition = {}
      },
      {
        Effect    = "Allow"
        Action    = "s3:ListAllMyBuckets"
        Resource  = "*"
        Condition = {}
      }
    ]
  })
}
