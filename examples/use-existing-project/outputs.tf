output "project_name" {
  description = "The name of the DataHub project."
  value       = module.datahub.project_name
}

output "topic_ids" {
  description = "Map of created topic IDs."
  value       = module.datahub.topic_ids
}

output "topic_names" {
  description = "Map of created topic names."
  value       = module.datahub.topic_names
}
