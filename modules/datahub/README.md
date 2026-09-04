=====
# Alibaba Cloud DataHub Terraform Module

This module enables unified management of **DataHub projects, topics, subscriptions, and Kafka consumer groups** on Alibaba Cloud Stack, supporting flexible reuse of existing resources or creation of entirely new resource stacks.

## Features

- ✅ **Variable-Driven Project Management**: Project creation vs. reuse is explicitly controlled by input variables — no hidden data-source side effects. If `project_id` is provided, the existing project is reused; if empty, a new project is created using `project_name`.  
- ✅ **End-to-End Topic Lifecycle Management**: Supports both `TUPLE` and `BLOB` topic types; configurable shard count, lifecycle duration, schema registration, and structured fields (`record_schemas`).  
- ✅ **Subscription Management**: Creates application-level subscriptions for topics, supporting custom `application_name` and descriptive comments.  
- ✅ **Kafka Consumer Group (Kafka Group) Management**: Creates Kafka consumer groups and binds them to specified topic lists—ideal for Kafka protocol integration scenarios.  
- ✅ **On-Demand Enablement**: All sub-resources (topics / subscriptions / Kafka groups) are independently controlled via boolean flags, preventing unnecessary or redundant resource creation.  

> ⚠️ **Note**: In DataHub, a project's ID is its name. When reusing an existing project, provide both `project_id` (to skip creation) and `project_name` (used as the core identifier for downstream resources such as topics, subscriptions, and Kafka groups).

## Usage

### Basic Usage: Reuse or Create a DataHub Project (No Topics / Subscriptions / Consumer Groups)

```hcl
module "datahub" {
  source = "<Module Path>"

  # Reuse an existing project (provide both project_id and project_name)
  project_id   = "my-existing-project"  # Skips project creation when non-empty
  project_name = "my-existing-project"  # Used as the core identifier for downstream resources

  # Or create a new project (leave project_id empty)
  # project_name    = "new-datahub-project"
  # project_comment = "For real-time log processing"
}
```

### Advanced Usage: Create a Project with Topics, Subscriptions, and Kafka Consumer Groups

```hcl
module "datahub" {
  source = "<Module Path>"

  # Project configuration (creates new project because project_id is empty)
  project_name    = "prod-datahub"
  project_comment = "Production data streaming hub"
  project_vpc_ids = ["vpc-abc123", "vpc-def456"]  # List of VPC IDs allowed to access this project

  # Enable Topic management
  enable_topics = true
  topics = {
    "user_events" = {
      record_type            = "TUPLE"
      shard_count            = 8
      life_cycle             = 30
      comment                = "User behavior event stream"
      enable_schema_registry = true
      record_schemas = [
        {
          name       = "event_id"
          type       = "STRING"
          allow_null = false
          comment    = "Unique identifier for the event"
        },
        {
          name       = "user_id"
          type       = "BIGINT"
          allow_null = false
        },
        {
          name       = "timestamp"
          type       = "TIMESTAMP"
          allow_null = false
        }
      ]
    }
    "raw_logs" = {
      record_type = "BLOB"
      shard_count = 4
      life_cycle  = 7
      comment     = "Raw binary log stream"
    }
  }

  # Enable Subscription management
  enable_subscriptions = true
  subscriptions = {
    "flink-processor" = {
      topic_name       = "user_events"
      application_name = "flink-realtime-job"
      comment          = "Subscription for Flink real-time processing job"
    }
  }

  # Enable Kafka Group management
  enable_kafka_groups = true
  kafka_groups = {
    "spark-consumer-group" = {
      comment    = "Spark Streaming consumer group"
      topic_list = ["user_events", "raw_logs"]
    }
  }
}
```

### Advanced Usage: Manage Only Topics / Subscriptions / Consumer Groups (No Project Operations)

```hcl
module "datahub" {
  source = "<Module Path>"

  # Must specify both project_id and project_name for an existing project
  project_id   = "existing-project-name"  # Skips creation
  project_name = "existing-project-name"  # Core identifier for downstream resources

  # Create only Topics (other resources disabled)
  enable_topics = true
  topics = {
    "metrics_topic" = {
      record_type = "TUPLE"
      shard_count = 2
      life_cycle  = 15
      record_schemas = [{
        name = "metric_name"
        type = "STRING"
      }]
    }
  }

  # Keep Subscriptions and Kafka Groups disabled (default values)
  # enable_subscriptions = false
  # enable_kafka_groups  = false
}
```

## Environment Dependencies

### Terraform Core

| Name      | Version   |
|-----------|-----------|
| Terraform | >= 1.5.6  |

### Provider

| Name              | Version               |
|-------------------|-----------------------|
| alibabacloudstack | >= 3.18.24, < 3.19.0  |

## Module Variables

### Input Variables

