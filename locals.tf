locals {
  org     = "tf-core"
  project = "ticketing"

  namespace = local.project

  infra = {
    lb = {
      listener_port = 80
    }

    lt = {
      service_port = 8080
      image_tag    = "4.0"
    }

    asg = {
      deploy_version = "1.0.0"
    }
  }
}
