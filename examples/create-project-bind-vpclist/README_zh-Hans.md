# 阿里云 DataHub 项目（仅创建）Terraform 模块

该模块用于在阿里云 Stack 上**仅创建或复用 DataHub 项目**，不涉及 Topic、订阅、Kafka 消费组等子资源的管理，适用于需要独立生命周期控制项目资源的场景。

## 功能特性

- ✅ **智能项目管理**：自动检测同名 DataHub 项目是否存在；若存在则复用，否则创建新项目  
- ✅ **灵活接入模式**：支持通过 `project_id`（项目名称）复用已有项目，或通过 `project_name` 创建新项目  
- ✅ **网络白名单配置**：可为新建项目指定允许访问的 VPC ID 列表（`project_vpc_ids`）  
- ✅ **轻量无侵入**：不创建任何 Topic/Subscription/Kafka Group，避免资源冗余与依赖耦合  

> ⚠️ **注意**：本模块**仅管理 DataHub 项目层级资源**，所有 Topic、订阅、Kafka 消费组相关功能均**不在本模块能力范围内**。如需完整 DataHub 资源栈，请使用子模块 `../../modules/datahub`。

## 使用方法

### 基础用法：创建新 DataHub 项目

```hcl
module "datahub" {
  source = "../../modules/datahub"

  project_name    = "tf-datahub-prod"
  project_comment = "生产环境数据中枢项目"
  project_vpc_ids = ["vpc-abc123", "vpc-def456"]
}
```

### 复用现有 DataHub 项目

```hcl
module "datahub" {
  source = "../../modules/datahub"

  project_id = "existing-project-name"  # 填写已有项目的名称（即其 ID）
}
```

### 混合模式：优先复用，未命中则创建

```hcl
module "datahub" {
  source = "../../modules/datahub"

  project_id      = "my-project"        # 尝试复用名为 "my-project" 的项目
  project_name    = "my-project"        # 若未找到，则以此名称创建新项目
  project_comment = "由 Terraform 统一纳管"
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
| `project_id` | **现有 DataHub 项目的名称（即其 ID）**。模块将尝试通过该名称查询并复用项目；若查询成功则跳过创建，否则回退至 `project_name` 创建新项目。 | `string` | `""` | 否 |
| `project_name` | **新 DataHub 项目的名称**。仅在 `project_id` 未匹配到现有项目时生效，作为创建新项目的唯一标识。若 `project_id` 为空或未命中，此参数为必需。 | `string` | `"tf-datahub-project-only"` | 否（当 `project_id` 未命中时必需） |
| `project_comment` | DataHub 项目的简要描述或备注信息。 | `string` | `"DataHub project created by Terraform"` | 否 |
| `project_vpc_ids` | 允许访问该 DataHub 项目的 VPC ID 列表（网络白名单）。仅对新建项目生效；复用项目时此参数被忽略。 | `list(string)` | `[]` | 否 |

> 💡 **关键逻辑说明**：  
> - `project_id` 是**查询键**（非资源 ID），模块通过 `data.alibabacloudstack_datahub_projects` 按名称匹配；因此请确保其值为项目**实际名称**（DataHub 中项目 ID = 名称）。  
> - 项目创建/复用行为完全由 `project_id` 查询结果自动决定，**无手动开关（如 `create_project`）**，符合声明式设计原则。  
> - `project_vpc_ids` 仅影响新建项目；复用项目时其网络策略保持原状，不受本模块控制。

### 输出变量

| 名称 | 描述 |
|------|------|
| `project_name` | 实际使用的 DataHub 项目名称（来自复用项目或新创建项目）。 |
| `project_id` | 同 `project_name`（DataHub 项目 ID 即其名称）。 |

## 示例

更多使用场景请参见 [`examples/`](./examples) 目录（如有）：
- `create-new-project`：创建全新 DataHub 项目并配置 VPC 白名单  
- `reuse-existing-project`：复用已有项目，仅输出项目元信息  

## 注意事项

- 🔍 **项目识别机制**：模块通过项目**名称**（即 ID）进行查询与复用，**不支持通过其他字段（如创建时间、标签等）匹配**。务必确保 `project_id` 值与目标项目名称完全一致。
- 🚫 **无子资源管理**：本模块**严格限定于项目层级**，不创建、不修改、不删除任何 Topic、Subscription 或 Kafka Group。相关功能请移步子模块 `../../modules/datahub`。
- 🌐 **VPC 白名单仅作用于新建项目**：若复用已有项目，`project_vpc_ids` 参数将被静默忽略，不会变更原项目网络策略。
- 📜 **项目名称全局唯一**：DataHub 要求项目名称在地域内唯一，重复名称将导致创建失败，请确保 `project_name` 值具备唯一性。
- ⏱️ **输出一致性**：无论项目是复用还是新建，`project_name` 和 `project_id` 输出值始终相同，且均为实际生效的项目名称。