| Name                   | Description                                                                                                                                                                                                                                                                     | Type                                                                                                                                                                                                                                                                                                                                                                                                                       | Default | Required? |
|------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|---------|-----------|
| `project_id`           | The **name** (i.e., ID) of an existing DataHub project. If provided (non-empty), project creation is skipped and the existing project is reused. If empty, a new project is created using `project_name`.                                                                                              | `string`                                                                                                                                                                                                                                                                                                                                                                                                                   | `""`    | No        |
| `project_name`         | Name for the DataHub project. Required when creating a new project (`project_id` is empty). Also required when reusing an existing project, as it serves as the core identifier for downstream resources (topics, subscriptions, Kafka groups).                                                                                                                                                                                                              | `string`                                                                                                                                                                                                                                                                                                                                                                                                                   | `""`    | No        |
| `project_comment`      | Brief description of the DataHub project.                                                                                                                                                                                                                                                                                                 | `string`                                                                                                                                                                                                                                                                                                                                                                                                                   | `""`    | No        |
| `project_vpc_ids`      | List of VPC IDs (whitelist) permitted to access this project.                                                                                                                                                                                                                                                                             | `list(string)`                                                                                                                                                                                                                                                                                                                                                                                                             | `[]`    | No        |
| `enable_topics`        | Whether to enable topic creation and management.                                                                                                                                                                                                                                                                                          | `bool`                                                                                                                                                                                                                                                                                                                                                                                                                     | `false` | No        |
| `topics`               | Map of topic configurations. Keys are topic names; values are objects containing attributes such as `record_type`, `shard_count`, etc. See nested structure definition below.                                                                                                                                                                                                                      | `map(object({ record_type = optional(string, "TUPLE"), shard_count = optional(number, 1), life_cycle = optional(number, 3), comment = optional(string, ""), expand_mode = optional(bool, false), enable_schema_registry = optional(bool, false), record_schemas = optional(list(object({ name = string, type = string, allow_null = optional(bool, false), comment = optional(string, "") })), []) }))` | `{}`    | No        |
| `enable_subscriptions` | Whether to enable subscription creation and management.                                                                                                                                                                                                                                                                                   | `bool`                                                                                                                                                                                                                                                                                                                                                                                                                     | `false` | No        |
| `subscriptions`        | Map of subscription configurations. Keys are subscription IDs; values are objects containing `topic_name`, `application_name`, etc.                                                                                                                                                                                                                                                                | `map(object({ topic_name = string, application_name = string, comment = optional(string, "") }))`                                                                                                                                                                                                                                                                                                                         | `{}`    | No        |
| `enable_kafka_groups`  | Whether to enable Kafka group creation and management.                                                                                                                                                                                                                                                                                   | `bool`                                                                                                                                                                                                                                                                                                                                                                                                                     | `false` | No        |
| `kafka_groups`         | Map of Kafka group configurations. Keys are group names; values are objects containing `comment` and `topic_list`.                                                                                                                                                                                                                                                                                | `map(object({ comment = string, topic_list = list(string) }))`                                                                                                                                                                                                                                                                                                                                                             | `{}`    | No        |

> 💡 **Key Logic Notes**:  
> - `project_id` controls whether to create or reuse a project: if non-empty, creation is skipped; if empty, a new project is created using `project_name`.  
> - `project_name` is always required: it is used as the core identifier for all downstream resources (topics, subscriptions, Kafka groups).  
> - For `TUPLE`-type topics, `record_schemas` is **mandatory** (no default is provided in the module—you must declare it explicitly).

### Output Variables

| Name                  | Description                                                                                                                                                            |
|-----------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `project_name`        | The actual DataHub project name used (either reused from an existing project or newly created).                                                                       |
| `project_id`          | Equivalent to `project_name` (since DataHub project ID equals its name).                                                                                              |
| `topic_ids`           | Map of created topic IDs: `{ topic_name = id }`.                                                                                                                      |
| `topic_names`         | Map of created topic names: `{ topic_name = name }`.                                                                                                                  |
| `subscription_ids`    | Map of created subscription IDs: `{ subscription_key = id }`.                                                                                                           |
| `subscription_sub_ids` | Map of server-generated unique `sub_id`s for created subscriptions: `{ subscription_key = sub_id }`.                                                                |
| `kafka_group_ids`     | Map of created Kafka group IDs: `{ group_name = id }`.                                                                                                                |
| `kafka_group_names`   | Map of created Kafka group names: `{ group_name = group_name }`.                                                                                                       |

## Examples

For more usage scenarios, see the [`examples/`](./examples) directory:
- `create-project-with-topics`: Create a project and define multiple topics  
- `reuse-existing-project`: Reuse an existing project and add new topics and subscriptions  
- `kafka-integration`: Configure a Kafka group bound to multiple topics for Kafka protocol consumption  

## Important Notes

- 🔍 **Project Creation Control**: Project creation vs. reuse is explicitly driven by variables. Set `project_id` to a non-empty value to reuse an existing project; leave it empty to create a new one. This design eliminates side effects from data sources and ensures idempotent applies.  
- 🚫 **No `create_project` Variable**: The legacy `create_project` toggle has been removed. Project creation is now fully determined by whether `project_id` is empty or non-empty.  
- 📜 **Strict Topic Schema Requirement**: For `TUPLE`-type topics, `record_schemas` **must be explicitly defined**, or Terraform validation will fail. `BLOB`-type topics do not require this field.  
- ⏳ **Dependency Relationships**:  
  - `alibabacloudstack_datahub_subscription` depends on `alibabacloudstack_datahub_topic` (`depends_on` is declared).  
  - `alibabacloudstack_datahub_kafka_group` depends on both `alibabacloudstack_datahub_project` and `alibabacloudstack_datahub_topic` (`depends_on` is declared).  
- 🌐 **VPC Whitelist**: `project_vpc_ids` controls only the project-level network access policy and does *not* affect internal communication among topics, subscriptions, or Kafka groups.  
- 🧩 **Resource Independence**: The enablement toggles for topics, subscriptions, and Kafka groups are fully decoupled—you may enable any combination without mutual interference.