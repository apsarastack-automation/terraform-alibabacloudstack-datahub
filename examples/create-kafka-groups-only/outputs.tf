output "project_name" {
  description = "The name of the DataHub project."
  value       = module.datahub.project_name
}

output "kafka_group_ids" {
  description = "Map of created Kafka group IDs."
  value       = module.datahub.kafka_group_ids
}

output "kafka_group_names" {
  description = "Map of created Kafka group names."
  value       = module.datahub.kafka_group_names
}
