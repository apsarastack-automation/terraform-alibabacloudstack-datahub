run "setup_vpc" {
  command = apply
  module {
    source = "./setup_vpc"
  }
  variables {
    name = "tfpolardb"
  }
}

run "validate" {
  command = apply
  module {
    source = "../examples/create-project-bind-vpclist"
  }
  variables {
    project_name    = "tf_datahub_project_test"
    project_comment = "Test DataHub project only"
    project_vpc_ids = [run.setup_vpc.vpc_id]
  }

  assert {
    condition     = output.project_name != ""
    error_message = "DataHub project name should not be empty."
  }
}
