# Receipts bucket: only its public access block is managed here.
# The bucket itself stays in the novapay CloudFormation stack (never declared or imported in Terraform).

import {
  to = aws_s3_bucket_public_access_block.receipts
  id = "novapay-receipts-████████████"
}

resource "aws_s3_bucket_public_access_block" "receipts" {
  bucket = "novapay-receipts-████████████"

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
