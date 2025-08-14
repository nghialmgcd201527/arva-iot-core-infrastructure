output "raw_bucket" {
  value = aws_s3_bucket.raw.bucket
}
output "firehose_stream" {
  value = aws_kinesis_firehose_delivery_stream.telemetry_to_s3.name
}
output "vehicle_events_queue_url" {
  value = aws_sqs_queue.vehicle_events.id
}
output "telemetry_table" {
  value = aws_dynamodb_table.telemetry.name
}
output "iot_rules" {
  value = {
    telemetry_rule = aws_iot_topic_rule.telemetry_to_firehose.name
    events_rule    = aws_iot_topic_rule.events_to_sqs.name
  }
}
