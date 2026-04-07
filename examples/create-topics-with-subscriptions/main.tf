module "datahub" {
  source = "../../modules/datahub"

  project_id      = var.project_id
  project_name    = var.project_name
  project_comment = var.project_comment

  enable_topics        = true
  topics               = var.topics
  enable_subscriptions = true
  subscriptions        = var.subscriptions
}
