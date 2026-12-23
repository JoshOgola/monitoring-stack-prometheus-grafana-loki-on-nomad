
job "promtail" {
  datacenters = ["dc1"]
  type        = "service"

  group "promtail" {
    count = 1
    shutdown_delay = "10s"

    network {
      port "promtail" {
        static = 9080
        to     = 9080
      }
    }

    service {
      name     = "promtail"
      port     = "promtail"
      provider = "consul"

      check {
        name     = "promtail-health"
        type     = "http"
        path     = "/ready"
        interval = "15s"
        timeout  = "5s"
      }
    }

    task "promtail" {
      driver = "docker"

      config {
        image = "grafana/promtail:3.5.0"
        ports = ["promtail"]

        args = [
          "-config.file=/etc/promtail/config.yml"
        ]

        volumes = [
          "local/promtail-config.yml:/etc/promtail/config.yml",
          "/var/run/docker.sock:/var/run/docker.sock"
        ]
      }

      template {
        destination = "local/promtail-config.yml"
        change_mode = "restart"

        data = <<-EOF
server:
  http_listen_port: 9080
  grpc_listen_port: 0

positions:
  filename: /tmp/positions.yaml

clients:
  - url: http://host.docker.internal:3100/loki/api/v1/push

scrape_configs:
  - job_name: docker
    docker_sd_configs:
      - host: unix:///var/run/docker.sock
        refresh_interval: 5s

    relabel_configs:
      - source_labels:
          - __meta_docker_container_name
        regex: '/(.*)'
        target_label: container

      - source_labels:
          - __meta_docker_container_image
        target_label: image

      - source_labels:
          - __meta_docker_container_log_stream
        target_label: stream

      - source_labels:
          - __meta_docker_container_id
        target_label: container_id
EOF
      }

      resources {
        cpu    = 300
        memory = 256
      }
    }
  }
}

