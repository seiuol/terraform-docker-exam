variable "gitea_base_url" {
  description = "Base URL of the Gitea server (e.g., http://localhost:3000)"
  type        = string
}

variable "gitea_token" {
  description = "Access token for Gitea API"
  type        = string
  sensitive   = true
}

variable "gitea_owner" {
  description = "Username of the Gitea account"
  type        = string
}

variable "repo_name" {
  description = "Name of the repository to create"
  type        = string
  default     = "terraform-docker-exam"
}
