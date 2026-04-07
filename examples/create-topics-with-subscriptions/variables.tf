variable "project_id" {
  description = "The ID of an existing DataHub project. If not set, a new project will be created."
  type        = string
  default     = ""
}

variable "project_name" {
  description = "The name of the DataHub project."
  type        = string
  default     = "tf-datahub-topics-subscriptions"
}

variable "project_comment" {
  description = "A brief description of the DataHub project."
  type        = string
  default     = "DataHub project with topics and subscriptions"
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
    "data_topic" = {
      record_type = "BLOB"
      shard_count = 3
      life_cycle  = 7
      comment     = "Data topic for streaming"
    }
  }
}

variable "subscriptions" {
  description = "Map of subscriptions to create."
  type = map(object({
    topic_name       = string
    application_name = string
    comment          = optional(string, "")
  }))
  default = {
    "data_sub" = {
      topic_name       = "data_topic"
      application_name = "data_consumer"
      comment          = "Subscription for data topic"
    }
  }
}
