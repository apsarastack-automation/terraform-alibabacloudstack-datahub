# --- DataHub Module ---
# This module manages DataHub project, topics, subscriptions, and Kafka groups.

# Data source to query default DataHub projects by name
data "alibabacloudstack_datahub_projects" "default" {
  name_regex = coalesce(var.project_id, "fake-id")
}

# Check if project exists based on data source result
locals {
  create_project = length(data.alibabacloudstack_datahub_projects.default.projects) > 0 ? 0 : 1
  project_name   = local.create_project == 0 ? data.alibabacloudstack_datahub_projects.default.projects[0].name : alibabacloudstack_datahub_project.default[0].name
}

# DataHub Project
resource "alibabacloudstack_datahub_project" "default" {
  count = local.create_project

  name    = var.project_name
  comment = var.project_comment
  vpc_ids = var.project_vpc_ids
}

# DataHub Topics
resource "alibabacloudstack_datahub_topic" "default" {
  for_each = var.enable_topics ? var.topics : {}

  name                   = each.key
  project_name           = local.project_name
  record_type            = each.value.record_type
  shard_count            = each.value.shard_count
  life_cycle             = each.value.life_cycle
  comment                = each.value.comment
  expand_mode            = each.value.expand_mode
  enable_schema_registry = each.value.enable_schema_registry

  dynamic "record_schemas" {
    for_each = each.value.record_schemas
    content {
      name       = record_schemas.value.name
      type       = record_schemas.value.type
      allow_null = record_schemas.value.allow_null
      comment    = record_schemas.value.comment
    }
  }
}

# DataHub Subscriptions
resource "alibabacloudstack_datahub_subscription" "default" {
  for_each = var.enable_subscriptions ? var.subscriptions : {}

  project_name     = local.project_name
  topic_name       = each.value.topic_name
  application_name = each.value.application_name
  comment          = each.value.comment
  depends_on       = [alibabacloudstack_datahub_topic.default]
}

# DataHub Kafka Groups
resource "alibabacloudstack_datahub_kafka_group" "default" {
  for_each = var.enable_kafka_groups ? var.kafka_groups : {}

  project_name = local.project_name
  group_name   = each.key
  comment      = each.value.comment
  topic_list   = each.value.topic_list
  depends_on   = [alibabacloudstack_datahub_project.default, alibabacloudstack_datahub_topic.default]
}
