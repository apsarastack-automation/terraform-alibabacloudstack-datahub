# 阿里云 DataHub Terraform 主模块（完整项目管理）

该主模块用于在阿里云 Stack 上统一编排和部署 **完整的 DataHub 项目栈**，包括项目、Topic、订阅（Subscription）和 Kafka 消费组（Kafka Group）的一体化创建与管理。它封装了对 `../../modules/datahub` 子模块的调用，提供简洁、可复用的顶层接口，并预置生产就绪的默认配置。

## 功能特性

- ✅ **一键式完整部署**：通过单个模块调用，即可创建或复用 DataHub 项目，并同步配置 Topic、Subscription 和 Kafka Group  
- ✅ **按需启停子资源**：`enable_topics`、`enable_subscriptions`、`enable_kafka_groups` 三开关独立控制各资源层，避免冗余创建  
- ✅ **开箱即用的默认配置**：内置典型 BLOB/TUPLE Topic、基础订阅与 Kafka 组示例，降低上手门槛  
- ✅ **灵活的项目接入模式**：支持通过 `project_id` 复用现有项目，或通过 `project_name` 创建新项目（自动智能识别）  
- ✅ **VPC 网络白名单支持**：可通过 `project_vpc_ids` 显式声明允许访问项目的 VPC 列表，提升安全性  

> ⚠️ **注意**：本主模块**不直接操作底层资源**，所有基础设施均由 `../../modules/datahub` 子模块实现；主模块仅负责参数透传与输出聚合，确保声明式接口简洁一致。

## 使用方法

### 基础用法：使用默认配置快速启动

```hcl
module "datahub" {
  source = "../../modules/datahub"

  project_name    = "my-datahub-prod"
  project_comment = "生产环境实时数据中枢"
}
```
> ✅ 自动创建新项目，并启用默认的 `blob_topic`、`tuple_topic`、`sub1` 订阅及 `kafka_group1` 消费组。

### 进阶用法：自定义全量资源（推荐生产环境）

```hcl
module "datahub" {
  source = "../../modules/datahub"

  # 项目配置
  project_name    = "prod-event-hub"
  project_comment = "核心事件流处理平台"
  project_vpc_ids = ["vpc-xxxxxx1", "vpc-xxxxxx2"]

  # Topic 配置（启用）
  enable_topics = true
  topics = {
    "clickstream" = {
      record_type            = "TUPLE"
      shard_count            = 16
      life_cycle             = 90
      comment                = "用户点击流事件"
      enable_schema_registry = true
      record_schemas = [
        { name = "event_id"   ; type = "STRING" ; allow_null = false ; comment = "事件唯一ID" },
        { name = "user_id"    ; type = "BIGINT" ; allow_null = false },
        { name = "page_url"   ; type = "STRING" ; allow_null = true  },
        { name = "timestamp"  ; type = "TIMESTAMP" ; allow_null = false }
      ]
    }
    "raw_logs" = {
      record_type = "BLOB"
      shard_count = 8
      life_cycle  = 7
      comment     = "Nginx/应用原始日志二进制流"
    }
  }

  # Subscription 配置（启用）
  enable_subscriptions = true
  subscriptions = {
    "flink-joiner" = {
      topic_name       = "clickstream"
      application_name = "flink-join-job"
      comment          = "Flink 实时关联分析任务"
    }
    "logstash-ingest" = {
      topic_name       = "raw_logs"
      application_name = "logstash-to-es"
      comment          = "日志采集写入 Elasticsearch"
    }
  }

  # Kafka Group 配置（启用）
  enable_kafka_groups = true
  kafka_groups = {
    "spark-batch-consumer" = {
      comment    = "Spark 批处理离线分析消费组"
      topic_list = ["clickstream"]
    }
    "kafka-mirror-group" = {
      comment    = "跨集群镜像同步消费组"
      topic_list = ["clickstream", "raw_logs"]
    }
  }
}
```

### 轻量用法：仅管理项目与 Topic（禁用订阅与 Kafka 组）

