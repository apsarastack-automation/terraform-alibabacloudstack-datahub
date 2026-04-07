module "datahub" {
  source = "../../modules/datahub"

  project_id          = var.project_id
  project_name        = var.project_name
  topics              = var.topics
  enable_topics       = true
  enable_kafka_groups = true
  kafka_groups        = var.kafka_groups
}
