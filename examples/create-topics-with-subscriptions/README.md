=====  
# Alibaba Cloud DataHub Topic and Subscription Terraform Module  

This module enables rapid creation of **DataHub projects** and unified management of their associated **Topics and Subscriptions** on the Alibaba Cloud Stack platform, designed for streaming data ingestion and consumption scenarios.  

## Features  

- ✅ **Intelligent Project Management**: Automatically detects whether a DataHub project with the same name already exists; reuses it if found, otherwise creates a new one.  
- ✅ **Full Lifecycle Topic Management**: Supports `TUPLE` and `BLOB` topic types; configurable shard count, lifecycle duration, schema registration, and structured fields (`record_schemas`).  
- ✅ **Subscription Management**: Creates application-level subscriptions for Topics, supporting custom `application_name` and descriptive comments.  
- ✅ **On-Demand Enablement**: Topics and Subscriptions are independently controlled via boolean flags—preventing unnecessary resource creation.  

> ⚠️ **Note**: This module **does not support** using an existing project ID (e.g., `project_id`) as a unique identifier to create or reuse a project *directly*. Instead, project identification is performed via `name_regex`-based lookup. Therefore, **project names must be globally unique**. To precisely match an existing project, ensure the value of the `project_id` variable exactly matches the project’s *actual name* (since in DataHub, the project ID *is* its name).  

## Usage  

### Basic Usage: Create a New Project with Topics and Subscriptions  

```hcl
module "datahub" {
  source = "../../modules/datahub"

  project_name    = "tf-datahub-topics-subscriptions"
  project_comment = "DataHub project containing Topics and Subscriptions"

  enable_topics        = true
  topics               = var.topics
  enable_subscriptions = true
  subscriptions        = var.subscriptions
}
```  

### Advanced Usage: Reuse an Existing Project and Add Topics & Subscriptions Only  

```hcl
module "datahub" {
  source = "../../modules/datahub"

  # Reuse an existing project (simply provide its name)
  project_id = "existing-project-name"

  # Enable only Topics and Subscriptions—skip project creation
  enable_topics        = true
  enable_subscriptions = true

  topics = {
    "metrics_topic" = {
      record_type = "TUPLE"
      shard_count = 2
      life_cycle  = 15
      comment     = "Monitoring metrics Topic"
      record_schemas = [{
        name = "metric_name"
        type = "STRING"
      }, {
        name = "value"
        type = "DOUBLE"
      }]
    }
  }

  subscriptions = {
    "prometheus-exporter" = {
      topic_name       = "metrics_topic"
      application_name = "prometheus-ots-exporter"
      comment          = "Prometheus metric collection subscription"
    }
  }
}
```  

### Minimal Usage: Create Project Only (No Topics or Subscriptions)  

```hcl
module "datahub" {
  source = "../../modules/datahub"

  project_name    = "standalone-datahub-project"
  project_comment = "Standalone DataHub project for resource placeholder purposes"

  # Disable Topics and Subscriptions (default is `false`, so this may be omitted)
  enable_topics        = false
  enable_subscriptions = false
}
```  

## Environment Dependencies  

### Terraform Core  

| Name      | Version     |  
|-----------|-------------|  
| Terraform | `>= 1.5.6`  |  

### Provider  

| Name              | Version                      |  
|-------------------|------------------------------|  
| `alibabacloudstack` | `>= 3.18.24, < 3.19.0`       |  

## Module Variables  

### Input Variables  

