# Alibaba Cloud DataHub Terraform Module

This module is designed to create and manage **DataHub projects**, **topics**, **subscriptions**, and **Kafka groups** on Alibaba Cloud Stack, providing integrated infrastructure orchestration capabilities for data streaming.

## Features

- Create a new DataHub project (or reuse an existing one)
- Manage topics with support for BLOB and TUPLE record types
- Configure subscriptions for data consumption
- Create and manage Kafka consumer groups
- Support for topic schema definition (for TUPLE topics)

## Usage

### Basic Usage: Create a DataHub Project

```hcl
module "datahub" {
  source = "<module-path>"

  create_project  = true
  project_name    = "my-datahub-project"
  project_comment = "DataHub project for data streaming"
}
```

### Advanced Usage: Create Project with Topics, Subscriptions and Kafka Groups

```hcl
module "datahub" {
  source = "<module-path>"

  create_project  = true
  project_name    = "my-datahub-project"
  project_comment = "DataHub project for data streaming"
  project_vpc_ids = ["vpc-xxxxxxxx"]

  enable_topics = true
  topics = {
    "blob_topic" = {
      record_type = "BLOB"
      shard_count = 3
      life_cycle  = 7
      comment     = "BLOB topic for binary data"
    }
    "tuple_topic" = {
      record_type = "TUPLE"
      shard_count = 3
      life_cycle  = 7
      comment     = "TUPLE topic with schema"
      record_schemas = [
        {
          name       = "id"
          type       = "BIGINT"
          allow_null = false
          comment    = "Primary key"
        },
        {
          name       = "name"
          type       = "STRING"
          allow_null = true
          comment    = "Name field"
        }
      ]
    }
  }

  enable_subscriptions = true
  subscriptions = {
    "sub1" = {
      topic_name       = "blob_topic"
      application_name = "app_blob_consumer"
      comment          = "Subscription for blob topic"
    }
  }

  enable_kafka_groups = true
  kafka_groups = {
    "kafka_group1" = {
      comment    = "Kafka consumer group for data processing"
      topic_list = ["blob_topic"]
    }
  }
}
```

### Use Existing DataHub Project

```hcl
module "datahub" {
  source = "<module-path>"

  create_project = false
  project_name   = "existing-datahub-project"

  enable_topics = true
  topics = {
    "new_topic" = {
      record_type = "BLOB"
      shard_count = 3
      life_cycle  = 7
      comment     = "New topic in existing project"
    }
  }
}
```

## Environment Dependencies

### Terraform Core

| Name      | Version     |
|-----------|-------------|
| Terraform | >= 1.5.6    |

### Providers

| Name              | Version                   |
|-------------------|---------------------------|
| alibabacloudstack | >= 3.18.24, < 3.19.0      |

## Module Variables

### Input Variables

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `create_project` | Whether to create a new DataHub project | `bool` | `true` | No |
| `project_name` | The name of the DataHub project | `string` | `""` | No |
| `project_comment` | A brief description of the DataHub project | `string` | `""` | No |
| `project_vpc_ids` | VPC IDs allowed to access the project | `list(string)` | `[]` | No |
| `enable_topics` | Whether to enable topic management | `bool` | `false` | No |
| `topics` | Map of topics to create | `map(object)` | `{}` | No |
| `enable_subscriptions` | Whether to enable subscription management | `bool` | `false` | No |
| `subscriptions` | Map of subscriptions to create | `map(object)` | `{}` | No |
| `enable_kafka_groups` | Whether to enable Kafka group management | `bool` | `false` | No |
| `kafka_groups` | Map of Kafka groups to create | `map(object)` | `{}` | No |

### Output Variables

| Name | Description |
|------|-------------|
| `project_name` | The name of the DataHub project |
| `project_id` | The ID of the DataHub project |
| `project_create_time` | The creation time of the DataHub project |
| `project_exists` | Whether the DataHub project already exists |
| `project_created` | Whether a new DataHub project was created |
| `topic_ids` | Map of created topic IDs |
| `topic_names` | Map of created topic names |
| `subscription_ids` | Map of created subscription IDs |
| `subscription_sub_ids` | Map of created subscription sub_ids |
| `kafka_group_ids` | Map of created Kafka group IDs |
| `kafka_group_names` | Map of created Kafka group names |

## Examples

For more usage scenarios, see the [`examples/`](./examples) directory:
- `create-datahub-project-complete` - Complete example for creating a DataHub project with topics, subscriptions and Kafka groups
- `create-project-only` - Example for creating only a DataHub project
- `create-topics-with-subscriptions` - Example for creating topics with subscriptions
- `create-subscriptions-only` - Example for creating only subscriptions in an existing project
- `create-kafka-groups-only` - Example for creating only Kafka consumer groups in an existing project
- `use-existing-project` - Example using an existing DataHub project

## Submodule

- `datahub` - Unified module for managing all DataHub resources (project, topics, subscriptions, Kafka groups)

## Notes

- The module uses `alibabacloudstack_datahub_projects` data source to query existing projects by name.
- If `create_project` is `true` and the project does not exist, a new project will be created.
- If `create_project` is `true` but the project already exists, the existing project will be used.
- If `create_project` is `false`, the module will use the existing project specified by `project_name`.
- Topics, subscriptions, and Kafka groups can be managed independently of project creation.
- The `project_name` parameter is required when creating a new project.
- Topic names must be unique within a project.
- For TUPLE topics, `record_schemas` must be defined to specify the data structure.

## Supported Resources

* [alibabacloudstack_datahub_project](https://registry.terraform.io/providers/aliyun/alibabacloudstack/latest/docs/resources/datahub_project)
* [alibabacloudstack_datahub_topic](https://registry.terraform.io/providers/aliyun/alibabacloudstack/latest/docs/resources/datahub_topic)
* [alibabacloudstack_datahub_subscription](https://registry.terraform.io/providers/aliyun/alibabacloudstack/latest/docs/resources/datahub_subscription)
* [alibabacloudstack_datahub_kafka_group](https://registry.terraform.io/providers/aliyun/alibabacloudstack/latest/docs/resources/datahub_kafka_group)

## License

MIT License. See LICENSE for details.
