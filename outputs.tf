# --- Project Outputs ---

output "project_name" {
  description = "The name of the DataHub project."
  value       = module.datahub.project_name
}

output "project_id" {
  description = "The ID of the DataHub project."
  value       = module.datahub.project_id
}

# --- Topic Outputs ---

output "topic_ids" {
  description = "Map of created topic IDs."
  value       = module.datahub.topic_ids
}

output "topic_names" {
  description = "Map of created topic names."
  value       = module.datahub.topic_names
}

# --- Subscription Outputs ---

output "subscription_ids" {
  description = "Map of created subscription IDs."
  value       = module.datahub.subscription_ids
}

output "subscription_sub_ids" {
  description = "Map of created subscription sub_ids (server-generated identity)."
  value       = module.datahub.subscription_sub_ids
}

# --- Kafka Group Outputs ---

output "kafka_group_ids" {
  description = "Map of created Kafka group IDs."
  value       = module.datahub.kafka_group_ids
}

output "kafka_group_names" {
  description = "Map of created Kafka group names."
  value       = module.datahub.kafka_group_names
}
