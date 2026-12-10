# フェーズ1：基礎（目安 1〜2週）

## ゴール

- `bootstrap/` で **state用S3バケット** と **予算アラート（AWS Budgets）** を自分で書いて作成する
- `init` / `plan` / `apply` / `destroy` と state の役割を説明できる

## 完了条件

- [ ] `bootstrap/` を `apply` し、S3バケットとBudgetsが作成できている
- [ ] Budgets の確認メールが届いている（届かない場合は迷惑メールを確認）
- [ ] 一度 Budgets だけを `destroy` → 再 `apply` できた
- [ ] 学習ログ（`docs/learning-log.md`）にフェーズ1の記録を書いた
- [ ] PR を出して Claude のレビューを受けた

---

## 0. 事前準備（手作業）

### 0-1. ツールのインストール
- [ ] Terraform（公式手順。バージョン管理するなら `tfenv` か `mise` が便利）
- [ ] AWS CLI v2
- [ ] `terraform version` / `aws --version` で確認

### 0-2. IAM Identity Center（SSO）の設定
長期のアクセスキーを作らないための設定。**ルートユーザーで普段作業しない**こと。

- [ ] ルートユーザーに MFA を設定
- [ ] AWS Organizations を有効化（無料。Identity Center を AWS アカウントのアクセスに使うには組織インスタンスが必要）
- [ ] IAM Identity Center を有効化（リージョンは東京）
- [ ] ユーザーを作成し、許可セット `AdministratorAccess` を自分のアカウントに割り当て
  - 学習用なので Admin で開始。最小権限はフェーズ5（CI用ロール）で扱う
- [ ] ローカルで設定してログイン
  ```bash
  aws configure sso          # プロファイル名は例えば tf-quiz
  aws sso login --profile tf-quiz
  aws sts get-caller-identity --profile tf-quiz
  export AWS_PROFILE=tf-quiz # Terraform もこのプロファイルを使う
  ```

### 0-3. 作業ブランチ
```bash
git switch main && git pull
git switch -c phase1-bootstrap
```

---

## 1. 課題

ひな形のコメント（`TODO`）に沿って書く。**答えを検索する前に、まず公式ドキュメント（Terraform Registry の aws provider）を読むこと。**

| # | 課題 | ファイル | 学ぶこと |
|---|---|---|---|
| 1-1 | 使う Terraform のバージョンを決め、ルートに `.terraform-version` を作る | `.terraform-version` | バージョン固定 |
| 1-2 | `terraform fmt` / `validate` を実行できるようにする | — | 基本コマンド |
| 1-3 | `terraform` ブロックと `provider` ブロック | `versions.tf` | provider、バージョン制約、`.terraform.lock.hcl` |
| 1-4 | 変数定義と `terraform.tfvars` | `variables.tf` | variable、型、validation |
| 1-5 | state 用 S3 バケット | `main.tf` | resource、data source、参照式 |
| 1-6 | 予算アラート | `main.tf` | ネストしたブロック |
| 1-7 | output | `outputs.tf` | output |

### 進め方（1リソースごとに繰り返す）
```bash
cd bootstrap
terraform init        # 初回と provider を変えたとき
terraform fmt
terraform validate
terraform plan        # 何が作られるか必ず読む
terraform apply
terraform state list  # state に何が記録されたか見る
```

---

## 2. 理解度チェック（学習ログに自分の言葉で答える）

1. `terraform.tfstate` には何が書かれていて、なぜ Git に入れてはいけないのか
2. `.terraform.lock.hcl` は何のためのファイルで、Git に入れるべきか
3. `plan` の出力の `+` / `~` / `-` / `-/+` はそれぞれ何を意味するか
4. bootstrap だけ state をローカルにするのはなぜか（鶏と卵の問題）
5. AWS コンソールで手動でタグを変えてから `plan` すると何が起きるか（実際に試す）
6. `prevent_destroy` を付けたリソースを `destroy` しようとすると何が起きるか

---

## 3. 注意

- `bootstrap/terraform.tfstate` は **ローカルにしかない**。消すと Terraform から管理できなくなるので、
  Git 管理外のどこか（例: 個人のクラウドストレージ）にバックアップしておく
- `terraform.tfvars` にはメールアドレスが入るのでコミットしない（`.gitignore` 済み）
- Budgets の金額は USD。1ドル≒140〜150円で換算する
- 詰まったら：エラーメッセージ全文と、何をしようとしたかを学習ログに書いてから Claude に聞く

## 4. レビュー依頼のしかた

PR を出したら、Claude に「phase1 の PR をレビューして」と依頼する。
レビュー観点：セキュリティ（公開設定・暗号化）、命名、変数化の妥当性、fmt。
