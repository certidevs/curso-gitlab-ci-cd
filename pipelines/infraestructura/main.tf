terraform {
  required_version = "~> 1.13.0"

  backend "http" {}

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "4.7.0"
    }
  }
}

variable "docker_ca_file" {
  type      = string
  sensitive = true
  default   = ""
}

variable "docker_cert_file" {
  type      = string
  sensitive = true
  default   = ""
}

variable "docker_key_file" {
  type      = string
  sensitive = true
  default   = ""
}

provider "docker" {
  host          = "tcp://docker-infraestructura:2376"
  ca_material   = var.docker_ca_file == "" ? "" : file(var.docker_ca_file)
  cert_material = var.docker_cert_file == "" ? "" : file(var.docker_cert_file)
  key_material  = var.docker_key_file == "" ? "" : file(var.docker_key_file)
}

resource "docker_image" "visitas" {
  name         = "nginx:1.28-alpine"
  keep_locally = true
}

resource "docker_container" "visitas" {
  name        = "visitas"
  image       = docker_image.visitas.image_id
  memory      = 128
  memory_swap = 256

  ports {
    internal = 80
    external = 18081
  }
}
