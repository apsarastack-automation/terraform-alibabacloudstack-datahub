=====
# Alibaba Cloud DataHub Terraform Main Module (Kafka Consumer Group Management)

This module is designed to **create and manage Kafka consumer groups (Kafka Groups)** within an *existing* Alibaba Cloud DataHub project on the Alibaba Cloud Stack platform. It supports batch definition, flexible binding to topic lists, and outputs standardized resource identifiers.

> ⚠️ **Important Notice**: This main module **exclusively encapsulates Kafka consumer group functionality** — it does *not* create or manage DataHub projects, topics, or subscriptions. It internally reuses the underlying `../../modules/datahub` submodule, but its externally exposed interface is strictly limited to Kafka Group–related capabilities — fully aligned with the principles of *least privilege* and *single responsibility*.

## Features

- ✅ **Unified Kafka Consumer Group Creation**: Batch-create multiple Kafka Groups via declarative configuration  
- ✅ **Topic Binding Management**: Each Kafka Group can be associated with one or more *pre-existing* topic names via the `topic_list` parameter  
- ✅ **Traceable Metadata**: Automatically outputs ID-to-name mappings for all Kafka Groups, enabling easy reference by downstream modules  
- ✅ **Zero Project Intrusion**: Neither creates nor modifies the DataHub project itself — operates *only* on Kafka Group resources  
- ✅ **Secure Reuse**: Explicitly requires `project_id` (i.e., the project name) to ensure unambiguous, auditable targeting  

> ⚠️ **Note**: This module **does not support creating new DataHub projects**, nor does it support creating topics or subscriptions. All topics referenced in `topic_list` must **already exist** in the specified project.

## Usage

### Basic Usage: Create Kafka Consumer Groups for an Existing Project

```hcl
module "datahub" {
  source = "../../modules/datahub"

  project_id          = "my-existing-project"  # Required: Name (i.e., ID) of the existing DataHub project
  project_name        = ""                     # Optional: Ignored (as `project_id` already uniquely identifies the project)

  enable_topics       = false                  # Explicitly disable topic management (default)
  enable_kafka_groups = true                   # Enable Kafka Group management (required)
  kafka_groups = {
    "flink-consumer-group" = {
      comment    = "Flink real-time job consumer group"
      topic_list = ["user_events", "order_logs"]
    }
    "spark-batch-group" = {
      comment    = "Spark batch processing consumer group"
      topic_list = ["raw_logs"]
    }
  }
}
```

### Advanced Usage: Quick Start Using Default Kafka Group Configuration

```hcl
module "datahub" {
  source = "../../modules/datahub"

  project_id          = "prod-datahub"

  # Leverage two default Kafka Groups defined in variables.tf (no need to explicitly define `kafka_groups`)
  enable_kafka_groups = true
  # `kafka_groups` remains unset → automatically uses defaults from `variables.tf`:
  #   "kafka_group1": bound to ["existing_topic"], comment = "Kafka consumer group for data processing"
  #   "kafka_group2": bound to ["existing_topic"], comment = "Another Kafka consumer group"
}
```

## Environment Dependencies

### Terraform Core

| Name      | Version     |
|-----------|-------------|
| Terraform | >= 1.5.6    |

### Provider

| Name              | Version               |
|-------------------|-----------------------|
| alibabacloudstack | >= 3.18.24, < 3.19.0  |

## Module Variables

### Input Variables

| Name           | Description                                                                                                                                                                                                                                          | Type                                                                                                 | Default Value                                                                                                                                                                              | Required |
|----------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|----------|
| `project_id`   | **Required**: Name (i.e., ID) of the *existing* DataHub project. The module reuses this project — **must not be empty**.                                                                                                                                 | `string`                                                                                             | `-`                                                                                                                                                                                        | Yes      |
| `project_name` | Takes effect only if `project_id` fails to match an existing project; **should not be set** in this module’s context (as reusing an existing project is mandatory). If provided, it will be ignored.                                                             | `string`                                                                                             | `""`                                                                                                                                                                                       | No       |
| `topics`       | **Not used** by this module (`enable_topics = true` is hardcoded internally, but topic creation logic is controlled solely by the underlying submodule; the main module exposes *no* topic creation capability). Recommend keeping as default `{}`. | `map(object({...}))`                                                                                 | `{}`                                                                                                                                                                                       | No       |
| `kafka_groups` | Map of Kafka Group configurations. Keys are unique Group names; values are objects containing `comment` (description) and `topic_list` (list of *pre-existing* topic names).                                                                     | `map(object({ comment = string, topic_list = list(string) }))`                                      | `{"kafka_group1": { comment = "...", topic_list = ["existing_topic"] }, "kafka_group2": { comment = "...", topic_list = ["existing_topic"] }}`                                           | No       |

