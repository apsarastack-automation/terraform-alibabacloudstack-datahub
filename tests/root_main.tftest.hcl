run "validate_root_module" {
  command = plan
  module {
    source = "../"
  }
  variables {
    project_id           = ""
    project_name         = "tf_datahub_root_test"
    project_comment      = "Test DataHub project from root module"
    enable_topics        = false
    enable_subscriptions = false
    enable_kafka_groups  = false
  }
}
