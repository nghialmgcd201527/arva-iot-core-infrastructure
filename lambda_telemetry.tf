data "archive_file" "telemetry_zip" {
  type        = "zip"
  source_file = "${path.module}/lambda/telemetry_processing.py"
  output_path = "${path.module}/lambda/telemetry_processing.zip"
}

resource "aws_lambda_function" "telemetry_processing" {
  function_name = "${local.name_prefix}-telemetry-processing"
  role          = aws_iam_role.lambda_role.arn
  handler       = "telemetry_processing.lambda_handler"
  runtime       = "python3.12"
  filename      = data.archive_file.telemetry_zip.output_path
  timeout       = 30
  environment {
    variables = {
      TABLE_NAME = aws_dynamodb_table.telemetry.name
    }
  }
}

# Cho phép S3 invoke Lambda
resource "aws_lambda_permission" "allow_s3_invoke" {
  statement_id  = "AllowExecutionFromS3"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.telemetry_processing.function_name
  principal     = "s3.amazonaws.com"
  source_arn    = aws_s3_bucket.raw.arn
}

# Gắn S3 event → Lambda (lọc theo prefix của Firehose)
resource "aws_s3_bucket_notification" "raw_notifications" {
  bucket = aws_s3_bucket.raw.id

  lambda_function {
    lambda_function_arn = aws_lambda_function.telemetry_processing.arn
    events              = ["s3:ObjectCreated:*"]
    filter_prefix       = "telemetry/ingest/"
  }

  depends_on = [aws_lambda_permission.allow_s3_invoke]
}
