run "setup_instance" {
  command = apply
  module {
    source = "./setup_project"
  }
  variables {
    project_name = "existing_datahub_project"
  }
}


run "validate" {
  command = apply
  module {
    source = "../examples/use-existing-project"
  }
  variables {
    project_id   = run.setup_instance.project_name
    topics = {
      "test_topic" = {
        record_type = "BLOB"
        shard_count = 2
        life_cycle  = 3
        comment     = "Test topic"
      }
    }
  }

  assert {
    condition     = length(output.topic_ids) > 0
    error_message = "No topics created"
  }
}
