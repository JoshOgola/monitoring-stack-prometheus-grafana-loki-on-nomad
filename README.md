# Springer Capital – Monitoring Stack on Nomad

**Project Status:** Work in Progress  
**Date:** 22 December 2026  
**Environment:** Local development environment (Ubuntu on WSL)

## 1. Project Overview

This project involves deploying and configuring a monitoring stack using HashiCorp Nomad and Consul.

The objective is to establish infrastructure monitoring, metrics collection, service health checks, and visualisation, with Loki integration planned for centralised log aggregation.

The implementation is being developed incrementally as part of my DevOps internship activities at Springer Capital.

## 2. Technology Stack

- **HashiCorp Nomad:** Container workload orchestration.
- **HashiCorp Consul:** Service discovery and health checks.
- **Docker:** Container runtime.
- **Prometheus:** Metrics collection and monitoring.
- **Node Exporter:** Host-level metrics collection.
- **Grafana:** Metrics visualisation and monitoring dashboards.
- **Nginx:** Test service for deployment and health-check validation.
- **Loki and Promtail:** Planned log aggregation components.

## 3. Current Architecture

The current implementation uses Nomad to deploy containerised services, with Consul handling service registration and health checks.

Prometheus collects metrics from itself and Node Exporter. Grafana connects to Prometheus as its metrics data source.

```text
                 Local Development Environment
                            |
                      Nomad Cluster
                            |
          +-----------------+-----------------+
          |                 |                 |
        Consul           Prometheus          Grafana
     Service Discovery   Metrics             Visualisation
     Health Checks       Collection               |
                            |                      |
                       Node Exporter        Prometheus Data
                       Host Metrics             Source
          |
        Nginx
     Test Service

     Loki + Promtail
     Planned Integration
```

## 4. Project Structure

```text
springer-devops-3/
├── configs/
│   ├── nomad.hcl
│   └── prometheus/
│       └── prometheus.yml
│
└── jobs/
    ├── grafana.nomad
    ├── prometheus.nomad
    ├── node-exporter.nomad
    └── nginx.nomad
```

## 5. Work Completed

The following implementation milestones have been achieved:

- Configured the local Nomad and Consul development environment.
- Configured the Nomad Docker driver.
- Created Nomad job specifications for Nginx, Node Exporter, Prometheus, and Grafana.
- Deployed Nginx and registered it with Consul.
- Deployed Node Exporter for host-level metrics collection.
- Configured Prometheus scraping for Prometheus and Node Exporter.
- Deployed Prometheus and verified that its monitored targets were reporting as UP.
- Deployed Grafana and verified its health endpoint.
- Registered Grafana with Consul and confirmed its health check was passing.
- Added Prometheus successfully as a Grafana data source and verified API connectivity.

## 6. Validation Performed

The following checks have been performed:

| Component | Validation | Result |
|---|---|---|
| Nomad | Job deployment and allocation checks | Running services |
| Consul | Service registration and health checks | Passing |
| Nginx | HTTP health check | Healthy |
| Node Exporter | Prometheus target discovery | UP |
| Prometheus | Health endpoint and targets API | Healthy |
| Grafana | `/api/health` endpoint | HTTP 200 |
| Grafana–Prometheus | Save & test | Successful |

## 7. Outstanding Work

The project is still under development. Remaining activities include:

1. Deploy Loki on Nomad.
2. Configure Promtail for log collection and forwarding to Loki.
3. Integrate Loki as a Grafana data source.
4. Build Grafana dashboards for infrastructure metrics.
5. Test metrics collection and centralised log visibility.
6. Perform troubleshooting, validation, and final documentation.
7. Capture implementation evidence and prepare the final project report.

## 8. Security Considerations

- This repository documents a local development implementation.
- Development credentials must not be reused in production.
- Authentication credentials and secrets should be managed securely and excluded from public version control.
- Monitoring services should not be exposed publicly without appropriate authentication, access controls, and network security.

## 9. Project Objective

The intended outcome is a functional monitoring and observability stack deployed through HashiCorp Nomad, providing infrastructure metrics, service health monitoring, visualisation, and centralised log aggregation.

**Current milestone:** Prometheus and Grafana have been deployed and successfully integrated. Loki and the remaining observability components are pending.
