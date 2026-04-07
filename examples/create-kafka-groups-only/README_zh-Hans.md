# 阿里云 DataHub Terraform 主模块（Kafka 消费组管理）

该模块用于在阿里云 Stack 上**为已有 DataHub 项目创建和管理 Kafka 消费组（Kafka Groups）**，支持批量定义、灵活绑定 Topic 列表，并输出标准化资源标识。

> ⚠️ **重要说明**：本主模块**仅封装 Kafka 消费组能力**，不创建/管理 DataHub 项目、Topic 或 Subscription。它通过复用底层 `../../modules/datahub` 子模块实现，但对外暴露的接口严格限定于 Kafka Group 相关功能，符合“最小权限、职责单一”原则。

## 功能特性

- ✅ **Kafka 消费组统一创建**：基于声明式配置，批量创建多个 Kafka Group  
- ✅ **Topic 绑定管理**：每个 Kafka Group 可指定一个或多个已存在的 Topic 名称列表（`topic_list`）  
- ✅ **元数据可追溯**：自动输出各 Kafka Group 的 ID 和名称映射，便于下游模块引用  
- ✅ **零项目侵入**：不创建、不修改 DataHub 项目本身，仅操作 Kafka Group 资源  
- ✅ **安全复用**：强制要求提供 `project_id`（即项目名称），确保操作目标明确且可审计  

> ⚠️ **注意**：本模块**不支持创建新 DataHub 项目**，也不支持创建 Topic 或 Subscription；所有依赖的 Topic 必须**预先存在**于指定项目中。

## 使用方法

### 基础用法：为现有项目创建 Kafka 消费组

```hcl
module "datahub" {
  source = "../../modules/datahub"

  project_id          = "my-existing-project"  # 必填：现有 DataHub 项目的名称（即 ID）
  project_name        = ""                     # 可选：此值将被忽略（因 project_id 已命中项目）

  enable_topics       = false                  # 显式禁用 Topic 管理（默认值）
  enable_kafka_groups = true                   # 启用 Kafka Group 管理（必需）
  kafka_groups = {
    "flink-consumer-group" = {
      comment    = "Flink 实时作业消费组"
      topic_list = ["user_events", "order_logs"]
    }
    "spark-batch-group" = {
      comment    = "Spark 批处理消费组"
      topic_list = ["raw_logs"]
    }
  }
}
```

### 进阶用法：结合默认 Kafka Group 配置快速启动

```hcl
module "datahub" {
  source = "../../modules/datahub"

  project_id          = "prod-datahub"

  # 使用变量默认值中的两个 Kafka Group（无需显式定义 kafka_groups）
  enable_kafka_groups = true
  # kafka_groups 保持未覆盖 → 自动使用 variables.tf 中的默认值：
  #   "kafka_group1": 绑定 ["existing_topic"]，注释为 "Kafka consumer group for data processing"
  #   "kafka_group2": 绑定 ["existing_topic"]，注释为 "Another Kafka consumer group"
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
| `project_id` | **必需**：现有 DataHub 项目的名称（DataHub 中项目 ID 即其名称）。模块将据此复用项目，**不可为空**。 | `string` | - | 是 |
| `project_name` | 仅当 `project_id` 未匹配到项目时生效；本模块场景下**不应设置**（因必须复用已有项目）。若设置，将被忽略。 | `string` | `""` | 否 |
| `topics` | 本模块**不使用**该变量（`enable_topics = true` 已硬编码，但实际由子模块逻辑控制；主模块不暴露 Topic 创建能力）。建议保持默认空值 `{}`。 | `map(object({...}))` | `{}` | 否 |
| `kafka_groups` | Kafka Group 配置映射。键为 Group 名称（唯一标识），值为包含 `comment`（描述）和 `topic_list`（已存在 Topic 名称列表）的对象。 | `map(object({ comment = string, topic_list = list(string) }))` | `{"kafka_group1": { comment = "...", topic_list = ["existing_topic"] }, "kafka_group2": { comment = "...", topic_list = ["existing_topic"] }}` | 否 |

> 💡 **关键约束说明**：  
> - `project_id` 是**唯一必需输入**，且必须与阿里云中已存在的 DataHub 项目名称完全一致；  
> - `kafka_groups` 中 `topic_list` 的每个 Topic 名称**必须已在目标项目中存在**，否则资源创建将失败；  
> - `topics` 变量虽在主模块中声明，但**本主模块不启用 Topic 创建逻辑**（`enable_topics = true` 在子模块中固定，但主模块未提供配置入口，且文档明确限定为 Kafka Group 专用）；因此用户不应依赖此变量创建 Topic。

### 输出变量

| 名称 | 描述 |
|------|------|
| `project_name` | 实际复用的 DataHub 项目名称（等同于输入的 `project_id`）。 |
| `kafka_group_ids` | 创建的 Kafka Group ID 映射（格式：`{ group_name = id }`）。 |
| `kafka_group_names` | 创建的 Kafka Group 名称映射（格式：`{ group_name = group_name }`，即键名本身）。 |

## 示例

### 示例 1：创建两个生产级 Kafka 消费组

```hcl
module "datahub_kafka_groups" {
  source = "../../modules/datahub"

  project_id = "analytics-prod"

  enable_kafka_groups = true
  kafka_groups = {
    "realtime-ml-consumer" = {
      comment    = "实时机器学习模型推理消费组"
      topic_list = ["clickstream_v2", "user_profile_updates"]
    }
    "batch-reporting-group" = {
      comment    = "T+1 报表生成消费组"
      topic_list = ["transaction_events"]
    }
  }
}
```

**输出示例**：
```hcl
output "created_groups" {
  value = {
    project_name      = module.datahub_kafka_groups.project_name
    group_ids         = module.datahub_kafka_groups.kafka_group_ids
    group_names       = module.datahub_kafka_groups.kafka_group_names
  }
}
```

### 示例 2：复用默认 Kafka Group 配置（最小化配置）

```hcl
module "datahub_kafka_groups" {
  source = "../../modules/datahub"

  project_id          = "legacy-etl-system"
  enable_kafka_groups = true
  # kafka_groups 使用默认值，自动创建 kafka_group1 & kafka_group2
}
```

## 注意事项

- 🔑 **`project_id` 是强制且唯一的入口**：必须提供真实存在的 DataHub 项目名称，不可留空或设为占位符。
- 📌 **Topic 必须预先存在**：`kafka_groups.topic_list` 中列出的所有 Topic，必须已在 `project_id` 对应项目中手动创建或通过其他流程部署，本模块**不负责 Topic 生命周期管理**。
- 🧩 **无项目创建能力**：本模块设计目标仅为 Kafka Group 管理，**绝不创建新 DataHub 项目**；若需新建项目，请使用完整版 `../../modules/datahub` 子模块。
- 🌐 **网络与权限独立**：Kafka Group 的访问受 DataHub 项目 VPC 白名单（`project_vpc_ids`）控制，但本主模块**不暴露 `project_vpc_ids` 变量**，该配置需在项目创建阶段完成。
- 📋 **默认值仅为示例**：`kafka_groups` 默认值中的 `"existing_topic"` 仅为示意，实际使用时请务必替换为真实 Topic 名称。
- 🚫 **禁止覆盖 `enable_topics` / `enable_subscriptions`**：主模块代码中已硬编码 `enable_topics = true` 和 `enable_kafka_groups = true`，但 `enable_topics` 对本主模块无实际作用（因未暴露 `topics` 配置入口），用户应忽略该字段语义。