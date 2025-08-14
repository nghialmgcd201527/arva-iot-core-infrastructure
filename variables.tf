variable "project" {
  description = "Tên dự án để đặt prefix cho resource"
  type        = string
  default     = "arva"
}

variable "region" {
  description = "AWS region"
  type        = string
  default     = "ap-southeast-1"
}

variable "telemetry_topic_filter" {
  description = "Topic filter cho telemetry trong IoT Rule"
  type        = string
  default     = "vehicles/+/telemetry"
}

variable "vehicle_events_topic_filter" {
  description = "Topic filter cho vehicle events trong IoT Rule"
  type        = string
  default     = "vehicles/+/events"
}

variable "s3_bucket_suffix" {
  description = "Chuỗi đảm bảo unique cho bucket (ví dụ: arva123)"
  type        = string
}
