terraform {
  # D1-1: 本体のバージョンを固定（ルートの .terraform-version と合わせる）
  required_version = "~> 1.17.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.75"
    }
  }

  # bootstrap の state はローカルに置く（backend ブロックは書かない）。
  # このディレクトリで作る S3 バケットが、他の環境の state 置き場になるため。
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project   = var.project
      ManagedBy = "terraform"
      Stack     = "bootstrap"
    }
  }
}
