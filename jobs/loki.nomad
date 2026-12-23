
job "loki" {
  datacenters = ["dc1"]
  type        = "service"

  group "loki" {
    count = 1
    shutdown_delay = "10s"

    network {
      port "loki" {
        static = 3100
        to     = 3100
      }
    }

    service {
      name     = "loki"
      port     = "loki"
      provider = "consul"

      check {
        name     = "loki-health"
        type     = "http"
        path     = "/ready"
        interval = "15s"
        timeout  = "5s"
      }
    }

    task "loki" {
      driver = "docker"

      config {
        image = "grafana/loki:3.5.0"
        ports = ["loki"]

        args = [
          "-config.file=/etc/loki/loki-config.yml"
        ]

        volumes = [
          "local/loki-config.yml:/etc/loki/loki-config.yml"
        ]
      }

      template {
        destination = "local/loki-config.yml"
        change_mode = "restart"

        data = <<-EOF
auth_enabled: false

server:
  http_listen_port: 3100
  grpc_listen_port: 9096

common:
  instance_addr: 127.0.0.1
  path_prefix: /loki
  storage:
    filesystem:
      chunks_directory: /loki/chunks
      rules_directory: /loki/rules
  replication_factor: 1
  ring:
    kvstore:
      store: inmemory

schema_config:
  configs:
    - from: "2024-01-01"
      store: tsdb
      object_store: filesystem
      schema: v13
      index:
        prefix: index_
        period: 24h

limits_config:
  allow_structured_metadata: true
  reject_old_samples: true
  reject_old_samples_max_age: 1440h

analytics:
  reporting_enabled: false
EOF
      }

      resources {
        cpu    = 500
        memory = 512
      }
    }
  }
}

