
# ==========================================
# GroceryMate - CloudWatch Alarms
# ==========================================

# 1. Hohe CPU-Auslastung
resource "aws_cloudwatch_metric_alarm" "high_cpu" {
  alarm_name          = "GroceryMate-High-CPU"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = 80

  dimensions = {
    InstanceId = "i-0cc9459736d63d6af"
  }

  alarm_actions      = [aws_sns_topic.grocerymate_alerts.arn]
  treat_missing_data = "notBreaching"
}

# 2. ALB 5xx-Fehler
resource "aws_cloudwatch_metric_alarm" "alb_5xx" {
  alarm_name          = "GroceryMate-ALB-5xx"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "HTTPCode_ELB_5XX_Count"
  namespace           = "AWS/ApplicationELB"
  period              = 300
  statistic           = "Sum"
  threshold           = 0

  dimensions = {
    LoadBalancer = aws_lb.grocerymate.arn_suffix
  }

  alarm_actions      = [aws_sns_topic.grocerymate_alerts.arn]
  treat_missing_data = "notBreaching"
}

# 3. Ungesunde Targets
resource "aws_cloudwatch_metric_alarm" "unhealthy_targets" {
  alarm_name          = "GroceryMate-Unhealthy-Targets"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "UnHealthyHostCount"
  namespace           = "AWS/ApplicationELB"
  period              = 60
  statistic           = "Maximum"
  threshold           = 0

  dimensions = {
    LoadBalancer = aws_lb.grocerymate.arn_suffix
    TargetGroup  = aws_lb_target_group.grocerymate.arn_suffix
  }

  alarm_actions      = [aws_sns_topic.grocerymate_alerts.arn]
  treat_missing_data = "notBreaching"
}

# 4. Eigene Fehlermetrik
resource "aws_cloudwatch_metric_alarm" "application_errors" {
  alarm_name          = "GroceryMate-Application-Errors"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "ApplicationErrorCount"
  namespace           = "GroceryMate/AppMetrics"
  period              = 300
  statistic           = "Sum"
  threshold           = 0

  alarm_actions      = [aws_sns_topic.grocerymate_alerts.arn]
  treat_missing_data = "notBreaching"
}



# namespace = Zu welchem AWS -Sevice die Messwerte gehören 
# evalution_periods = Wie Viel Zeiträume ausgewertet werden
# threhold = Grenzwert für den Alaram 
