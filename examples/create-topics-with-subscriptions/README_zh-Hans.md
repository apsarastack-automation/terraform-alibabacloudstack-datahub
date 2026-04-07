# 阿里云 DataHub Topic 与订阅 Terraform 模块

该模块用于在阿里云 Stack 上快速创建 **DataHub 项目，并统一管理其下的 Topic 和 Subscription（订阅）**，适用于流式数据接入与消费场景。

## 功能特性

- ✅ **智能项目管理**：自动检测同名 DataHub 项目是否存在；若存在则复用，否则创建新项目  
- ✅ **Topic 全生命周期管理**：支持 `TUPLE`/`BLOB` 类型 Topic，可配置分片数、生命周期、Schema 注册及结构化字段（`record_schemas`）  
- ✅ **Subscription（订阅）管理**：为 Topic 创建应用级订阅，支持自定义 `application_name` 和描述  
- ✅ **按需启用**：Topic 和 Subscription 均通过布尔开关独立控制，避免冗余创建  

> ⚠️ **注意**：本模块**不支持**直接使用已有项目 ID（如 `project_id`）作为唯一标识创建/复用项目。项目识别基于 `name_regex` 查询，因此**项目名称必须全局唯一**；若需精确匹配已有项目，请确保 `project_id` 变量值与项目实际名称一致（因 DataHub 项目 ID 即为其名称）。

## 使用方法

### 基础用法：创建新项目并配置 Topic 与订阅

```hcl
module "datahub" {
  source = "../../modules/datahub"

  project_name    = "tf-datahub-topics-subscriptions"
  project_comment = "DataHub 项目，含 Topic 和订阅"

  enable_topics        = true
  topics               = var.topics
  enable_subscriptions = true
  subscriptions        = var.subscriptions
}
```

### 高级用法：复用现有项目并仅添加 Topic 与订阅

```hcl
module "datahub" {
  source = "../../modules/datahub"

  # 复用已有项目（填入项目名称即可）
  project_id = "existing-project-name"

  # 仅启用 Topic 和 Subscription，不创建新项目
  enable_topics        = true
  enable_subscriptions = true

  topics = {
    "metrics_topic" = {
      record_type = "TUPLE"
      shard_count = 2
      life_cycle  = 15
      comment     = "监控指标 Topic"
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
      comment          = "Prometheus 指标采集订阅"
    }
  }
}
```

### 最小化用法：仅创建项目（无 Topic / 订阅）

```hcl
module "datahub" {
  source = "../../modules/datahub"

  project_name    = "standalone-datahub-project"
  project_comment = "仅用于资源占位的 DataHub 项目"

  # 禁用 Topic 和 Subscription（默认值即为 false，可省略）
  enable_topics        = false
  enable_subscriptions = false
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
| `project_name` | DataHub 新项目的名称。仅在 `project_id` 未命中现有项目时生效，为必填项。 | `string` | `"tf-datahub-topics-subscriptions"` | 否（当 `project_id` 未命中时必需） |
| `project_comment` | DataHub 项目的简要描述。 | `string` | `"DataHub 项目 with topics and subscriptions"` | 否 |
| `topics` | Topic 配置映射，键为 Topic 名称，值为包含 `record_type`、`shard_count`、`life_cycle` 等属性的对象。详见下方嵌套结构说明。 | `map(object({ record_type = optional(string, "TUPLE"), shard_count = optional(number, 1), life_cycle = optional(number, 3), comment = optional(string, ""), expand_mode = optional(bool, false), enable_schema_registry = optional(bool, false), record_schemas = optional(list(object({ name = string, type = string, allow_null = optional(bool, false), comment = optional(string, "") })), []) }))` | `{ "data_topic": { "record_type": "BLOB", "shard_count": 3, "life_cycle": 7, "comment": "Data topic for streaming" } }` | 否 |
| `subscriptions` | Subscription 配置映射，键为订阅 ID，值为包含 `topic_name`、`application_name`、`comment` 属性的对象。 | `map(object({ topic_name = string, application_name = string, comment = optional(string, "") }))` | `{ "data_sub": { "topic_name": "data_topic", "application_name": "data_consumer", "comment": "Subscription for data topic" } }` | 否 |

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

## 示例

更多使用场景请参见 [`examples/`](./examples) 目录（如存在）：
- `create-project-with-topics-and-subscriptions`：创建项目并定义 Topic 与对应订阅  
- `reuse-project-add-topics-subscriptions`：复用已有项目并新增 Topic 与订阅  

## 注意事项

- 🔍 **项目识别机制**：模块通过 `data.alibabacloudstack_datahub_projects` 数据源查询项目，**不支持通过真实项目 ID（非名称）精确匹配**。务必使用项目**名称**填充 `project_id`。
- 📜 **Topic Schema 强约束**：`TUPLE` 类型 Topic 必须显式定义 `record_schemas`，否则 Terraform 校验失败；`BLOB` 类型无需此字段。
- ⏳ **依赖关系**：`alibabacloudstack_datahub_subscription` 资源已显式声明 `depends_on = [alibabacloudstack_datahub_topic.default]`，确保 Topic 创建完成后再创建订阅。
- 🧩 **功能范围限定**：本模块**仅封装 Topic 与 Subscription 管理能力**，不包含 Kafka Group、VPC 白名单（`project_vpc_ids`）等子模块中定义但主模块未引用的功能。
- 🚫 **无 `create_project` 变量**：本模块已移除旧版 `create_project` 开关，改由 `project_id` 是否命中自动决策，更符合声明式设计。