module "datahub" {
  source = "../../modules/datahub"

  project_id   = var.project_id
  project_name = var.project_name

  enable_topics = true
  topics        = var.topics
}
