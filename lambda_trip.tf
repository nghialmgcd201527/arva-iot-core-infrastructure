data "archive_file" "trip_zip" {
  type        = "zip"
  source_file = "${path.module}/lambda/trip_processing.py"
  output_path = "${path.module}/lambda/trip_processing.zip"
}

resource "aws_lambda_function" "trip_processing" {
  function_name = "${local.name_prefix}-trip-processing"
  role          = aws_iam_role.lambda_role.arn
  handler       = "trip_processing.lambda_handler"
  runtime       = "python3.12"
  filename      = data.archive_file.trip_zip.output_path
  timeout       = 60
}

resource "aws_lambda_event_source_mapping" "sqs_to_trip_lambda" {
  event_source_arn = aws_sqs_queue.vehicle_events.arn
  function_name    = aws_lambda_function.trip_processing.arn
  batch_size       = 10
}
