job "node-exporter" {
  datacenters = ["dc1"]
  type        = "service"

  group "node-exporter" {
    count = 1

    network {
      port "metrics" {
        static = 9100
        to     = 9100
      }
    }

    service {
      name     = "node-exporter"
      port     = "metrics"
      provider = "consul"

      check {
        name     = "node-exporter-health"
        type     = "http"
        path     = "/metrics"
        interval = "15s"
        timeout  = "5s"
      }
    }

    task "node-exporter" {
      driver = "docker"

      config {
        image = "prom/node-exporter:v1.9.1"
        ports = ["metrics"]

        args = [
          "--path.procfs=/host/proc",
          "--path.sysfs=/host/sys",
          "--path.rootfs=/host/root",
          "--collector.filesystem.mount-points-exclude=^/(sys|proc|dev|host|etc)($|/)"
        ]

        volumes = [
          "/proc:/host/proc:ro",
          "/sys:/host/sys:ro",
          "/:/host/root:ro,rslave"
        ]
      }

      resources {
        cpu    = 100
        memory = 128
      }
    }
  }
}
