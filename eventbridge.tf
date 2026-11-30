
# Get the current AWS account ID
data "aws_caller_identity" "current" {}

# EventBridge rule to capture GuardDuty findings
resource "aws_cloudwatch_event_rule" "guardduty_findings" {
  name        = "guardduty-findings-to-sns"
  description = "Capture Amazon GuardDuty security findings"

  event_pattern = jsonencode({
    source        = ["aws.guardduty"]
    "detail-type" = ["GuardDuty Finding"]
  })
}

# Allow EventBridge to publish messages to the existing SNS topic
data "aws_iam_policy_document" "guardduty_sns_policy" {
  statement {
    sid    = "AllowAccountOwner"
    effect = "Allow"

    principals {
      type = "AWS"
      identifiers = [
        "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
      ]
    }

    actions = [
      "SNS:AddPermission",
      "SNS:DeleteTopic",
      "SNS:GetDataProtectionPolicy",
      "SNS:GetTopicAttributes",
      "SNS:ListSubscriptionsByTopic",
      "SNS:ListTagsForResource",
      "SNS:Publish",
      "SNS:PutDataProtectionPolicy",
      "SNS:RemovePermission",
      "SNS:SetTopicAttributes",
      "SNS:Subscribe"
    ]

    resources = [aws_sns_topic.monitoring_alerts.arn]
  }

  statement {
    sid    = "AllowEventBridgePublish"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["events.amazonaws.com"]
    }

    actions   = ["SNS:Publish"]
    resources = [aws_sns_topic.monitoring_alerts.arn]

    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"
      values   = [aws_cloudwatch_event_rule.guardduty_findings.arn]
    }
  }
}

# Apply permissions to the existing SNS topic
resource "aws_sns_topic_policy" "guardduty_sns_policy" {
  arn    = aws_sns_topic.monitoring_alerts.arn
  policy = data.aws_iam_policy_document.guardduty_sns_policy.json
}

# Send GuardDuty findings to SNS
resource "aws_cloudwatch_event_target" "guardduty_to_sns" {
  rule      = aws_cloudwatch_event_rule.guardduty_findings.name
  target_id = "GuardDuty-SNS-Target"
  arn       = aws_sns_topic.monitoring_alerts.arn

  depends_on = [
    aws_sns_topic_policy.guardduty_sns_policy
  ]
}
