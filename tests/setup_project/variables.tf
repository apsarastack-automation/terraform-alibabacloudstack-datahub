variable "project_name" {
  description = "The name of the DataHub project."
  type        = string
}

variable "project_comment" {
  description = "A brief description or comment about the DataHub project."
  type        = string
  default     = "tfdatahubcomplete"
}