| Name                | Description                                                                                                                                                                                                                                               | Type                                                                                                                                                                                                                                                                                                                                                             | Default Value                                                                                                                                                                                                                                                                                                                                                                    | Required? |  
|---------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|-----------|  
| `project_id`        | The **name** (i.e., ID) of the DataHub project. Used to query and reuse an existing project. If provided and successfully matched, project creation is skipped. If empty or unmatched, a new project is created using `project_name`. | `string`                                                                                                                                                                                                                                                                                                                                                         | `""`                                                                                                                                                                                                                                                                                                                                                                             | No        |  
| `project_name`      | Name for a new DataHub project. Takes effect only when `project_id` fails to match an existing project; required in that case.                                                                                                                                                                                       | `string`                                                                                                                                                                                                                                                                                                                                                         | `"tf-datahub-topics-subscriptions"`                                                                                                                                                                                                                                                                                                                                              | No (required only if `project_id` does not match an existing project) |  
| `project_comment`   | Brief description of the DataHub project.                                                                                                                                                                                                                                                                           | `string`                                                                                                                                                                                                                                                                                                                                                         | `"DataHub project with topics and subscriptions"`                                                                                                                                                                                                                                                                                                                                | No        |  
| `topics`            | Map of Topic configurations. Keys are Topic names; values are objects containing attributes such as `record_type`, `shard_count`, `life_cycle`, etc. See nested structure details below.                                                                                                                             | `map(object({ record_type = optional(string, "TUPLE"), shard_count = optional(number, 1), life_cycle = optional(number, 3), comment = optional(string, ""), expand_mode = optional(bool, false), enable_schema_registry = optional(bool, false), record_schemas = optional(list(object({ name = string, type = string, allow_null = optional(bool, false), comment = optional(string, "") })), []) }))` | `{ "data_topic": { "record_type": "BLOB", "shard_count": 3, "life_cycle": 7, "comment": "Data topic for streaming" } }`                                                                                                                                                                                                                                                         | No        |  
| `subscriptions`     | Map of Subscription configurations. Keys are subscription IDs; values are objects containing `topic_name`, `application_name`, and `comment`.                                                                                                                                                                  | `map(object({ topic_name = string, application_name = string, comment = optional(string, "") }))`                                                                                                                                                                                                                                                              | `{ "data_sub": { "topic_name": "data_topic", "application_name": "data_consumer", "comment": "Subscription for data topic" } }`                                                                                                                                                                                                                                                 | No        |  

> 💡 **Key Logic Notes**:  
> - `project_id` serves as a **lookup key**, *not* a resource ID. The module queries projects using `data.alibabacloudstack_datahub_projects` with `name_regex`; therefore, its value must be the project’s **name** (as DataHub project IDs equal their names).  
> - If `project_id` matches an existing project, `project_name` is ignored. Otherwise, `project_name` is used to create a new project.  
> - For `TUPLE`-type Topics, `record_schemas` is **mandatory** (no default is set internally; must be explicitly declared).  

### Output Variables  

| Name                   | Description                                                                                                                  |  
|------------------------|------------------------------------------------------------------------------------------------------------------------------|  
| `project_name`         | The actual DataHub project name used (either reused or newly created).                                                       |  
| `project_id`           | Same as `project_name` (in DataHub, project ID equals its name).                                                             |  
| `topic_ids`            | Map of created Topic IDs: `{ topic_name = id }`.                                                                             |  
| `topic_names`          | Map of created Topic names: `{ topic_name = name }`.                                                                         |  
| `subscription_ids`     | Map of created Subscription IDs: `{ subscription_key = id }`.                                                                |  
| `subscription_sub_ids` | Map of server-generated unique `sub_id`s for created Subscriptions: `{ subscription_key = sub_id }`.                        |  

## Examples  

For more usage patterns, see the [`examples/`](./examples) directory (if present):  
- `create-project-with-topics-and-subscriptions`: Creates a new project with defined Topics and corresponding Subscriptions.  
- `reuse-project-add-topics-subscriptions`: Reuses an existing project and adds new Topics and Subscriptions.  

## Important Notes  

- 🔍 **Project Identification Mechanism**: The module uses the `data.alibabacloudstack_datahub_projects` data source to query projects. It **does not support exact matching by actual project ID (non-name)**. Always populate `project_id` with the project’s **name**.  
- 📜 **Strict Topic Schema Requirement**: For `TUPLE`-type Topics, `record_schemas` **must be explicitly defined**, or Terraform validation will fail. `BLOB`-type Topics do not require this field.  
- ⏳ **Dependency Handling**: The `alibabacloudstack_datahub_subscription` resource explicitly declares `depends_on = [alibabacloudstack_datahub_topic.default]`, ensuring Topics are fully created before Subscriptions are provisioned.  
- 🧩 **Scope Limitation**: This module **only encapsulates Topic and Subscription management capabilities**. It does *not* include features defined in submodules but unused in the main module—e.g., Kafka Groups, VPC whitelists (`project_vpc_ids`).  
- 🚫 **No `create_project` Variable**: The legacy `create_project` toggle has been removed. Project creation vs. reuse is now automatically determined based on whether `project_id` matches an existing project—aligning better with declarative design principles.