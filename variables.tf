# --- Project Variables ---

variable "project_id" {
  description = "The ID of an existing DataHub project. If not set, a new project will be created."
  type        = string
  default     = ""
}

variable "project_name" {
  description = "The name of the DataHub project. Required when creating a new project."
  type        = string
  default     = "tfdatahubcomplete"
}

variable "project_comment" {
  description = "A brief description or comment about the DataHub project."
  type        = string
  default     = ""
}

variable "project_vpc_ids" {
  description = "A set of VPC IDs that are allowed to access this DataHub project."
  type        = list(string)
  default     = []
}

# --- Topic Variables ---

variable "enable_topics" {
  description = "Whether to enable topic management."
  type        = bool
  default     = false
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

# --- Subscription Variables ---

variable "enable_subscriptions" {
  description = "Whether to enable subscription management."
  type        = bool
  default     = false
}

variable "subscriptions" {
  description = "Map of subscriptions to create."
  type = map(object({
    topic_name       = string
    application_name = string
    comment          = optional(string, "")
  }))
  default = {}
}

# --- Kafka Group Variables ---

variable "enable_kafka_groups" {
  description = "Whether to enable Kafka group management."
  type        = bool
  default     = false
}

variable "kafka_groups" {
  description = "Map of Kafka groups to create."
  type = map(object({
    comment    = string
    topic_list = list(string)
  }))
  default = {}
}
