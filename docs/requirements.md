# 要件定義書：Terraform学習用クイズアプリ

- 作成日：2026-12-10
- ステータス：確定（v1.0）

## 1. 背景と目的

- 作成者はTerraform初学者（実務経験なし）。
- このアプリを作る過程で、**実務で使えるTerraformの力**を身につけ、成果を**ポートフォリオ**として公開する。
- アプリ自体は練習台で、アプリのインフラをすべてTerraformで構築・運用することが本当の学習対象。

### 前提スキル

| 項目 | レベル |
|---|---|
| Linuxコマンド | 約4年、十分に使える |
| Git | 約1年 |
| Bash | ある程度書ける |
| Kubernetes | 経験あり |
| C# / .NET Framework | 約1年 |
| Python | 少し書ける（実務経験はほぼなし） |
| Docker | 経験なし |
| AWS | アカウントあり、CLIは少し使った程度 |

### 制約

- 期間：2〜3か月、週5〜10時間
- 費用：基本は無料枠のみ、多くても**月1,000円以内**
- 利用者：自分のみ（リポジトリは公開）

## 2. アプリの要件

### 2.1 MVPの機能

| ID | 機能 | 内容 |
|---|---|---|
| F-1 | 選択式クイズ | Terraformの概念・コマンドに関する選択式問題を出題し、正誤と解説を表示する |
| F-2 | 学習履歴 | 回答結果を保存し、正答率・回答履歴を表示する |

### 2.2 後回しにする機能

- トピック別の解説ページ
- HCLの穴埋め・記述問題
- 認証（Cognito）

### 2.3 問題データ

- 問題は**Claudeが下書きし、自分で検証する**（検証そのものを学習の一部とする）。
- 問題はリポジトリ内のJSONで管理し、デプロイする。
- 既存の問題集からの転記はしない（著作権のため）。

## 3. システム構成

### 3.1 アーキテクチャ（サーバーレス）

```
[ブラウザ]
   │
   ├─▶ CloudFront ─(OAC)─▶ S3（HTML/JS/問題JSON）
   │
   └─▶ API Gateway ─▶ Lambda（Python）─▶ DynamoDB（回答履歴）
```

| 層 | 技術 |
|---|---|
| フロントエンド | ビルド工程のない素のHTML / JavaScript |
| 配信 | S3（非公開）＋ CloudFront（OAC） |
| API | API Gateway ＋ Lambda（Python、標準ライブラリとboto3のみ） |
| データ | DynamoDB（オンデマンド課金）：回答履歴だけを保存 |
| リージョン | ap-northeast-1（東京） |

### 3.2 採用しないもの

| 項目 | 理由 |
|---|---|
| ECS Fargate | 月数千円かかり、Dockerの学習も別途必要 |
| EKS | クラスター料金だけで予算を超える |
| 独自ドメイン（Route 53 / ACM） | 費用がかかる。CloudFrontが割り当てるドメインで十分 |
| 認証（MVP） | 扱うデータが自分の学習履歴だけでリスクが低い。発展フェーズでCognitoを追加する |

## 4. Terraformの要件

| ID | 項目 | 内容 |
|---|---|---|
| T-1 | ツール | Terraform（最新の1.x系）。`required_version`と`.terraform-version`で固定する |
| T-2 | state | S3バックエンド＋`use_lockfile`（ロックにDynamoDBは使わない） |
| T-3 | 初期構築 | state用S3バケットとBudgetsは、別の初期構築用構成（`bootstrap/`、stateはローカル）で作る |
| T-4 | 環境 | `envs/dev`・`envs/prod`のディレクトリで分割し、共通部分は`modules/`に置く |
| T-5 | 環境の運用 | devは使うときだけ`apply`し、終わったら`destroy`する。prodは常時稼働 |
| T-6 | Lambdaのパッケージング | Terraformの`archive_file`でzipを作る |
| T-7 | 品質 | `terraform fmt` / `validate` / tflint / trivy |

### 想定するディレクトリ構成

```
.
├── bootstrap/        # state用S3、Budgets（stateはローカル）
├── modules/          # フェーズ4で切り出す
│   ├── static_site/
│   └── api/
├── envs/
│   ├── dev/
│   └── prod/
├── app/
│   ├── frontend/     # HTML / JS
│   ├── lambda/       # Python
│   └── questions/    # 問題JSON
├── .github/workflows/
└── docs/
```

## 5. 非機能要件

### 5.1 セキュリティ

- AWSへのログインは**IAM Identity Center（SSO）**を使い、長期間有効なアクセスキーを作らない。
- GitHub ActionsからAWSへは**OIDC**で認証し、AWSのキーをGitHubに置かない。
- `.gitignore`でstate、`.terraform/`、秘密情報を含むtfvarsを除外する。
- S3バケットは非公開とし、CloudFrontのOAC経由でのみ配信する。
- IAMは最小権限にする。

### 5.2 費用

- 最初に**AWS Budgets**を作り、月500円と1,000円でメール通知する。
- 無料枠（Lambda、DynamoDB、CloudFrontには常時無料の枠がある）に収まる構成にする。
- devは使わないときは`destroy`しておく。

## 6. CI/CD

- GitHub Actions＋OIDCを使う。
- PR作成時：fmt / validate / tflint / trivy / `plan`（結果をPRに表示）
- mainへのマージ時：`apply`
- 導入はフェーズ5。それまでは手動で`plan`・`apply`する。

## 7. 開発の進め方

- **Terraformは自分で書く**。Claudeはレビューとヒントのみを担当する。
- アプリ側（Python・HTML/JS）はClaudeに多めに任せてよい。
- 自分でブランチを切って書き、PRを出し、Claudeにレビューを依頼する。

## 8. 学習フェーズ

| # | フェーズ | 目安 | 主な学習項目 | 完了条件 |
|---|---|---|---|---|
| 1 | 基礎 | 1〜2週 | `init`/`plan`/`apply`/`destroy`、provider、変数、output、state | `bootstrap/`でstate用S3とBudgetsが作成できている |
| 2 | 静的サイト | 2週 | S3、CloudFront、OAC、バケットポリシー | CloudFrontのURLで画面が表示される |
| 3 | API | 2〜3週 | Lambda、API Gateway、DynamoDB、IAM、`archive_file` | クイズに回答でき、履歴が保存・表示される（MVP完成） |
| 4 | モジュール化と環境分割 | 1〜2週 | module、`envs/dev`・`envs/prod`、`moved`ブロック | dev・prodを独立して`apply`できる |
| 5 | CI/CD | 1〜2週 | GitHub Actions、OIDC、tflint、trivy | PRで`plan`、マージで`apply`が自動実行される |
| 6 | 発展 | 余裕があれば | Cognito、`import`、ドリフト検知 | 任意 |

最初からモジュールを作らず、フェーズ3まではベタ書きし、フェーズ4で自分でリファクタリングする。

## 9. 成果物（ポートフォリオ）

`docs/`に以下を残す。

- 構成図
- 設計判断の記録（簡易ADR）：なぜその設計にしたか
- 学習ログ：つまずいた点と、その解決方法
- README：概要、構成、セットアップ手順