```hcl
module "datahub" {
  source = "../../modules/datahub"

  project_name = "dev-datahub"
  project_comment = "开发环境测试项目"

  # 仅启用 Topic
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
| `create_project` | 是否创建新项目（**已弃用，仅保留兼容性；实际由 `project_id` 是否命中决定**）。请优先使用 `project_id` 或 `project_name` 控制项目生命周期。 | `bool` | `true` | 否 |
| `project_id` | **现有 DataHub 项目的名称（即 ID）**。若填写且匹配成功，则复用该项目；否则尝试用 `project_name` 创建新项目。⚠️ 注意：此为名称匹配，非唯一 ID 查询。 | `string` | `""` | 否 |
| `project_name` | 新 DataHub 项目的名称。当 `project_id` 未命中时生效，为创建新项目的必需字段。 | `string` | `"tf-datahub-complete"` | 否（当 `project_id` 未命中时必需） |
| `project_comment` | DataHub 项目的简要描述或备注。 | `string` | `"DataHub project created by Terraform"` | 否 |
| `project_vpc_ids` | 允许访问该项目的 VPC ID 列表（网络白名单）。空列表表示不限制（默认开放）。 | `list(string)` | `[]` | 否 |
| `enable_topics` | 是否启用 Topic 创建与管理。设为 `false` 时，`topics` 变量将被忽略。 | `bool` | `true` | 否 |
| `topics` | Topic 配置映射，键为 Topic 名称，值为包含 `record_type`、`shard_count`、`life_cycle`、`comment`、`expand_mode`、`enable_schema_registry` 和 `record_schemas` 的对象。详见下方嵌套结构说明。 | `map(object({ record_type = optional(string, "TUPLE"), shard_count = optional(number, 1), life_cycle = optional(number, 3), comment = optional(string, ""), expand_mode = optional(bool, false), enable_schema_registry = optional(bool, false), record_schemas = optional(list(object({ name = string, type = string, allow_null = optional(bool, false), comment = optional(string, "") })), []) }))` | 见下文默认值 | 否 |
| `enable_subscriptions` | 是否启用 Subscription 创建与管理。设为 `false` 时，`subscriptions` 变量将被忽略。 | `bool` | `true` | 否 |
| `subscriptions` | Subscription 配置映射，键为订阅标识符（任意唯一字符串），值为包含 `topic_name`（必须存在于 `topics` 中）、`application_name` 和 `comment` 的对象。 | `map(object({ topic_name = string, application_name = string, comment = optional(string, "") }))` | `{ "sub1": { topic_name = "blob_topic", application_name = "app_blob_consumer", comment = "Subscription for blob topic" } }` | 否 |
| `enable_kafka_groups` | 是否启用 Kafka Group 创建与管理。设为 `false` 时，`kafka_groups` 变量将被忽略。 | `bool` | `true` | 否 |
| `kafka_groups` | Kafka Group 配置映射，键为 Group 名称，值为包含 `comment`（描述）和 `topic_list`（绑定的 Topic 名称列表，必须存在于 `topics` 中）的对象。 | `map(object({ comment = string, topic_list = list(string) }))` | `{ "kafka_group1": { comment = "Kafka consumer group for data processing", topic_list = ["blob_topic"] } }` | 否 |

> 💡 **关键逻辑说明**：  
> - `project_id` 是查询键（非资源 ID），模块通过 `name_regex` 查询同名项目；因此请确保其值为项目**名称**（DataHub 中项目 ID = 名称）。  
> - `topics` 默认值包含两个典型 Topic：`blob_topic`（BLOB 类型）和 `tuple_topic`（TUPLE 类型，含 Schema）。  
> - `TUPLE` 类型 Topic 的 `record_schemas` 字段为必填（即使为空列表也需显式声明），`BLOB` 类型无需此字段。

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

更多使用场景请参见 [`examples/`](./examples) 目录（需用户自行维护）：
- `create-project-with-topics`：创建项目并定义多个 Topic（禁用订阅与 Kafka 组）  
- `reuse-existing-project`：复用已有项目并仅添加新 Topic 和订阅  
- `full-stack-production`：生产级完整栈（项目 + Topic + Subscription + Kafka Group）  

## 注意事项

- 🔍 **项目识别机制**：主模块完全继承子模块逻辑，**通过 `project_id`（项目名称）进行模糊匹配复用**，不支持真实项目 ID 或精确 ID 查询。务必使用项目**名称**填充 `project_id`。
- 🚫 **`create_project` 变量已弃用**：该变量仅保留向后兼容，**不再影响实际行为**；项目创建/复用逻辑完全由 `project_id` 查询结果驱动。
- 📜 **Topic Schema 强约束**：`TUPLE` 类型 Topic 必须显式定义 `record_schemas`（即使为空 `[]`），否则 Terraform 校验失败；`BLOB` 类型无需此字段。
- ⏳ **隐式依赖已声明**：主模块不声明资源依赖，所有 `depends_on` 关系均由子模块内部处理（如 Subscription 依赖 Topic，Kafka Group 依赖 Project & Topic）。
- 🌐 **VPC 白名单作用域**：`project_vpc_ids` 仅控制项目级网络访问策略，不影响 Topic/Subscription/Kafka Group 的内部通信能力。
- 🧩 **资源开关解耦**：`enable_topics`、`enable_subscriptions`、`enable_kafka_groups` 完全独立，可任意组合启用，互不影响。禁用某类资源时，其对应变量（`topics`/`subscriptions`/`kafka_groups`）将被忽略。