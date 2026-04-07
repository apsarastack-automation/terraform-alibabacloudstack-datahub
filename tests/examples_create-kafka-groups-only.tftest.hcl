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
    source = "../examples/create-kafka-groups-only"
  }
  variables {
    project_id    = run.setup_instance.project_name
    topics = {
      "test_topic" = {
        record_type = "BLOB"
        shard_count = 2
        life_cycle  = 3
        comment     = "Test topic"
      }
    }
    kafka_groups = {
      "test_group" = {
        comment    = "Test Kafka group"
        topic_list = ["test_topic"]
      }
    }
  }

  assert {
    condition     = length(output.kafka_group_ids) > 0
    error_message = "Kafka groups were not created"
  }
}
