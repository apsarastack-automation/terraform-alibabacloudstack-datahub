variable "create_project" {
  description = "Whether to create a new DataHub project."
  type        = bool
  default     = true
}

variable "project_id" {
  description = "The ID of an existing DataHub project. If not set, a new project will be created."
  type        = string
  default     = ""
}

variable "project_name" {
  description = "The name of the DataHub project."
  type        = string
  default     = "tf-datahub-complete"
}

variable "project_comment" {
  description = "A brief description or comment about the DataHub project."
  type        = string
  default     = "DataHub project created by Terraform"
}

variable "project_vpc_ids" {
  description = "A set of VPC IDs that are allowed to access this DataHub project."
  type        = list(string)
  default     = []
}

variable "enable_topics" {
  description = "Whether to enable topic management."
  type        = bool
  default     = true
}

variable "topics" {
  description = "Map of topics to create."
  type = map(object({
    record_type            = optional(string, "TUPLE")
    shard_count            = optional(number, 1)
    life_cycle             = optional(number, 3)
    comment                = optional(string, "")
    expand_mode            = optional(bool, false)
    enable_schema_registry = optional(bool, false)
    record_schemas = optional(list(object({
      name       = string
      type       = string
      allow_null = optional(bool, false)
      comment    = optional(string, "")
    })), [])
  }))
  default = {
    "blob_topic" = {
      record_type = "BLOB"
      shard_count = 3
      life_cycle  = 7
      comment     = "BLOB topic for binary data"
    }
    "tuple_topic" = {
      record_type = "TUPLE"
      shard_count = 3
      life_cycle  = 7
      comment     = "TUPLE topic with schema"
      record_schemas = [
        {
          name       = "id"
          type       = "BIGINT"
          allow_null = false
          comment    = "Primary key"
        },
        {
          name       = "name"
          type       = "STRING"
          allow_null = true
          comment    = "Name field"
        }
      ]
    }
  }
}

variable "enable_subscriptions" {
  description = "Whether to enable subscription management."
  type        = bool
  default     = true
}

variable "subscriptions" {
  description = "Map of subscriptions to create."
  type = map(object({
    topic_name       = string
    application_name = string
    comment          = optional(string, "")
  }))
  default = {
    "sub1" = {
      topic_name       = "blob_topic"
      application_name = "app_blob_consumer"
      comment          = "Subscription for blob topic"
    }
  }
}

variable "enable_kafka_groups" {
  description = "Whether to enable Kafka group management."
  type        = bool
  default     = true
}

variable "kafka_groups" {
  description = "Map of Kafka groups to create."
  type = map(object({
    comment    = string
    topic_list = list(string)
  }))
  default = {
    "kafka_group1" = {
      comment    = "Kafka consumer group for data processing"
      topic_list = ["blob_topic"]
    }
  }
}
