
# ==========================================
# GroceryMate - SNS Benachrichtigungen
# ==========================================

# SNS Topic für CloudWatch-Alarme
resource "aws_sns_topic" "grocerymate_alerts" {
  name = "grocerymate-alerts"
}

# E-Mail-Abonnement
resource "aws_sns_topic_subscription" "grocerymate_email" {
  topic_arn = aws_sns_topic.grocerymate_alerts.arn
  protocol  = "email"
  endpoint  = "sapnaharvani@gmail.com"
}
