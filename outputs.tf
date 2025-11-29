output "region" {
  description = "The AWS region in use"
  value       = var.region
}

output "s3_bucket_name" {
  description = "Random generated S3 bucket name"
  value = local.s3_bucket_name
}

output "website_link" {
  description = "Website link"
  value = "http://${aws_s3_bucket_website_configuration.website_configuration.website_endpoint}"
}