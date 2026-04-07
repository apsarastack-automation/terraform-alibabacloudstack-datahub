# --- Root Module: terraform-alibabacloudstack-datahub ---
# This is a wrapper module that delegates to the unified datahub module.

module "datahub" {
  source = "./modules/datahub"

  project_id      = var.project_id
  project_name    = var.project_name
  project_comment = var.project_comment
  project_vpc_ids = var.project_vpc_ids

  enable_topics = var.enable_topics
  topics        = var.topics

  enable_subscriptions = var.enable_subscriptions
  subscriptions        = var.subscriptions

  enable_kafka_groups = var.enable_kafka_groups
  kafka_groups        = var.kafka_groups
}
