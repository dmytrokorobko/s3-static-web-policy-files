#--------------------------------
# S3 bucket, upload files
#--------------------------------

resource "random_pet" "pet_name" {
  separator = "-"
}

locals {
  time_str = formatdate("YYYYMMDD-hhmmss", timestamp())
  s3_bucket_name = lower(join("-", [random_pet.pet_name.id, local.time_str]))
  files_list = ["index.html", "styles.css", "cat.jpg", "error.html"]
}

resource "aws_s3_bucket" "s3_bucket" {
   bucket = local.s3_bucket_name
   
   tags = {
     Name = "S3 bucket for web site"
   }
}

resource "aws_s3_bucket_ownership_controls" "ownership_controls" {
  bucket = aws_s3_bucket.s3_bucket.id
  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

resource "aws_s3_bucket_public_access_block" "public_access_block" {
  bucket = aws_s3_bucket.s3_bucket.id
  block_public_acls = false   
  block_public_policy = false
  ignore_public_acls = false
  restrict_public_buckets = false
}

#Either ACL public-read or policy
resource "aws_s3_bucket_acl" "acl" {
  depends_on = [ aws_s3_bucket_ownership_controls.ownership_controls, aws_s3_bucket_public_access_block.public_access_block ]
  bucket = aws_s3_bucket.s3_bucket.id
  acl = "public-read"
}

resource "aws_s3_bucket_versioning" "versioning" {
  bucket = aws_s3_bucket.s3_bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_object" "web_site_files_upload" {
  depends_on = [ aws_s3_bucket_versioning.versioning ]
  bucket = aws_s3_bucket.s3_bucket.id
  for_each = toset(local.files_list)
  key = each.value
  acl = "public-read"
  source = "${path.module}/website/${each.value}"
  etag = filemd5("${path.module}/website/${each.value}")
}

resource "aws_s3_bucket_website_configuration" "website_configuration" {
  depends_on = [ aws_s3_object.web_site_files_upload ]
  bucket = aws_s3_bucket.s3_bucket.id
  index_document {
    suffix = "index.html"
  }
  error_document {
    key = "error.html"
  }
}

#Either ACL public-read or policy
resource "aws_s3_bucket_policy" "allow_access_to_bucket_from_internet" {
  depends_on = [ aws_s3_bucket_public_access_block.public_access_block, aws_s3_bucket_acl.acl, aws_s3_bucket_ownership_controls.ownership_controls, aws_s3_bucket_website_configuration.website_configuration ]
  bucket = aws_s3_bucket.s3_bucket.id
  policy = data.aws_iam_policy_document.allow_access_to_bucket_from_internet.json
}

data "aws_iam_policy_document" "allow_access_to_bucket_from_internet" {
  statement {
    effect = "Allow"

    principals {      
      type = "*"      
      identifiers = ["*"]
    }

    actions = [
      "s3:GetObject"      
    ]

    resources = [
      "${aws_s3_bucket.s3_bucket.arn}/*"
    ]
  }
}