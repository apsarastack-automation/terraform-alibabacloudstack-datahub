module "datahub" {
  source = "../../modules/datahub"

  project_id      = var.project_id
  project_name    = var.project_name
  project_comment = var.project_comment
  project_vpc_ids = var.project_vpc_ids
}