> 💡 **Key Constraint Notes**:  
> - `project_id` is the **only required input**, and must *exactly match* the name of an existing DataHub project in Alibaba Cloud;  
> - Every topic name in `kafka_groups.topic_list` **must already exist** in the target project — otherwise, resource creation will fail;  
> - Though declared in the main module, the `topics` variable is **not used for topic creation** here (`enable_topics = true` is fixed in the submodule, but the main module provides *no configuration surface* for topics, and documentation explicitly restricts this module to Kafka Group management only). Users should *not* rely on this variable to create topics.

### Output Variables

| Name                | Description                                                                                          |
|---------------------|------------------------------------------------------------------------------------------------------|
| `project_name`      | Name of the DataHub project actually reused (identical to the input `project_id`).                 |
| `kafka_group_ids`   | Map of created Kafka Group IDs (`{ group_name = id }`).                                            |
| `kafka_group_names` | Map of created Kafka Group names (`{ group_name = group_name }`, i.e., keys equal their own values). |

## Examples

### Example 1: Create Two Production-Grade Kafka Consumer Groups

```hcl
module "datahub_kafka_groups" {
  source = "../../modules/datahub"

  project_id = "analytics-prod"

  enable_kafka_groups = true
  kafka_groups = {
    "realtime-ml-consumer" = {
      comment    = "Real-time ML model inference consumer group"
      topic_list = ["clickstream_v2", "user_profile_updates"]
    }
    "batch-reporting-group" = {
      comment    = "T+1 report generation consumer group"
      topic_list = ["transaction_events"]
    }
  }
}
```

**Sample Output**:
```hcl
output "created_groups" {
  value = {
    project_name      = module.datahub_kafka_groups.project_name
    group_ids         = module.datahub_kafka_groups.kafka_group_ids
    group_names       = module.datahub_kafka_groups.kafka_group_names
  }
}
```

### Example 2: Reuse Default Kafka Group Configuration (Minimal Setup)

```hcl
module "datahub_kafka_groups" {
  source = "../../modules/datahub"

  project_id          = "legacy-etl-system"
  enable_kafka_groups = true
  # `kafka_groups` uses default values → automatically creates `kafka_group1` & `kafka_group2`
}
```

## Important Notes

- 🔑 **`project_id` is the mandatory and sole entry point**: Must be a valid, pre-existing DataHub project name — cannot be empty or a placeholder.  
- 📌 **Topics must exist *a priori***: All topics listed in `kafka_groups.topic_list` must have been manually created or deployed via other means *within* the project identified by `project_id`. This module **does not manage the topic lifecycle**.  
- 🧩 **No project creation capability**: This module is *strictly* for Kafka Group management — it **never creates new DataHub projects**. To provision a new project, use the full-featured `../../modules/datahub` submodule instead.  
- 🌐 **Network & permission isolation**: Kafka Group access is governed by the DataHub project’s VPC whitelist (`project_vpc_ids`), but this main module **does not expose the `project_vpc_ids` variable** — such configuration must be completed during project creation.  
- 📋 **Defaults are illustrative only**: The `"existing_topic"` in the `kafka_groups` default value is *purely exemplary*. Replace it with actual, valid topic names before deployment.  
- 🚫 **Do not override `enable_topics` / `enable_subscriptions`**: These flags are hardcoded in the main module (`enable_topics = true`, `enable_kafka_groups = true`). However, `enable_topics` has *no functional effect* here (as no `topics` configuration surface is exposed), and users should disregard its semantic meaning.