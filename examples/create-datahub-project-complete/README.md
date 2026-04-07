=====  
# Alibaba Cloud DataHub Terraform Root Module (Full Project Management)

This root module orchestrates and deploys a **complete DataHub project stack** on Alibaba Cloud Stack, enabling unified creation and management of projects, topics, subscriptions, and Kafka consumer groups. It encapsulates calls to the `../../modules/datahub` submodule, offering a clean, reusable top-level interface with production-ready default configurations preconfigured.

## Features

- ✅ **One-Click Full Deployment**: Create or reuse a DataHub project in a single module invocation, while simultaneously provisioning topics, subscriptions, and Kafka groups.  
- ✅ **On-Demand Enable/Disable of Subresources**: Independent toggle flags — `enable_topics`, `enable_subscriptions`, and `enable_kafka_groups` — let you selectively provision each resource layer, avoiding unnecessary resource creation.  
- ✅ **Out-of-the-Box Default Configuration**: Includes representative BLOB/TUPLE topics, basic subscriptions, and Kafka group examples—reducing learning curve and accelerating onboarding.  
- ✅ **Flexible Project Onboarding Modes**: Supports reusing an existing project via `project_id`, or creating a new one via `project_name` (with automatic intelligent resolution).  
- ✅ **VPC Network Whitelist Support**: Explicitly declare allowed VPCs using `project_vpc_ids`, enhancing security posture.

> ⚠️ **Note**: This root module **does not directly manage underlying resources**. All infrastructure is implemented exclusively by the `../../modules/datahub` submodule. The root module serves only as a parameter passthrough and output aggregator—ensuring a declarative, concise, and consistent interface.

## Usage

### Basic Usage: Quick Start with Defaults

```hcl
module "datahub" {
  source = "../../modules/datahub"

  project_name    = "my-datahub-prod"
  project_comment = "Real-time data hub for production environment"
}
```
> ✅ Automatically creates a new project and enables default resources: `blob_topic`, `tuple_topic`, subscription `sub1`, and Kafka group `kafka_group1`.

### Advanced Usage: Fully Customized Resource Provisioning (Recommended for Production)

```hcl
module "datahub" {
  source = "../../modules/datahub"

  # Project configuration
  project_name    = "prod-event-hub"
  project_comment = "Core event streaming processing platform"
  project_vpc_ids = ["vpc-xxxxxx1", "vpc-xxxxxx2"]

  # Topic configuration (enabled)
  enable_topics = true
  topics = {
    "clickstream" = {
      record_type            = "TUPLE"
      shard_count            = 16
      life_cycle             = 90
      comment                = "User clickstream events"
      enable_schema_registry = true
      record_schemas = [
        { name = "event_id"   ; type = "STRING" ; allow_null = false ; comment = "Unique event ID" },
        { name = "user_id"    ; type = "BIGINT" ; allow_null = false },
        { name = "page_url"   ; type = "STRING" ; allow_null = true  },
        { name = "timestamp"  ; type = "TIMESTAMP" ; allow_null = false }
      ]
    }
    "raw_logs" = {
      record_type = "BLOB"
      shard_count = 8
      life_cycle  = 7
      comment     = "Raw binary logs from Nginx/applications"
    }
  }

  # Subscription configuration (enabled)
  enable_subscriptions = true
  subscriptions = {
    "flink-joiner" = {
      topic_name       = "clickstream"
      application_name = "flink-join-job"
      comment          = "Flink real-time join & analysis job"
    }
    "logstash-ingest" = {
      topic_name       = "raw_logs"
      application_name = "logstash-to-es"
      comment          = "Log ingestion into Elasticsearch"
    }
  }

  # Kafka Group configuration (enabled)
  enable_kafka_groups = true
  kafka_groups = {
    "spark-batch-consumer" = {
      comment    = "Spark batch offline analytics consumer group"
      topic_list = ["clickstream"]
    }
    "kafka-mirror-group" = {
      comment    = "Cross-cluster mirroring consumer group"
      topic_list = ["clickstream", "raw_logs"]
    }
  }
}
```

### Lightweight Usage: Manage Only Project & Topics (Subscriptions and Kafka Groups Disabled)

