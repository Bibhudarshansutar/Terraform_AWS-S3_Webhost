terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.73.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "3.9.1"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}

resource "random_id" "rand_id" {
  byte_length = 8
}

resource "aws_s3_bucket" "project-bucket" {
  bucket ="webhost-${random_id.rand_id.hex}"
}

resource "aws_s3_bucket_public_access_block" "projectbucket" {
  bucket = aws_s3_bucket.project-bucket.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

resource "aws_s3_bucket_policy" "projectbucket" {
  bucket = aws_s3_bucket.project-bucket.id
  policy = jsonencode(
    {
    Version = "2012-10-17",
    Statement= [
        {
            Sid = "PublicReadGetObject",
            Effect = "Allow",
            Principal = "*",
            Action = "s3:GetObject",
            Resource = "arn:aws:s3:::webhost-4015a0e03e5eb311/*"
        }
    ]
}
  )
}

resource "aws_s3_bucket_website_configuration" "projectbucket" {
  bucket = aws_s3_bucket.project-bucket.id

  index_document {
    suffix = "index.html"
  }

  error_document {
    key = "error.html"
  }
}

resource "aws_s3_object" "index" {
  bucket = aws_s3_bucket.project-bucket.bucket
  source = "./index.html"
  key = "index.html"
  content_type = "text/html"
}

resource "aws_s3_object" "error" {
  bucket = aws_s3_bucket.project-bucket.bucket
  source = "./error.html"
  key = "error.html"
  content_type = "text/html"
}

resource "aws_s3_object" "style" {
  bucket = aws_s3_bucket.project-bucket.bucket
  source = "./style.css"
  key = "style.css"
  content_type = "text/css"
}

output "name" {
  value = random_id.rand_id.hex
}

output "endpointurl" {
  value = aws_s3_bucket_website_configuration.projectbucket.website_endpoint
}