# Create S3 bucket for WordPress backups
resource "aws_s3_bucket" "backup" {
  bucket        = var.bucket_name
  force_destroy = true

  tags = merge(
    var.tags,
    {
      Name        = var.bucket_name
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
  name = "${var.bucket_name}-user"
  path = "/"

  tags = merge(
    var.tags,
    {
      Name        = "${var.bucket_name}-user"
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
  name = "${var.bucket_name}-policy"
  user = aws_iam_user.backup.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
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
        Resource = [
          aws_s3_bucket.backup.arn,
          "${aws_s3_bucket.backup.arn}/*"
        ]
      }
    ]
  })
}
