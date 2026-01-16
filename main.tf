terraform {
  required_providers {
    gitea = {
      source  = "go-gitea/gitea"
      version = "~> 0.5.0"
    }
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "gitea" {
  base_url = var.gitea_base_url
  token    = var.gitea_token
}

provider "docker" {}

resource "gitea_repository" "exam_repo" {
  username    = var.gitea_owner
  name        = var.repo_name
  private     = true
  description = "DevOps exam repository created via Terraform"
}

resource "gitea_repository_branch_protection" "main_protection" {
  username  = var.gitea_owner
  name      = gitea_repository.exam_repo.name
  rule_name = "main"

  required_approvals     = 1
  require_signed_commits = false
}

resource "docker_network" "exam_network" {
  name = "exam-network"
}

resource "docker_image" "nginx" {
  name = "nginx:1.27.4"
}

resource "docker_container" "exam_web_server" {
  name  = "exam-web-server"
  image = docker_image.nginx.name

  ports {
    internal = 80
    external = 8081
  }

  networks_advanced {
    name = docker_network.exam_network.name
  }

  labels {
    label = "project"
    value = "devops-exam"
  }

  labels {
    label = "environment"
    value = "development"
  }

  labels {
    label = "managed-by"
    value = "terraform"
  }
}

resource "docker_image" "curl" {
  name = "curlimages/curl:8.17.0"
}

resource "docker_container" "exam_health_checker" {
  name  = "exam-health-checker"
  image = docker_image.curl.name
  depends_on = [docker_container.exam_web_server]

  networks_advanced {
    name = docker_network.exam_network.name
  }

  command = [
    "sh", "-c",
    "while true; do curl -sf http://exam-web-server:80 || echo 'Health check failed'; sleep 30; done"
  ]

  labels {
    label = "project"
    value = "devops-exam"
  }

  labels {
    label = "environment"
    value = "development"
  }

  labels {
    label = "managed-by"
    value = "terraform"
  }
}
