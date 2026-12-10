# =============================================================
# versions.tf : Terraform 本体と provider のバージョンを固定する
# =============================================================
# 課題 1-3（docs/phase1.md 参照）
#
# TODO:
#   - terraform ブロックを書く
#     - required_version : 自分が入れた Terraform のバージョンに合わせる
#     - required_providers : hashicorp/aws を指定する
#   - provider "aws" ブロックを書く
#     - region は ap-northeast-1
#     - default_tags で全リソースに共通タグ（例: Project, ManagedBy）を付ける
#
# ヒント:
#   - bootstrap の state はローカルに置く（backend ブロックは書かない）
#   - バージョン指定の演算子 "~>" の意味を調べておくこと
