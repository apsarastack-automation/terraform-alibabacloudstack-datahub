# 阿里云 DataHub Terraform 模块

本模块用于在阿里云 Stack 上统一管理 **DataHub 项目、Topic、订阅和 Kafka 消费组**，支持灵活复用现有资源或创建全新资源栈。

## 功能特性

- ✅ **智能项目管理**：自动检测同名 DataHub 项目是否存在；若存在则复用，否则创建新项目  
- ✅ **Topic 全生命周期管理**：支持 `TUPLE`/`BLOB` 类型 Topic，可配置分片数、生命周期、Schema 注册及结构化字段（`record_schemas`）  
- ✅ **订阅（Subscription）管理**：为 Topic 创建应用级订阅，支持自定义 `application_name` 和描述  
- ✅ **Kafka 消费组（Kafka Group）管理**：创建消费组并绑定指定 Topic 列表，适用于 Kafka 协议接入场景  
- ✅ **按需启用**：所有子资源（Topic/Subscription/Kafka Group）均通过布尔开关独立控制，避免冗余创建  

> ⚠️ **注意**：本模块**不支持**直接使用已有项目 ID（如 `project_id`）作为唯一标识创建/复用项目。项目识别基于 `name_regex` 查询，因此**项目名称必须全局唯一**；若需精确匹配已有项目，请确保 `project_id` 变量值与项目实际名称一致（因 DataHub 项目 ID 即为其名称）。

## 使用方法

### 基础用法：复用或创建 DataHub 项目（无需 Topic/订阅/消费组）

```hcl
module "datahub" {
  source = "<Module Path>"

  # 复用现有项目（推荐：提供 project_id 或 project_name）
  project_id = "my-existing-project"  # 若已知项目名称，填入此处即可复用

  # 或创建新项目（仅当 project_id 未命中时触发）
  # project_name    = "new-datahub-project"
  # project_comment = "用于实时日志处理"
}
```

### 高级用法：创建项目并配置 Topic、订阅和 Kafka 消费组

```hcl
module "datahub" {
  source = "<Module Path>"

  # 项目配置（自动判断：存在则复用，不存在则创建）
  project_name    = "prod-datahub"
  project_comment = "生产环境数据流中枢"
  project_vpc_ids = ["vpc-abc123", "vpc-def456"]  # 允许访问的 VPC 列表

  # 启用 Topic 管理
  enable_topics = true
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
      comment     = "原始日志二进制流"
    }
  }

  # 启用 Subscription 管理
  enable_subscriptions = true
  subscriptions = {
    "flink-processor" = {
      topic_name       = "user_events"
      application_name = "flink-realtime-job"
      comment          = "Flink 实时计算任务订阅"
    }
  }

  # 启用 Kafka Group 管理
  enable_kafka_groups = true
  kafka_groups = {
    "spark-consumer-group" = {
      comment    = "Spark Streaming 消费组"
      topic_list = ["user_events", "raw_logs"]
    }
  }
}
```

### 进阶用法：仅管理 Topic/订阅/消费组（不操作项目）

