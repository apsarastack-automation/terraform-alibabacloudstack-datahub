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
  description = "Map of topics to create in the existing project."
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
    "new_topic" = {
      record_type = "BLOB"
      shard_count = 3
      life_cycle  = 7
      comment     = "New topic in existing project"
    }
  }
}
