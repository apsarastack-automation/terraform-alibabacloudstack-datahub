run "validate" {
  command = apply
  module {
    source = "../examples/create-topics-with-subscriptions"
  }
  variables {
    project_name    = "tf_datahub_topics_sub_test"
    project_comment = "Test project with topics and subscriptions"
    topics = {
      "test_topic" = {
        record_type = "BLOB"
        shard_count = 2
        life_cycle  = 3
        comment     = "Test topic"
      }
    }
    subscriptions = {
      "test_sub" = {
        topic_name       = "test_topic"
        application_name = "test_consumer"
        comment          = "Test subscription"
      }
    }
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
