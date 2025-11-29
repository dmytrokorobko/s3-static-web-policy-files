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
   depends_on = [ random_pet.pet_name ]
   bucket = local.s3_bucket_name
   
   tags = {
     Name = "S3 bucket for web site"
   }
}

resource "aws_s3_bucket_ownership_controls" "ownership_controls" {
   depends_on = [ aws_s3_bucket.s3_bucket ]
  bucket = aws_s3_bucket.s3_bucket.id
  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_public_access_block" "public_access_block" {
   depends_on = [ aws_s3_bucket_ownership_controls.ownership_controls ]
  bucket = aws_s3_bucket.s3_bucket.id
  block_public_acls = false   
  block_public_policy = false
  ignore_public_acls = false
  restrict_public_buckets = false
}

#Either ACL public-read or policy
resource "aws_s3_bucket_acl" "acl" {
   count = 0
  depends_on = [ aws_s3_bucket_ownership_controls.ownership_controls, aws_s3_bucket_public_access_block.public_access_block ]
  bucket = aws_s3_bucket.s3_bucket.id
  acl = "public-read"
}

resource "aws_s3_bucket_versioning" "versioning" {
   depends_on = [ aws_s3_bucket_public_access_block.public_access_block ]
  bucket = aws_s3_bucket.s3_bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}

#Either ACL public-read or policy
resource "aws_s3_bucket_policy" "allow_access_to_bucket_from_internet" {
  depends_on = [ aws_s3_bucket_versioning.versioning, data.aws_iam_policy_document.allow_access_to_bucket_from_internet ]
  bucket = aws_s3_bucket.s3_bucket.id
  policy = data.aws_iam_policy_document.allow_access_to_bucket_from_internet.json
}

data "aws_iam_policy_document" "allow_access_to_bucket_from_internet" {
  statement {
    sid = "Statement1"

    effect = "Allow"

    principals {      
      type = "AWS"      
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

resource "aws_s3_bucket_website_configuration" "website_configuration" { 
   depends_on = [ aws_s3_bucket_policy.allow_access_to_bucket_from_internet ]
  bucket = aws_s3_bucket.s3_bucket.id
  index_document {
    suffix = "index.html"
  }
  error_document {
    key = "error.html"
  }
}

resource "aws_s3_object" "web_site_files_upload" {
   depends_on = [ aws_s3_bucket_website_configuration.website_configuration ]
  bucket = aws_s3_bucket.s3_bucket.id
  for_each = toset(local.files_list)
  key = each.value
  #acl = "public-read"
  source = "${path.module}/website/${each.value}"
  etag = filemd5("${path.module}/website/${each.value}")

  #KEY POINT!!!!! otherwise loading blank page
  content_type = lookup(
   {
      "index.html" = "text/html"
      "error.html" = "text/html"
      "styles.css" = "text/css"
      "cat.jpg" = "image/jpeg"
   },
   each.value,
   "binary/octet-stream"
  )
}