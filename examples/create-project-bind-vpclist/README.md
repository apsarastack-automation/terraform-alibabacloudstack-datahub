=====
# Alibaba Cloud DataHub Project (Creation-Only) Terraform Module

This module is designed to **create or reuse a DataHub project only** on Alibaba Cloud Stack. It does **not manage sub-resources** such as Topics, Subscriptions, or Kafka consumer groups, making it suitable for scenarios where the project resource requires independent lifecycle management.

## Features

- ✅ **Intelligent Project Management**: Automatically detects whether a DataHub project with the same name already exists; reuses it if found, otherwise creates a new one  
- ✅ **Flexible Access Modes**: Supports reusing an existing project via `project_id` (i.e., project name), or creating a new project via `project_name`  
- ✅ **VPC Whitelist Configuration**: Allows specifying a list of permitted VPC IDs (`project_vpc_ids`) for newly created projects  
- ✅ **Lightweight & Non-Intrusive**: Creates **no Topics, Subscriptions, or Kafka Groups**, avoiding resource redundancy and dependency coupling  

> ⚠️ **Note**: This module **manages only DataHub project-level resources**. All functionality related to Topics, Subscriptions, and Kafka consumer groups is **explicitly out of scope** for this module. For a complete DataHub resource stack, please use the submodule `../../modules/datahub`.

## Usage

### Basic Usage: Creating a New DataHub Project

```hcl
module "datahub" {
  source = "../../modules/datahub"

  project_name    = "tf-datahub-prod"
  project_comment = "Production environment data hub project"
  project_vpc_ids = ["vpc-abc123", "vpc-def456"]
}
```

### Reusing an Existing DataHub Project

```hcl
module "datahub" {
  source = "../../modules/datahub"

  project_id = "existing-project-name"  # Specify the name (i.e., ID) of the existing project
}
```

### Hybrid Mode: Prefer Reuse, Fall Back to Creation

```hcl
module "datahub" {
  source = "../../modules/datahub"

  project_id      = "my-project"        # Attempt to reuse a project named "my-project"
  project_name    = "my-project"        # If not found, create a new project with this name
  project_comment = "Managed uniformly by Terraform"
}
```

## Environment Dependencies

### Terraform Core

| Name       | Version     |
|------------|-------------|
| Terraform  | >= 1.5.6    |

### Provider

| Name              | Version                  |
|-------------------|--------------------------|
| alibabacloudstack | >= 3.18.24, < 3.19.0     |

## Module Variables

### Input Variables

| Name               | Description                                                                                                                               | Type         | Default Value                           | Required?                                    |
|--------------------|-------------------------------------------------------------------------------------------------------------------------------------------|--------------|-----------------------------------------|----------------------------------------------|
| `project_id`       | **Name (i.e., ID) of an existing DataHub project**. The module attempts to look up and reuse the project by this name; if found, creation is skipped; otherwise, falls back to `project_name` to create a new one. | `string`     | `""`                                    | No                                           |
| `project_name`     | **Name for a new DataHub project**. Takes effect only when `project_id` does not match an existing project, serving as the unique identifier for project creation. Required if `project_id` is empty or unmatched. | `string`     | `"tf-datahub-project-only"`             | No (but required when `project_id` is unmatched) |
| `project_comment`  | Brief description or comment for the DataHub project.                                                                                   | `string`     | `"DataHub project created by Terraform"` | No                                           |
| `project_vpc_ids`  | List of VPC IDs allowed to access this DataHub project (network whitelist). Applies **only to newly created projects**; ignored when reusing an existing project. | `list(string)` | `[]`                                    | No                                           |

> 💡 **Key Logic Notes**:  
> - `project_id` serves as a **lookup key** (not a resource ID); the module matches projects by name using `data.alibabacloudstack_datahub_projects`. Therefore, ensure its value exactly matches the project’s **actual name** (in DataHub, project ID = name).  
> - Project creation/reuse behavior is **fully determined automatically** based on the `project_id` lookup result — there is **no manual toggle (e.g., `create_project`)**, adhering to declarative design principles.  
> - `project_vpc_ids` affects **only newly created projects**; when reusing an existing project, its network policies remain unchanged and are **not managed** by this module.

### Output Variables

| Name           | Description                                               |
|----------------|-----------------------------------------------------------|
| `project_name` | The actual DataHub project name used (either reused or newly created). |
| `project_id`   | Identical to `project_name` (in DataHub, project ID equals its name). |

## Examples

For more usage scenarios, see the [`examples/`](./examples) directory (if available):
- `create-new-project`: Creates a brand-new DataHub project and configures a VPC whitelist  
- `reuse-existing-project`: Reuses an existing project and outputs only its metadata  

## Important Notes

- 🔍 **Project Identification Mechanism**: Projects are looked up and reused **by name only** (i.e., ID). Matching by other attributes (e.g., creation time, tags) is **not supported**. Ensure `project_id` exactly matches the target project’s name.  
- 🚫 **No Sub-resource Management**: This module is **strictly limited to the project level** — it **does not create, modify, or delete** any Topics, Subscriptions, or Kafka Groups. For such capabilities, refer to the submodule `../../modules/datahub`.  
- 🌐 **VPC Whitelist Applies Only to New Projects**: When reusing an existing project, the `project_vpc_ids` parameter is **silently ignored**, and the original project’s network policy remains unaffected.  
- 📜 **Project Names Are Regionally Unique**: DataHub enforces global uniqueness of project names within a region. Duplicate names will cause creation to fail — ensure `project_name` is unique.  
- ⏱️ **Consistent Outputs**: Regardless of whether the project is reused or newly created, the output values of `project_name` and `project_id` are always identical and reflect the **actual, effective project name**.