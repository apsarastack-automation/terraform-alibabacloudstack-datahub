# --- Project Outputs ---

output "project_name" {
  description = "The name of the DataHub project."
  value       = local.project_name
}

output "project_id" {
  description = "The ID of the DataHub project."
  value       = local.project_name
}

# --- Topic Outputs ---

output "topic_ids" {
  description = "Map of created topic IDs."
  value       = { for k, v in alibabacloudstack_datahub_topic.default : k => v.id }
}

output "topic_names" {
  description = "Map of created topic names."
  value       = { for k, v in alibabacloudstack_datahub_topic.default : k => v.name }
}

# --- Subscription Outputs ---

output "subscription_ids" {
  description = "Map of created subscription IDs."
  value       = { for k, v in alibabacloudstack_datahub_subscription.default : k => v.id }
}

output "subscription_sub_ids" {
  description = "Map of created subscription sub_ids (server-generated identity)."
  value       = { for k, v in alibabacloudstack_datahub_subscription.default : k => v.sub_id }
}

# --- Kafka Group Outputs ---

output "kafka_group_ids" {
  description = "Map of created Kafka group IDs."
  value       = { for k, v in alibabacloudstack_datahub_kafka_group.default : k => v.id }
}

output "kafka_group_names" {
  description = "Map of created Kafka group names."
  value       = { for k, v in alibabacloudstack_datahub_kafka_group.default : k => v.group_name }
}
