resource "aws_dynamodb_table" "telemetry" {
  name         = "${local.name_prefix}-telemetry"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "deviceId"
  range_key    = "ts"

  attribute {
    name = "deviceId"
    type = "S"
  }
  attribute {
    name = "ts"
    type = "S"
  }
}
