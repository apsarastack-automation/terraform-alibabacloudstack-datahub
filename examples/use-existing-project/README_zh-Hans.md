# 阿里云 DataHub Terraform 主模块（项目与 Topic 管理）

该模块用于在阿里云 Stack 上**复用或创建 DataHub 项目，并在其下统一管理 Topic 资源**，聚焦核心数据通道初始化场景，不涉及订阅（Subscription）和 Kafka 消费组（Kafka Group）等高级功能。

## 功能特性

- ✅ **智能项目识别与复用**：自动通过项目名称查询现有 DataHub 项目；若存在则直接复用，否则按需创建新项目  
- ✅ **Topic 批量声明式管理**：支持为项目批量创建多个 Topic，可灵活配置类型（`TUPLE`/`BLOB`）、分片数、生命周期、注释及 Schema 注册  
- ✅ **结构化 Schema 支持（仅 `TUPLE`）**：为 `TUPLE` 类型 Topic 提供字段级定义能力（`record_schemas`），支持字段名、类型、是否允许空值及注释  
- ✅ **开箱即用的默认配置**：内置合理默认值（如 `record_type = "TUPLE"`、`shard_count = 1`、`life_cycle = 3`），降低初始使用门槛  

> ⚠️ **注意**：本主模块**仅封装了 SubModule 的项目 + Topic 能力**，已显式禁用 Subscription 和 Kafka Group 相关功能（`enable_subscriptions = false`、`enable_kafka_groups = false`）。如需这些高级功能，请直接调用底层 `../../modules/datahub` 子模块。

## 使用方法

### 基础用法：复用现有 DataHub 项目并创建 Topic

```hcl
module "datahub" {
  source = "../../modules/datahub"

  # 必填：指定要复用的现有项目名称（DataHub 中项目 ID 即其名称）
  project_id = "my-existing-project"

  # 可选：以下参数将被忽略（因项目已存在）
  # project_name = "..."
  # project_comment = "..."

  # 启用 Topic 创建（必须设为 true）
  enable_topics = true

  # 定义要创建的 Topic（键为 Topic 名，值为配置对象）
  topics = {
    "user_events" = {
      record_type            = "TUPLE"
      shard_count            = 8
      life_cycle             = 30
      comment                = "用户行为事件流"
      enable_schema_registry = true
      record_schemas = [
        {
          name       = "event_id"
          type       = "STRING"
          allow_null = false
          comment    = "事件唯一标识"
        },
        {
          name       = "user_id"
          type       = "BIGINT"
          allow_null = false
        }
      ]
    }
    "raw_logs" = {
      record_type = "BLOB"
      shard_count = 4
      life_cycle  = 7
      comment     = "原始日志二进制流"
    }
  }
}
```

### 简单用法：创建新 DataHub 项目（含默认 Topic）

```hcl
module "datahub" {
  source = "../../modules/datahub"

  # 必填：新项目的名称（当 project_id 未命中时生效）
  project_name = "new-datahub-project"

  # 可选：项目描述
  # project_comment = "用于实时日志处理"

  # 启用 Topic 创建
  enable_topics = true

  # 使用变量默认值（创建一个名为 "new_topic" 的 BLOB 类型 Topic）
  # topics 已在 variables.tf 中预设默认值，此处可省略
}
```

## 环境依赖

### Terraform Core

| 名称 | 版本 |
|------|------|
| Terraform | >= 1.5.6 |

### Provider

| 名称 | 版本 |
|------|------|
| alibabacloudstack | >= 3.18.24, < 3.19.0 |

## 模块变量

### 输入变量

| 名称 | 描述 | 类型 | 默认值 | 必需 |
|------|------|------|--------|------|
| `project_id` | **现有 DataHub 项目的名称**（即项目 ID）。模块通过此名称查询项目是否存在；若匹配成功，则复用该项目；若为空或未匹配，则尝试用 `project_name` 创建新项目。 | `string` | `""` | 是（复用场景）或否（新建场景） |
| `project_name` | **新 DataHub 项目的名称**。仅在 `project_id` 未命中现有项目时生效，此时为必填项。 | `string` | `""` | 否（复用场景）或是（新建场景） |
| `topics` | Topic 配置映射，键为 Topic 名称，值为包含以下属性的对象：<br>- `record_type`（可选，默认 `"TUPLE"`）<br>- `shard_count`（可选，默认 `1`）<br>- `life_cycle`（可选，默认 `3`）<br>- `comment`（可选，默认 `""`）<br>- `expand_mode`（可选，默认 `false`）<br>- `enable_schema_registry`（可选，默认 `false`）<br>- `record_schemas`（可选，默认 `[]`；**`TUPLE` 类型 Topic 必须显式定义此项**） | `map(object({ record_type = optional(string, "TUPLE"), shard_count = optional(number, 1), life_cycle = optional(number, 3), comment = optional(string, ""), expand_mode = optional(bool, false), enable_schema_registry = optional(bool, false), record_schemas = optional(list(object({ name = string, type = string, allow_null = optional(bool, false), comment = optional(string, "") })), []) }))` | `{ "new_topic": { "record_type": "BLOB", "shard_count": 3, "life_cycle": 7, "comment": "New topic in existing project" } }` | 否 |

> 💡 **关键逻辑说明**：  
> - `project_id` 是**查询键**（非资源 ID），模块通过 `data.alibabacloudstack_datahub_projects` 按 `name_regex` 查询；因此请确保其值为项目**名称**（DataHub 中项目 ID = 名称）。  
> - 若 `project_id` 查询到项目，则 `project_name` 将被忽略；若未查到，则用 `project_name` 创建新项目。  
> - 对于 `TUPLE` 类型 Topic，`record_schemas` 为必需字段（模块内未设默认值，需显式声明）。

### 输出变量

| 名称 | 描述 |
|------|------|
| `project_name` | 实际使用的 DataHub 项目名称（来自复用项目或新创建项目）。 |
| `topic_ids` | 已创建 Topic 的 ID 映射（格式：`{ topic_name = id }`）。 |
| `topic_names` | 已创建 Topic 的名称映射（格式：`{ topic_name = name }`）。 |

## 示例

更多使用场景请参见 [`examples/`](./examples) 目录（示例路径需根据实际项目结构调整）：
- `reuse-existing-project-with-topics`：复用已有项目并创建多个 Topic（含 `TUPLE` Schema）  
- `create-new-project-with-default-topic`：创建新项目并使用默认 Topic 配置  

## 注意事项

- 🔍 **项目识别机制**：模块通过 `data.alibabacloudstack_datahub_projects` 数据源查询项目，**不支持通过真实项目 ID（非名称）精确匹配**。务必使用项目**名称**填充 `project_id`。
- 📜 **Topic Schema 强约束**：`TUPLE` 类型 Topic 必须显式定义 `record_schemas`，否则 Terraform 校验失败；`BLOB` 类型无需此字段。
- 🚫 **无高级功能封装**：本主模块**明确禁用** Subscription 和 Kafka Group 功能，相关变量（如 `enable_subscriptions`, `subscriptions`, `enable_kafka_groups`, `kafka_groups`）在主 Module 层不可见、不可配置。
- ⏳ **依赖关系**：本主模块内部已正确声明 `alibabacloudstack_datahub_topic` 对 `alibabacloudstack_datahub_project` 的依赖（通过 `local.project_name` 间接实现），用户无需额外处理。
- 🌐 **网络策略**：本主模块**不管理**项目级 VPC 白名单（`project_vpc_ids`），该参数仅在底层 SubModule 中定义且未暴露至主 Module。