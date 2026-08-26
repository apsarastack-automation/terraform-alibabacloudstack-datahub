variable "project_id" {
  description = "The ID of an existing DataHub project."
  type        = string
}

variable "project_name" {
  description = "The name of the DataHub project (used when creating new project)."
  type        = string
  default     = "tfdatahubcomplete"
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
  default = {}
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
      topic_list = ["existing_topic"]
    }
    "kafka_group2" = {
      comment    = "Another Kafka consumer group"
      topic_list = ["existing_topic"]
    }
  }
}
