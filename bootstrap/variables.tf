variable "project" {
  type        = string
  description = "プロジェクト名。リソース名の接頭辞に使う"
  default     = "tf-quiz"

  validation {
    condition     = can(regex("^[a-z0-9-]{3,20}$", var.project))
    error_message = "project は英小文字・数字・ハイフンの 3〜20 文字にしてください（S3 バケット名に使うため）。"
  }
}

variable "region" {
  type        = string
  description = "AWS リージョン"
  default     = "ap-northeast-1"
}

variable "budget_email" {
  type        = string
  description = "予算アラートの通知先メールアドレス"

  validation {
    condition     = can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", var.budget_email))
    error_message = "budget_email にはメールアドレスを指定してください。"
  }
}

variable "budget_limit_usd" {
  type        = number
  description = "月の予算上限（USD）。7 USD ≒ 1,000円"
  default     = 7
}

variable "state_noncurrent_days" {
  type        = number
  description = "古い state バージョンを保持する日数（D1-3）"
  default     = 90
}
