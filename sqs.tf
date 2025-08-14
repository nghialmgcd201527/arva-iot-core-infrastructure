resource "aws_sqs_queue" "vehicle_events" {
  name                         = "${local.name_prefix}-vehicle-events.fifo"
  fifo_queue                   = true
  content_based_deduplication  = true
  visibility_timeout_seconds   = 60
}
