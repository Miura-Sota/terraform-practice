# =============================================================
# main.tf : リソース定義
# =============================================================
# 課題 1-5 / 1-6
#
# TODO (1-5) state 保存用の S3 バケット
#   - aws_s3_bucket
#       バケット名は世界で一意。アカウントIDを含めると衝突しにくい
#       （data "aws_caller_identity" を調べてみよう）
#   - aws_s3_bucket_versioning              : バージョニングを有効化
#   - aws_s3_bucket_server_side_encryption_configuration : 暗号化
#   - aws_s3_bucket_public_access_block     : パブリックアクセスを全てブロック
#   - (任意) lifecycle { prevent_destroy = true } で誤削除を防ぐ
#
# TODO (1-6) 予算アラート
#   - aws_budgets_budget
#       月次 / COST / 上限 var.budget_limit_usd
#       notification を2つ：50%（≒500円）と100%（≒1,000円）の ACTUAL
#       通知先は var.budget_email
#
# ヒント:
#   - 1リソースずつ書いて plan → apply を繰り返すと理解しやすい
#   - S3 の設定が別リソースに分かれているのは AWS provider v4 以降の仕様
