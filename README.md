# terraform-practice

Terraform 学習用クイズアプリ。アプリ自体を題材に、インフラをすべて Terraform（AWS）で構築・運用しながら学ぶ。

コードは Claude が書き、私は構成の選択・PR レビュー・`plan` を読んだ `apply` の判断を担当して、Terraform の**判断力**を身につける。

- 要件定義：[docs/requirements.md](docs/requirements.md)
- 現在のフェーズ：[フェーズ1 基礎](docs/phase1.md)
- 設計判断：[docs/adr/](docs/adr/)
- 学習ログ：[docs/learning-log.md](docs/learning-log.md)

## 構成（予定）

```
CloudFront ─(OAC)─▶ S3（画面・問題JSON）
API Gateway ─▶ Lambda（Python）─▶ DynamoDB（回答履歴）
```

## ディレクトリ

| パス | 内容 |
|---|---|
| `bootstrap/` | state 用 S3・予算アラート（state はローカル） |
| `modules/` | 共通モジュール（フェーズ4〜） |
| `envs/dev`, `envs/prod` | 環境ごとのルート構成（フェーズ2〜） |
| `app/` | フロントエンド・Lambda・問題データ |
| `docs/` | 要件・手順・ADR・学習ログ |
