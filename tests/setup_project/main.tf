resource "alibabacloudstack_datahub_project" "default" {
  name    = var.project_name
  comment = var.project_comment
}