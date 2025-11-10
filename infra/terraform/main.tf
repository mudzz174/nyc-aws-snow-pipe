provider "aws" {
  region = "us-east-1"
}

resource "aws_kinesis_stream" "orders_stream" {
  name        = "retail-orders-stream"
  shard_count = 1
}

resource "aws_s3_bucket" "raw_zone" {
  bucket = "etl-nyc-pipe-bronze"
}

resource "aws_s3_bucket" "silver_zone" {
  bucket = "etl-nyc-pipe-silver"
}

resource "aws_glue_job" "nyc_transform" {
  name     = "nyc-transform-job"
  role_arn = aws_iam_role.glue_role.arn
  command {
    name            = "glueetl"
    script_location = "s3://scripts-bucket/glue_transform.py"
    python_version  = "3"
  }
}
