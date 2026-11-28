
resource "aws_cloudwatch_metric_alarm" "ec2_high_cpu" {
  alarm_name          = "EC2-High-CPU-Alarm"
  comparison_operator = "GreaterThanThreshold"

  evaluation_periods = 2
  metric_name        = "CPUUtilization"
  namespace          = "AWS/EC2"

  period    = 300
  statistic = "Average"
  threshold = 80

  alarm_description = "EC2 CPU utilization exceeded 80%"

  dimensions = {
    InstanceId = aws_instance.monitoring_server.id
  }

  alarm_actions = [
    aws_sns_topic.monitoring_alerts.arn
  ]

  ok_actions = [
    aws_sns_topic.monitoring_alerts.arn
  ]
}
