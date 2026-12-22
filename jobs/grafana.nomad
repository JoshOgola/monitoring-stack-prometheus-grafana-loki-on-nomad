variable "grafana_admin_password" {
  type      = string
}
job "grafana" {
  datacenters = ["dc1"]
  type = "service"

  group "grafana" {
    count = 1
    shutdown_delay = "10s"

    network {
      port "grafana" {
        static = 3000
        to     = 3000
      }
    }

    service {
      name     = "grafana"
      port     = "grafana"
      provider = "consul"

      check {
        name     = "grafana-health"
        type     = "http"
        path     = "/api/health"
        interval = "15s"
        timeout  = "5s"
      }
    }

    task "grafana" {
      driver = "docker"

      config {
        image = "grafana/grafana:11.6.0"
        ports = ["grafana"]
      }

      env {
        GF_SECURITY_ADMIN_USER     = "admin"
        GF_SECURITY_ADMIN_PASSWORD = var.grafana_admin_password
        GF_USERS_ALLOW_SIGN_UP     = "false"
      }

      resources {
        cpu    = 500
        memory = 512
      }
    }
  }
}

