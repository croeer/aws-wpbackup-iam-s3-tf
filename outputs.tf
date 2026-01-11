output "bucket_name" {
  description = "Name of the S3 bucket created for backups"
  value       = aws_s3_bucket.backup.id
}

output "bucket_arn" {
  description = "ARN of the S3 bucket"
  value       = aws_s3_bucket.backup.arn
}

output "iam_user_name" {
  description = "Name of the IAM user created for backups"
  value       = aws_iam_user.backup.name
}

output "iam_user_arn" {
  description = "ARN of the IAM user"
  value       = aws_iam_user.backup.arn
}

output "access_key_id" {
  description = "AWS Access Key ID for the IAM user (use with WordPress Updraft plugin)"
  value       = aws_iam_access_key.backup.id
  sensitive   = true
}

output "secret_access_key" {
  description = "AWS Secret Access Key for the IAM user (use with WordPress Updraft plugin)"
  value       = aws_iam_access_key.backup.secret
  sensitive   = true
}

output "s3_region" {
  description = "AWS region where the S3 bucket is located"
  value       = aws_s3_bucket.backup.region
}
