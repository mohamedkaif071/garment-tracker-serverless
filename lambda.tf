# The badge: says "a Lambda function may wear this role"
resource "aws_iam_role" "lambda" {
  name = "${var.project}-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "lambda.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

# The rules on the badge: only this one table, plus writing its own logs
resource "aws_iam_role_policy" "lambda" {
  name = "orders-table-access"
  role = aws_iam_role.lambda.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["dynamodb:PutItem", "dynamodb:GetItem", "dynamodb:Scan"]
        Resource = aws_dynamodb_table.orders.arn
      },
      {
        Effect   = "Allow"
        Action   = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"]
        Resource = "*"
      }
    ]
  })
}

# Terraform zips the code for us
data "archive_file" "lambda" {
  type        = "zip"
  source_file = "${path.module}/src/lambda_function.py"
  output_path = "${path.module}/build/function.zip"
}

# The worker's log folder. Managing it here means "terraform destroy" removes it too,
# and old messages are deleted after 14 days.
resource "aws_cloudwatch_log_group" "lambda" {
  name              = "/aws/lambda/${var.project}-fn"
  retention_in_days = 14
}

# The worker
resource "aws_lambda_function" "orders" {
  depends_on       = [aws_cloudwatch_log_group.lambda]
  function_name    = "${var.project}-fn"
  role             = aws_iam_role.lambda.arn
  runtime          = "python3.12"
  handler          = "lambda_function.lambda_handler"
  filename         = data.archive_file.lambda.output_path
  source_code_hash = data.archive_file.lambda.output_base64sha256

  environment {
    variables = {
      TABLE_NAME = aws_dynamodb_table.orders.name
    }
  }
}
