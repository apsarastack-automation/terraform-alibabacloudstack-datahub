# 阿里云 DataHub Terraform 模块

本模块用于在阿里云 Stack 平台上创建和管理 **DataHub 项目**、**Topic**、**订阅** 和 **Kafka 消费组**，为数据流处理提供集成化的基础设施编排能力。

## 功能特性

- 创建新的 DataHub 项目（或复用已有项目）
- 管理 Topic，支持 BLOB 和 TUPLE 两种记录类型
- 配置订阅以实现数据消费
- 创建和管理 Kafka 消费组
- 支持 Topic 结构定义（适用于 TUPLE 类型 Topic）

## 使用方法

### 基础用法：创建 DataHub 项目

```hcl
module "datahub" {
  source = "<module-path>"

  create_project  = true
  project_name    = "my-datahub-project"
  project_comment = "数据流处理 DataHub 项目"
}
```

### 高级用法：创建项目并配置 Topic、订阅和 Kafka 消费组

```hcl
module "datahub" {
  source = "<module-path>"

  create_project  = true
  project_name    = "my-datahub-project"
  project_comment = "数据流处理 DataHub 项目"
  project_vpc_ids = ["vpc-xxxxxxxx"]

  enable_topics = true
  topics = {
    "blob_topic" = {
      record_type = "BLOB"
      shard_count = 3
      life_cycle  = 7
      comment     = "用于二进制数据的 BLOB Topic"
    }
    "tuple_topic" = {
      record_type = "TUPLE"
      shard_count = 3
      life_cycle  = 7
      comment     = "带结构定义的 TUPLE Topic"
      record_schemas = [
        {
          name       = "id"
          type       = "BIGINT"
          allow_null = false
          comment    = "主键"
        },
        {
          name       = "name"
          type       = "STRING"
          allow_null = true
          comment    = "名称字段"
        }
      ]
    }
  }

  enable_subscriptions = true
  subscriptions = {
    "sub1" = {
      topic_name       = "blob_topic"
      application_name = "app_blob_consumer"
      comment          = "Blob Topic 的订阅"
    }
  }

  enable_kafka_groups = true
  kafka_groups = {
    "kafka_group1" = {
      comment    = "数据处理 Kafka 消费组"
      topic_list = ["blob_topic"]
    }
  }
}
```

### 使用现有 DataHub 项目

``hcl
module "datahub" {
  source = "<模块路径>"

  create_project = false
  project_name   = "existing-datahub-project"

  enable_topics = true
  topics = {
    "new_topic" = {
      record_type = "BLOB"
      shard_count = 3
      life_cycle  = 7
      comment     = "在现有项目中创建的新 Topic"
    }
  }
}
```

## 环境依赖

### Terraform 核心

| 名称      | 版本        |
|-----------|-------------|
| Terraform | >= 1.5.6    |

### 提供者

| 名称              | 版本                      |
|-------------------|---------------------------|
| alibabacloudstack | >= 3.18.24, < 3.19.0      |

## 模块变量

### 输入变量

| 名称 | 描述 | 类型 | 默认值 | 必需 |
|------|------|------|--------|------|
| `create_project` | 是否创建新的 DataHub 项目 | `bool` | `true` | 否 |
| `project_name` | DataHub 项目的名称 | `string` | `""` | 否 |
| `project_comment` | DataHub 项目的简要描述 | `string` | `""` | 否 |
| `project_vpc_ids` | 允许访问项目的 VPC ID 列表 | `list(string)` | `[]` | 否 |
| `enable_topics` | 是否启用 Topic 管理 | `bool` | `false` | 否 |
| `topics` | 要创建的 Topic 映射 | `map(object)` | `{}` | 否 |
| `enable_subscriptions` | 是否启用订阅管理 | `bool` | `false` | 否 |
| `subscriptions` | 要创建的订阅映射 | `map(object)` | `{}` | 否 |
| `enable_kafka_groups` | 是否启用 Kafka 消费组管理 | `bool` | `false` | 否 |
| `kafka_groups` | 要创建的 Kafka 消费组映射 | `map(object)` | `{}` | 否 |

### 输出变量

| 名称 | 描述 |
|------|------|
| `project_name` | DataHub 项目的名称 |
| `project_id` | DataHub 项目的 ID |
| `project_create_time` | DataHub 项目的创建时间 |
| `project_exists` | DataHub 项目是否已存在 |
| `project_created` | 是否创建了新的 DataHub 项目 |
| `topic_ids` | 已创建的 Topic ID 映射表 |
| `topic_names` | 已创建的 Topic 名称映射表 |
| `subscription_ids` | 已创建的订阅 ID 映射表 |
| `subscription_sub_ids` | 已创建的订阅 sub_id 映射表 |
| `kafka_group_ids` | 已创建的 Kafka 消费组 ID 映射表 |
| `kafka_group_names` | 已创建的 Kafka 消费组名称映射表 |

## 示例

更多使用场景请参见 [`examples/`](./examples) 目录：
- `create-datahub-project-complete` - 创建 DataHub 项目并配置 Topic、订阅和 Kafka 消费组的完整示例
- `create-project-only` - 仅创建 DataHub 项目的示例
- `create-topics-with-subscriptions` - 创建 Topic 和订阅的示例
- `create-subscriptions-only` - 仅在现有项目中创建订阅的示例
- `create-kafka-groups-only` - 仅在现有项目中创建 Kafka 消费组的示例
- `use-existing-project` - 使用现有 DataHub 项目的示例

## 子模块

- `datahub` - 统一管理所有 DataHub 资源的模块（项目、Topic、订阅、Kafka 消费组）

## 注意事项

- 模块使用 `alibabacloudstack_datahub_projects` 数据源按名称查询现有项目。
- 如果 `create_project` 为 `true` 且项目不存在，将创建新项目。
- 如果 `create_project` 为 `true` 但项目已存在，将使用现有项目。
- 如果 `create_project` 为 `false`，模块将使用 `project_name` 指定的现有项目。
- Topic、订阅和 Kafka 消费组的管理可以独立于项目创建进行。
- 创建新项目时 `project_name` 参数是必需的。
- 项目名称在项目中必须是唯一的。
- 对于 TUPLE 类型的 Topic，必须定义 `record_schemas` 来指定数据结构。

## 支持的资源

* [alibabacloudstack_datahub_project](https://registry.terraform.io/providers/aliyun/alibabacloudstack/latest/docs/resources/datahub_project)
* [alibabacloudstack_datahub_topic](https://registry.terraform.io/providers/aliyun/alibabacloudstack/latest/docs/resources/datahub_topic)
* [alibabacloudstack_datahub_subscription](https://registry.terraform.io/providers/aliyun/alibabacloudstack/latest/docs/resources/datahub_subscription)
* [alibabacloudstack_datahub_kafka_group](https://registry.terraform.io/providers/aliyun/alibabacloudstack/latest/docs/resources/datahub_kafka_group)

## 许可证

MIT 许可证。详情请参见 LICENSE 文件。
