output "state_bucket_name" {
  description = "state 保存用 S3 バケット名（フェーズ2以降の backend 設定で使う）"
  value       = aws_s3_bucket.tfstate.bucket
}

output "state_bucket_region" {
  description = "state 保存用 S3 バケットのリージョン"
  value       = var.region
}