```hcl
module "datahub" {
  source = "../../modules/datahub"

  project_name    = "dev-datahub"
  project_comment = "Development environment test project"

  # Enable topics only
  enable_subscriptions = false
  enable_kafka_groups  = false

  topics = {
    "dev_test_topic" = {
      record_type = "TUPLE"
      shard_count = 2
      life_cycle  = 3
      record_schemas = [{ name = "msg" ; type = "STRING" }]
    }
  }
}
```

## Environment Dependencies

### Terraform Core

| Name      | Version |
|-----------|---------|
| Terraform | >= 1.5.6 |

### Provider

| Name              | Version                     |
|-------------------|-----------------------------|
| alibabacloudstack | >= 3.18.24, < 3.19.0        |

## Module Variables

### Input Variables

| Name                  | Description                                                                                                                                                                                                                                                               | Type                                                                                                                                                                                                                                                                                                                                                                                                                                                                                           | Default Value                                                                                                                                                                                                                                                                                                                                                                                             | Required? |
|-----------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|-----------|
| `create_project`      | Whether to create a new project (**deprecated — retained only for backward compatibility; actual project lifecycle is determined solely by whether `project_id` matches an existing project**). Prefer `project_id` or `project_name` to control project creation/reuse. | `bool`                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   | `true`                                                                                                                                                                                                                                                                                                                                                                                                    | No        |
| `project_id`          | **Name (i.e., ID) of an existing DataHub project**. If provided and successfully matched, the existing project is reused; otherwise, a new project is created using `project_name`. ⚠️ Note: This performs *name-based matching*, not unique ID lookup.                                                                                      | `string`                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                 | `""`                                                                                                                                                                                                                                                                                                                                                                                                      | No        |
| `project_name`        | Name for the new DataHub project. Takes effect only when `project_id` does not match an existing project. Required to create a new project if `project_id` is unset or unmatched.                                                                                                                                                     | `string`                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                 | `"tf-datahub-complete"`                                                                                                                                                                                                                                                                                                                                                                                   | No (required only if `project_id` is unset or unmatched) |
| `project_comment`     | Brief description or comment for the DataHub project.                                                                                                                                                                                                                                                                                | `string`                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                 | `"DataHub project created by Terraform"`                                                                                                                                                                                                                                                                                                                                                                    | No        |
| `project_vpc_ids`     | List of VPC IDs permitted to access this project (network whitelist). An empty list means no restriction (default open access).                                                                                                                                                                                                     | `list(string)`                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                           | `[]`                                                                                                                                                                                                                                                                                                                                                                                                      | No        |
| `enable_topics`       | Whether to enable topic creation and management. When set to `false`, the `topics` variable is ignored.                                                                                                                                                                                                                              | `bool`                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   | `true`                                                                                                                                                                                                                                                                                                                                                                                                    | No        |
| `topics`              | Map of topic configurations. Keys are topic names; values are objects containing `record_type`, `shard_count`, `life_cycle`, `comment`, `expand_mode`, `enable_schema_registry`, and `record_schemas`. See nested structure details below.                                                                                          | `map(object({ record_type = optional(string, "TUPLE"), shard_count = optional(number, 1), life_cycle = optional(number, 3), comment = optional(string, ""), expand_mode = optional(bool, false), enable_schema_registry = optional(bool, false), record_schemas = optional(list(object({ name = string, type = string, allow_null = optional(bool, false), comment = optional(string, "") })), []) }))` | See default value below                                                                                                                                                                                                                                                                                                                                                                                 | No        |
| `enable_subscriptions`| Whether to enable subscription creation and management. When set to `false`, the `subscriptions` variable is ignored.                                                                                                                                                                                                                 | `bool`                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   | `true`                                                                                                                                                                                                                                                                                                                                                                                                    | No        |
| `subscriptions`       | Map of subscription configurations. Keys are arbitrary unique identifiers; values are objects containing `topic_name` (must exist in `topics`), `application_name`, and `comment`.                                                                                                                                               | `map(object({ topic_name = string, application_name = string, comment = optional(string, "") }))`                                                                                                                                                                                                                                                                                                                                                                                                                                                         | `{ "sub1": { topic_name = "blob_topic", application_name = "app_blob_consumer", comment = "Subscription for blob topic" } }`                                                                                                                                                                                                                                                                             | No        |
| `enable_kafka_groups` | Whether to enable Kafka group creation and management. When set to `false`, the `kafka_groups` variable is ignored.                                                                                                                                                                                                                  | `bool`                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                   | `true`                                                                                                                                                                                                                                                                                                                                                                                                    | No        |
| `kafka_groups`        | Map of Kafka group configurations. Keys are group names; values are objects containing `comment` (description) and `topic_list` (list of topic names bound to this group, all must exist in `topics`).                                                                                                                              | `map(object({ comment = string, topic_list = list(string) }))`                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            | `{ "kafka_group1": { comment = "Kafka consumer group for data processing", topic_list = ["blob_topic"] } }`                                                                                                                                                                                                                                                                                               | No        |

