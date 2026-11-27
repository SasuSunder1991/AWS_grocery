
# ==========================================
# GroceryMate - CloudWatch Dashboard
# ==========================================

resource "aws_cloudwatch_dashboard" "grocerymate" {
  dashboard_name = "GroceryMate-Monitoring"

  dashboard_body = jsonencode({
    widgets = [

      # ======================================
      # 1. EC2 - CPU-Auslastung
      # ======================================
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6

        properties = {
          title  = "EC2 CPU-Auslastung"
          region = "eu-central-1"
          period = 300
          stat   = "Average"
          view   = "timeSeries"

          metrics = [
            [
              "AWS/EC2",
              "CPUUtilization",
              "InstanceId",
              "i-0cc9459736d63d6af"
            ]
          ]
        }
      },

      # ======================================
      # 2. EC2 - RAM-Auslastung
      # ======================================
      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 12
        height = 6

        properties = {
          title  = "EC2 RAM-Auslastung"
          region = "eu-central-1"
          period = 300
          stat   = "Average"
          view   = "timeSeries"

          metrics = [
            [
              "CWAgent",
              "mem_used_percent",
              "InstanceId",
              "i-0cc9459736d63d6af"
            ]
          ]
        }
      },

      # ======================================
      # 3. RDS - Datenbankzustand
      # ======================================
      {
        type   = "metric"
        x      = 0
        y      = 6
        width  = 12
        height = 6

        properties = {
          title  = "RDS - Datenbankzustand"
          region = "eu-central-1"
          period = 300
          stat   = "Average"
          view   = "timeSeries"

          metrics = [
            [
              "AWS/RDS",
              "DatabaseConnections",
              "DBInstanceIdentifier",
              "grocerymate-rds"
            ],
            [
              "AWS/RDS",
              "FreeStorageSpace",
              "DBInstanceIdentifier",
              "grocerymate-rds",
              {
                yAxis = "right"
              }
            ]
          ]
        }
      },

      # ======================================
      # 4. GroceryMate - Anwendungsfehler
      # ======================================
      {
        type   = "metric"
        x      = 12
        y      = 6
        width  = 12
        height = 6

        properties = {
          title  = "GroceryMate - Anwendungsfehler"
          region = "eu-central-1"
          period = 300
          stat   = "Sum"
          view   = "timeSeries"

          metrics = [
            [
              "GroceryMate/AppMetrics",
              "ApplicationErrorCount"
            ]
          ]
        }
      },
         # ======================================
      # 5. ALB - Anfragen und 5xx-Fehler
      # ======================================
      {
        type   = "metric"
        x      = 0
        y      = 12
        width  = 12
        height = 6

        properties = {
          title  = "ALB - Anfragen und 5xx-Fehler"
          region = "eu-central-1"
          period = 300
          stat   = "Sum"
          view   = "timeSeries"

          metrics = [
            [
              "AWS/ApplicationELB",
              "RequestCount",
              "LoadBalancer",
              aws_lb.grocerymate.arn_suffix
            ],
            [
              "AWS/ApplicationELB",
              "HTTPCode_ELB_5XX_Count",
              "LoadBalancer",
              aws_lb.grocerymate.arn_suffix
            ],
            [
              "AWS/ApplicationELB",
              "HTTPCode_Target_5XX_Count",
              "LoadBalancer",
              aws_lb.grocerymate.arn_suffix
            ]
          ]
        }
      },

      # ======================================
      # 6. Target Group - Gesunde Hosts
      # ======================================
      {
        type   = "metric"
        x      = 12
        y      = 12
        width  = 12
        height = 6

        properties = {
          title  = "Target Group - Healthy und Unhealthy"
          region = "eu-central-1"
          period = 300
          stat   = "Average"
          view   = "timeSeries"

          metrics = [
            [
              "AWS/ApplicationELB",
              "HealthyHostCount",
              "TargetGroup",
              aws_lb_target_group.grocerymate.arn_suffix,
              "LoadBalancer",
              aws_lb.grocerymate.arn_suffix
            ],
            [
              "AWS/ApplicationELB",
              "UnHealthyHostCount",
              "TargetGroup",
              aws_lb_target_group.grocerymate.arn_suffix,
              "LoadBalancer",
              aws_lb.grocerymate.arn_suffix
            ]
          ]
        }
      }

    ]
  })
}