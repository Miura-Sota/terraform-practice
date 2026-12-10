# ADR-0002: state を S3 バックエンド＋use_lockfile で管理する

- 日付：2026-12-10
- ステータス：採用

## 背景
- ローカル state は消失・CI からの利用不可の問題がある
- Terraform 1.10 以降、S3 バックエンドは S3 のみでロック可能（`use_lockfile`）

## 決定
- 各環境（`envs/dev`・`envs/prod`）の state は S3 に置き、`use_lockfile = true` でロックする
- state 用バケット自体は `bootstrap/`（ローカル state）で作成する

## 検討した選択肢
| 選択肢 | 評価 |
|---|---|
| ローカル state | 手軽だが消失リスク、CI 不可 |
| S3 + DynamoDB ロック | 従来方式。DynamoDB テーブルが余分に必要 |
| S3 + use_lockfile | リソース最小。採用 |
| HCP Terraform | 便利だが AWS ネイティブの構成を学びたいので不採用 |

## 結果（トレードオフ）
- `bootstrap/` の state だけはローカルに残るため、手動でバックアップが必要