```hcl
module "datahub" {
  source = "<Module Path>"

  # 必须提供 project_id 或 project_name 指向已有项目
  project_id = "existing-project-name"

  # 仅创建 Topic（其他资源禁用）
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

  # 订阅和 Kafka 组保持禁用（默认值）
  # enable_subscriptions = false
  # enable_kafka_groups  = false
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
| `project_id` | DataHub 项目的**名称**（即 ID）。用于查询并复用现有项目。若填写且匹配成功，则跳过创建；若为空或不匹配，则尝试用 `project_name` 创建新项目。 | `string` | `""` | 否 |
| `project_name` | DataHub 新项目的名称。仅在 `project_id` 未命中现有项目时生效，为必填项。 | `string` | `""` | 否（当 `project_id` 未命中时必需） |
| `project_comment` | DataHub 项目的简要描述。 | `string` | `""` | 否 |
| `project_vpc_ids` | 允许访问该项目的 VPC ID 列表（白名单）。 | `list(string)` | `[]` | 否 |
| `enable_topics` | 是否启用 Topic 创建与管理。 | `bool` | `false` | 否 |
| `topics` | Topic 配置映射，键为 Topic 名称，值为包含 `record_type`、`shard_count` 等属性的对象。详见下方嵌套结构说明。 | `map(object({ record_type = optional(string, "TUPLE"), shard_count = optional(number, 1), life_cycle = optional(number, 3), comment = optional(string, ""), expand_mode = optional(bool, false), enable_schema_registry = optional(bool, false), record_schemas = optional(list(object({ name = string, type = string, allow_null = optional(bool, false), comment = optional(string, "") })), []) }))` | `{}` | 否 |
| `enable_subscriptions` | 是否启用 Subscription 创建与管理。 | `bool` | `false` | 否 |
| `subscriptions` | Subscription 配置映射，键为订阅 ID，值为包含 `topic_name`、`application_name` 等属性的对象。 | `map(object({ topic_name = string, application_name = string, comment = optional(string, "") }))` | `{}` | 否 |
| `enable_kafka_groups` | 是否启用 Kafka Group 创建与管理。 | `bool` | `false` | 否 |
| `kafka_groups` | Kafka Group 配置映射，键为 Group 名称，值为包含 `comment`、`topic_list` 属性的对象。 | `map(object({ comment = string, topic_list = list(string) }))` | `{}` | 否 |

> 💡 **关键逻辑说明**：  
> - `project_id` 是**查询键**（非资源 ID），模块通过 `data.alibabacloudstack_datahub_projects` 按 `name_regex` 查询；因此请确保其值为项目**名称**（DataHub 中项目 ID = 名称）。  
> - 若 `project_id` 查询到项目，则 `project_name` 将被忽略；若未查到，则用 `project_name` 创建新项目。  
> - 对于 `TUPLE` 类型 Topic，`record_schemas` 为必需字段（模块内未设默认值，需显式声明）。

### 输出变量

| 名称 | 描述 |
|------|------|
| `project_name` | 实际使用的 DataHub 项目名称（来自复用项目或新创建项目）。 |
| `project_id` | 同 `project_name`（DataHub 项目 ID 即其名称）。 |
| `topic_ids` | 已创建 Topic 的 ID 映射（格式：`{ topic_name = id }`）。 |
| `topic_names` | 已创建 Topic 的名称映射（格式：`{ topic_name = name }`）。 |
| `subscription_ids` | 已创建 Subscription 的 ID 映射（格式：`{ subscription_key = id }`）。 |
| `subscription_sub_ids` | 已创建 Subscription 的服务端生成唯一标识 `sub_id` 映射（格式：`{ subscription_key = sub_id }`）。 |
| `kafka_group_ids` | 已创建 Kafka Group 的 ID 映射（格式：`{ group_name = id }`）。 |
| `kafka_group_names` | 已创建 Kafka Group 的名称映射（格式：`{ group_name = group_name }`）。 |

## 示例

更多使用场景请参见 [`examples/`](./examples) 目录：
- `create-project-with-topics`：创建项目并定义多个 Topic  
- `reuse-existing-project`：复用已有项目并仅添加新 Topic 和订阅  
- `kafka-integration`：配置 Kafka Group 绑定多个 Topic，支持 Kafka 协议消费  

## 注意事项

- 🔍 **项目识别机制**：模块通过 `data.alibabacloudstack_datahub_projects` 数据源查询项目，**不支持通过真实项目 ID（非名称）精确匹配**。务必使用项目**名称**填充 `project_id`。
- 🚫 **无 `create_project` 变量**：本模块已移除旧版 `create_project` 开关，改由 `project_id` 是否命中自动决策，更符合声明式设计。
- 📜 **Topic Schema 强约束**：`TUPLE` 类型 Topic 必须显式定义 `record_schemas`，否则 Terraform 校验失败；`BLOB` 类型无需此字段。
- ⏳ **依赖关系**：  
  - `alibabacloudstack_datahub_subscription` 依赖 `alibabacloudstack_datahub_topic`（`depends_on` 已声明）  
  - `alibabacloudstack_datahub_kafka_group` 依赖 `alibabacloudstack_datahub_project` 和 `alibabacloudstack_datahub_topic`（`depends_on` 已声明）  
- 🌐 **VPC 白名单**：`project_vpc_ids` 仅控制项目级网络访问策略，不影响 Topic/Subscription/Kafka Group 的内部通信。
- 🧩 **资源独立性**：Topic、Subscription、Kafka Group 的启用开关完全解耦，可任意组合启用，互不影响。