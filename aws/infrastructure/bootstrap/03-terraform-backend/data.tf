data "aws_iam_policy_document" "tf_state" {
  dynamic "statement" {
    for_each = var.state_access_accounts
    content {
      sid       = "${title(statement.key)}List"
      actions   = ["s3:ListBucket"]
      resources = [aws_s3_bucket.tf_state.arn]


      principals {
        type        = "AWS"
        identifiers = ["arn:aws:iam::${statement.value}:root"]
      }
      condition {
        test     = "StringLike"
        variable = "s3:prefix"
        values   = ["${statement.key}/*"]
      }
      condition {
        test     = "ArnLike"
        variable = "aws:PrincipalArn"
        values   = local.state_principals[statement.key]
      }
    }
  }

  dynamic "statement" {
    for_each = var.state_access_accounts
    content {
      sid       = "${title(statement.key)}ReadWrite"
      actions   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
      resources = ["${aws_s3_bucket.tf_state.arn}/${statement.key}/*"]

      principals {
        type        = "AWS"
        identifiers = ["arn:aws:iam::${statement.value}:root"]
      }
      condition {
        test     = "ArnLike"
        variable = "aws:PrincipalArn"
        values   = local.state_principals[statement.key]
      }
    }
  }
}