run "validate" {
  command = apply
  module {
    source = "../examples/create-datahub-project-complete"
  }
  variables {
    project_id      = ""
    project_name    = "tf_datahub_complete_test"
    project_comment = "Test DataHub project"
  }

  assert {
    condition     = output.project_name != ""
    error_message = "DataHub project name should not be empty."
  }

  assert {
    condition     = output.project_id != ""
    error_message = "DataHub project ID should not be empty."
  }
}
