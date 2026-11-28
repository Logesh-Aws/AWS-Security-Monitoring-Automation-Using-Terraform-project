
resource "aws_sns_topic" "monitoring_alerts" {

  name = "aws-monitoring-alerts"

  tags = {
    Environment = "Interview-Lab"
  }

}

resource "aws_sns_topic_subscription" "email_alert" {

  topic_arn = aws_sns_topic.monitoring_alerts.arn

  protocol = "email"

  endpoint = var.alert_email

}
