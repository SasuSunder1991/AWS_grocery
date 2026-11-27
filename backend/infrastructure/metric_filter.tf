
resource "aws_cloudwatch_log_metric_filter" "grocerymate_errors" {
  name           = "GroceryMate-ErrorFilter"
  log_group_name = aws_cloudwatch_log_group.grocerymate.name

  pattern = "ERROR"

  metric_transformation {
    name      = "ApplicationErrorCount"
    namespace = "GroceryMate/AppMetrics"
    value     = "1"
  }
}
