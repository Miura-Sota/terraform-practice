# フェーズ1：基礎（目安 1〜2週）

> 方針（v1.1）：**コードはClaudeが書く。** 本人は「選ぶ・レビューする・plan を読んで apply を判断する」を担当する。
> 詳しくは [requirements.md の 7章](requirements.md#7-開発の進め方役割分担) を参照。

## ゴール

- `bootstrap/` の **state用S3バケット** と **予算アラート（AWS Budgets）** について、構成を自分で選び、理由を説明できる
- Claude が書いた PR をレビューし、`plan` の結果を読んで `apply` してよいか判断できる

## 完了条件

- [ ] 判断ポイント D1-1〜D1-5 を選び、理由を ADR か学習ログに残した
- [ ] Claude の PR をチェックリストに沿ってレビューし、質問か指摘を1つ以上した
- [ ] `plan` の出力を読み、作られるリソースを自分の言葉で説明してから `apply` した
- [ ] Budgets の確認メールが届いた（迷惑メールも確認）
- [ ] 理解度チェックに学習ログで答えた

---

## 0. 事前準備（本人の手作業）

### 0-1. ツールのインストール
- [ ] Terraform（バージョン管理するなら `tfenv` か `mise`）
- [ ] AWS CLI v2
- [ ] `terraform version` / `aws --version` で確認し、Terraform のバージョンを Claude に伝える

### 0-2. IAM Identity Center（SSO）の設定
長期のアクセスキーを作らないための設定。**ルートユーザーで普段作業しない**こと。

- [ ] ルートユーザーに MFA を設定
- [ ] AWS Organizations を有効化（無料。Identity Center で AWS アカウントにアクセスするには組織インスタンスが必要）
- [ ] IAM Identity Center を有効化（リージョンは東京）
- [ ] ユーザーを作成し、許可セット `AdministratorAccess` を自分のアカウントに割り当て
  - 学習用なので Admin で開始。最小権限はフェーズ5（CI 用ロール）で扱う
- [ ] ローカルで設定してログイン
  ```bash
  aws configure sso          # プロファイル名は例えば tf-quiz
  aws sso login --profile tf-quiz
  aws sts get-caller-identity --profile tf-quiz
  export AWS_PROFILE=tf-quiz # Terraform もこのプロファイルを使う
  ```

---

## 1. 判断ポイント（本人が選ぶ）

各項目で案を選び、**理由を一言**添えて Claude に伝える。➡️ は Claude の推奨。

| # | 判断すること | 選択肢 | ➡️ 推奨と理由 |
|---|---|---|---|
| D1-1 | Terraform のバージョン固定 | (a) `required_version` ＋ `.terraform-version` (b) `required_version` のみ | (a)：ツールで自動的に同じバージョンを使える |
| D1-2 | state バケットの誤削除対策 | (a) バージョニングのみ (b) バージョニング＋`prevent_destroy` (c) (b)＋MFA Delete | (b)：(c) はルートユーザー操作が必要で学習用には重い |
| D1-3 | 古い state バージョンの保持 | (a) 無期限 (b) 90日で削除 | (b)：費用は微小だが、ライフサイクル設定の練習になる |
| D1-4 | 暗号化 | (a) SSE-S3（無料） (b) SSE-KMS（鍵1つ月1ドル） | (a)：予算優先。KMS が必要になる場面は説明できるようにしておく |
| D1-5 | 予算アラート | (a) 実績 50%・100% (b) (a)＋予測 100% | (b)：月末を待たずに超過の兆候に気づける |

上限は月 7 USD（≒1,000円）で確定済み。

---

## 2. PR レビューのチェックリスト

Claude の PR を読むときに確認する。分からない行は遠慮なく質問する（質問も学習）。

- [ ] **公開設定**：S3 がパブリックになる設定が無いか（`public_access_block` の4項目）
- [ ] **暗号化・バージョニング**：D1-2〜D1-4 で選んだとおりか
- [ ] **秘密情報**：メールアドレスなどがコードに直書きされていないか（`tfvars` 経由か）
- [ ] **命名**：バケット名が一意になる工夫があるか
- [ ] **バージョン**：provider のバージョンが固定されているか。`.terraform.lock.hcl` がコミットされているか
- [ ] **差分の大きさ**：PR の説明と変更内容が一致しているか

---

## 3. plan の読み方と apply の判断

```bash
cd bootstrap
cp terraform.tfvars.example terraform.tfvars   # メールアドレスを書き換える
terraform init
terraform plan
```

`apply` の前に、次を**声に出して（または学習ログに）説明**する。

1. 作られるリソースはいくつで、それぞれ何か
2. `+` / `~` / `-` / `-/+` のどれが出ているか。`-` や `-/+` が出ていたら止まる
3. 想定と違う点は無いか（無ければ `terraform apply`）

---

## 4. 理解度チェック（学習ログに自分の言葉で答える）

1. `terraform.tfstate` には何が書かれていて、なぜ Git に入れてはいけないのか
2. `.terraform.lock.hcl` は何のためのファイルで、Git に入れるべきか
3. bootstrap だけ state をローカルに置くのはなぜか（鶏と卵の問題）
4. AWS コンソールで手動でタグを変えてから `plan` すると何が起きるか（実際に試す）
5. `prevent_destroy` を付けたリソースを `destroy` しようとすると何が起きるか
6. D1-4 で SSE-KMS が必要になるのはどんな場面か

---

## 5. 注意

- `bootstrap/terraform.tfstate` は**ローカルにしかない**。消すと Terraform で管理できなくなるので、Git 管理外の場所にバックアップする
- `terraform.tfvars` はコミットしない（`.gitignore` 済み）
- Budgets の金額は USD
- AWS への `apply` は本人だけが行う（Claude は実行しない）