> 💡 **Key Logic Notes**:  
> - `project_id` is a *lookup key* (not a resource ID); the module uses `name_regex` to find a project with a matching name. Therefore, always supply the project’s **name** (in DataHub, project ID equals its name).  
> - The default `topics` value includes two representative topics: `blob_topic` (BLOB type) and `tuple_topic` (TUPLE type with schema).  
> - For `TUPLE`-type topics, `record_schemas` is mandatory (even an empty `[]` must be explicitly declared); `BLOB`-type topics do not require this field.

### Output Variables

| Name                  | Description                                                                                                           |
|-----------------------|-----------------------------------------------------------------------------------------------------------------------|
| `project_name`        | The actual DataHub project name used (either reused or newly created).                                                |
| `project_id`          | Same as `project_name` (in DataHub, project ID equals its name).                                                      |
| `topic_ids`           | Map of created topic IDs: `{ topic_name = id }`.                                                                      |
| `topic_names`         | Map of created topic names: `{ topic_name = name }`.                                                                  |
| `subscription_ids`    | Map of created subscription IDs: `{ subscription_key = id }`.                                                           |
| `subscription_sub_ids`| Map of server-generated unique subscription identifiers (`sub_id`): `{ subscription_key = sub_id }`.                 |
| `kafka_group_ids`     | Map of created Kafka group IDs: `{ group_name = id }`.                                                                 |
| `kafka_group_names`   | Map of created Kafka group names: `{ group_name = group_name }`.                                                      |

## Examples

For more usage scenarios, refer to the [`examples/`](./examples) directory (user-maintained):
- `create-project-with-topics`: Creates a project and defines multiple topics (subscriptions and Kafka groups disabled).  
- `reuse-existing-project`: Reuses an existing project and adds new topics and subscriptions only.  
- `full-stack-production`: Production-grade full stack (project + topics + subscriptions + Kafka groups).  

## Important Notes

- 🔍 **Project Identification Mechanism**: The root module fully inherits the logic from its submodule: **projects are reused via fuzzy name matching on `project_id`**, not via exact ID or true UUID lookup. Always populate `project_id` with the project’s **name**.  
- 🚫 **`create_project` Is Deprecated**: This variable is retained solely for backward compatibility and **has no effect on behavior**. Project creation/reuse is driven entirely by the result of the `project_id` lookup.  
- 📜 **Strict Schema Requirement for Topics**: `TUPLE`-type topics *must* explicitly define `record_schemas` (even as an empty `[]`); omitting it causes Terraform validation to fail. `BLOB`-type topics do not require this field.  
- ⏳ **Implicit Dependencies Are Declared Internally**: The root module declares no explicit `depends_on` relationships. All dependency ordering (e.g., subscriptions depend on topics; Kafka groups depend on both project and topics) is handled internally by the submodule.  
- 🌐 **Scope of VPC Whitelist**: `project_vpc_ids` controls only *project-level network access policy* and does not affect internal communication capabilities among topics, subscriptions, or Kafka groups.  
- 🧩 **Independent Resource Toggles**: `enable_topics`, `enable_subscriptions`, and `enable_kafka_groups` operate completely independently. You may combine them freely. Disabling any resource type causes its corresponding variable (`topics`/`subscriptions`/`kafka_groups`) to be ignored.