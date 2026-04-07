variable "project_id" {
  description = "The ID of an existing DataHub project. If not set, a new project will be created."
  type        = string
  default     = ""
}

variable "project_name" {
  description = "The name of the DataHub project."
  type        = string
  default     = "tf-datahub-project-only"
}

variable "project_comment" {
  description = "A brief description or comment about the DataHub project."
  type        = string
  default     = "DataHub project created by Terraform"
}

variable "project_vpc_ids" {
  description = "A set of VPC IDs that are allowed to access this DataHub project."
  type        = list(string)
  default     = []
}