# Role cho IoT Rules Engine
resource "aws_iam_role" "iot_rule_role" {
  name               = "${local.name_prefix}-iot-rule-role"
  assume_role_policy = data.aws_iam_policy_document.iot_assume.json
}

data "aws_iam_policy_document" "iot_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals { 
        type = "Service"
        identifiers = ["iot.amazonaws.com"] 
    }
  }
}

resource "aws_iam_role_policy" "iot_rule_policy" {
  name   = "${local.name_prefix}-iot-rule-policy"
  role   = aws_iam_role.iot_rule_role.id
  policy = data.aws_iam_policy_document.iot_rule_policy.json
}

data "aws_iam_policy_document" "iot_rule_policy" {
  statement {
    sid     = "SQS"
    actions = ["sqs:SendMessage"]
    resources = [aws_sqs_queue.vehicle_events.arn]
  }
  statement {
    sid     = "Firehose"
    actions = ["firehose:PutRecord","firehose:PutRecordBatch"]
    resources = [aws_kinesis_firehose_delivery_stream.telemetry_to_s3.arn]
  }
}

# IoT Topic Rule: telemetry → Firehose
resource "aws_iot_topic_rule" "telemetry_to_firehose" {
  name        = "${local.name_prefix}-rule-telemetry"
  description = "Route telemetry to Firehose -> S3"
  enabled     = true
  sql         = "SELECT * FROM '${var.telemetry_topic_filter}'"
  sql_version = "2016-03-23"

  firehose {
    delivery_stream_name = aws_kinesis_firehose_delivery_stream.telemetry_to_s3.name
    role_arn             = aws_iam_role.iot_rule_role.arn
    separator            = "\n"
  }
}

# IoT Topic Rule: vehicle events → SQS
resource "aws_iot_topic_rule" "events_to_sqs" {
  name        = "${local.name_prefix}-rule-events"
  description = "Route vehicle events to SQS"
  enabled     = true
  sql         = "SELECT * FROM '${var.vehicle_events_topic_filter}'"
  sql_version = "2016-03-23"

  sqs {
    queue_url  = aws_sqs_queue.vehicle_events.id
    role_arn   = aws_iam_role.iot_rule_role.arn
    use_base64 = false
  }
}
