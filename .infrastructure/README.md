# Randev Smart Booking Platform - Infrastructure

## Table of Contents

- [Architecture Overview](#architecture-overview)
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Kubernetes Deployment](#kubernetes-deployment)
- [Environments](#environments)
- [Services](#services)
- [Database](#database)
- [Monitoring](#monitoring)
- [Security](#security)
- [Troubleshooting](#troubleshooting)

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────────────────┐
│                            CLIENTS                                       │
│  ┌────────────┐  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  │
│  │ Store App  │  │Marketplace   │  │  Admin App   │  │  AI Bot      │  │
│  │ (Flutter)  │  │App (Flutter) │  │  (Flutter)   │  │  (Web)       │  │
│  └─────┬──────┘  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘  │
└────────┼────────────────┼─────────────────┼─────────────────┼──────────┘
         │                │                 │                 │
         ▼                ▼                 ▼                 ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                         API GATEWAY (8080)                              │
│              Spring Cloud Gateway + Circuit Breakers                     │
│                     Rate Limiting, CORS, Auth                            │
└─────┬─────┬──────┬──────┬──────┬──────┬──────┬────────────────────────┘
      │     │      │      │      │      │      │
      ▼     ▼      ▼      ▼      ▼      ▼      ▼
┌─────────┐ ┌─────────┐ ┌─────────┐ ┌─────────┐ ┌─────────┐ ┌─────────┐
│ Booking │ │Business │ │  User   │ │Notification│ │  AI-Bot │ │  Chat   │
│ (8081)  │ │(8082)   │ │(8083)   │ │  (8084)   │ │ (8085)  │ │(8086)   │
└────┬────┘ └────┬────┘ └────┬────┘ └────┬─────┘ └────┬────┘ └────┬────┘
     │           │           │            │            │           │
     └───────────┴───────────┴────────────┴────────────┴───────────┘
                                  │
                    ┌─────────────┴──────────────┐
                    ▼                              ▼
            ┌──────────────┐            ┌─────────────────┐
            │   PostgreSQL  │            │     Kafka       │
            │  (8 databases)│            │  + Zookeeper    │
            └──────────────┘            └─────────────────┘
                         │
                  ┌──────┴──────┐
                  ▼             ▼
            ┌──────────┐  ┌──────────┐
            │  Redis   │  │ Keycloak │
            │  (Cache) │  │  (Auth)  │
            └──────────┘  └──────────┘
```

### Service Mesh & Communication

- **Synchronous**: REST APIs via Gateway, gRPC for internal service-to-service
- **Asynchronous**: Kafka for event-driven communication
- **Caching**: Redis for distributed caching and session storage
- **Authentication**: Keycloak (OIDC/OAuth2)
- **Authorization**: RBAC via Keycloak + service-level permissions

---

## Prerequisites

| Tool | Version | Purpose | Install Command |
|------|---------|---------|----------------|
| Docker | 24+ | Container runtime | [Get Docker](https://docs.docker.com/get-docker/) |
| Docker Compose | 2.23+ | Local orchestration | Included with Docker |
| kubectl | 1.29+ | Kubernetes CLI | `brew install kubectl` |
| kustomize | 5.3+ | K8s manifest management | `brew install kustomize` |
| Java | 21+ | Backend services | `sdk install java 21-tem` |
| Flutter | 3.19+ | Mobile apps | [Install Flutter](https://docs.flutter.dev/get-started/install) |
| Gradle | 8.5+ | Build system | Included wrapper |

### Quick Prerequisites Check

```bash
./scripts/setup.sh deps
```

---

## Quick Start

### Option 1: Docker Compose (Recommended for Development)

```bash
# Clone and navigate
cd randev-monorepo

# Full local stack (infrastructure + all services)
docker compose up -d

# Or use the setup script
./scripts/setup.sh all

# Check health
curl http://localhost:8080/actuator/health

# View logs
docker compose logs -f gateway-service
```

### Option 2: Kubernetes (Local)

```bash
# Prerequisites: A local K8s cluster (kind, minikube, k3d)
kind create cluster --name randev

# Deploy to local environment
./scripts/deploy.sh local

# Verify
kubectl get pods -n randev-local
kubectl get svc -n randev-local
```

### Option 3: Individual Services

```bash
# Start infrastructure only
docker compose up -d postgres-gateway redis zookeeper kafka keycloak

# Build and run a specific service
./gradlew :booking-service:bootRun
```

---

## Kubernetes Deployment

### Directory Structure

```
.infrastructure/
├── base/                          # Shared base manifests
│   ├── kustomization.yaml         # Base kustomization
│   ├── namespace.yaml             # Namespace definition
│   ├── database/                  # Infrastructure services
│   │   ├── postgres-deployment.yaml
│   │   ├── kafka-deployment.yaml
│   │   └── redis-deployment.yaml
│   ├── gateway-service/           # API Gateway (with ingress)
│   │   ├── configmap.yaml
│   │   ├── deployment.yaml
│   │   ├── service.yaml
│   │   ├── ingress.yaml
│   │   ├── hpa.yaml
│   │   └── pdb.yaml
│   └── <service>/                 # Each backend service
│       ├── configmap.yaml
│       ├── deployment.yaml
│       ├── service.yaml
│       ├── hpa.yaml
│       └── pdb.yaml
└── overlays/                      # Environment overlays
    ├── local/                     # Single replica, no HPA
    ├── staging/                   # 2 replicas, staging images
    └── production/                # 3+ replicas, strict limits
```

### Deploy Commands

| Environment | Command |
|-------------|---------|
| **Local** | `./scripts/deploy.sh local` |
| **Staging** | `./scripts/deploy.sh staging --tag v1.2.3` |
| **Production** | `./scripts/deploy.sh production --tag v1.2.3` |

### Manual Kustomize

```bash
# Preview manifests
kustomize build .infrastructure/overlays/staging

# Apply
kustomize build .infrastructure/overlays/staging | kubectl apply -f -

# Verify
kubectl get all -n randev-staging
```

### Update Image Tags

```bash
# Update specific services
cd .infrastructure/overlays/staging
kustomize edit set image booking-service=ghcr.io/randev/booking-service:v1.2.3
kustomize edit set image user-service=ghcr.io/randev/user-service:v1.2.3
```

---

## Environments

### Local

| Setting | Value |
|---------|-------|
| Replicas | 1 per service |
| Resources | 50m CPU / 128Mi memory requests |
| HPA | Disabled |
| Images | Built locally, `latest` tag |
| Ingress | None (port-forward or NodePort) |
| Database | In-cluster PostgreSQL |

```bash
# Access gateway via port-forward
kubectl port-forward -n randev-local svc/local-gateway-service 8080:80
```

### Staging

| Setting | Value |
|---------|-------|
| Replicas | 2 per service |
| Resources | 150m CPU / 256Mi memory requests |
| HPA | 2-6 replicas, 70% CPU target |
| Images | GHCR, `staging-latest` or commit SHA |
| Ingress | `api.staging.randev.io` |
| SSL | Let's Encrypt staging |

### Production

| Setting | Value |
|---------|-------|
| Replicas | 3 per service |
| Resources | 250m CPU / 512Mi memory requests |
| HPA | 3-20 replicas, 60% CPU target + custom metrics |
| Images | GHCR, semantic version tag |
| Ingress | `api.randev.io` |
| SSL | Let's Encrypt production |
| PDB | minAvailable: 2 |

---

## Services

### Gateway Service (Port 8080)

The entry point for all API requests. Features:
- **Spring Cloud Gateway**: Route requests to backend services
- **Circuit Breakers**: Resilience4j with fallback handlers
- **Rate Limiting**: Per-client request throttling
- **CORS**: Configured for Flutter web apps
- **Authentication**: JWT validation via Keycloak
- **SSL/TLS**: Terminated at ingress

### Backend Services (Ports 8081-8087)

| Service | Port | Database | Description |
|---------|------|----------|-------------|
| Booking | 8081 | booking_db | Core booking engine, scheduling, availability |
| Business | 8082 | business_db | Business management, stores, staff, services |
| User | 8083 | user_db | Users, authentication, profiles, roles |
| Notification | 8084 | notification_db | Email, SMS, push notifications |
| AI Bot | 8085 | ai_bot_db | AI-powered booking assistant, NLP |
| Chat Connector | 8086 | chat_connector_db | WhatsApp, Telegram, Messenger integration |
| Analytics | 8087 | analytics_db | Reports, dashboards, KPIs |

Each service exposes:
- REST API on HTTP port
- gRPC for inter-service communication
- `/actuator/health` for health checks
- `/actuator/prometheus` for metrics
- `/actuator/info` for build info

---

## Database

### PostgreSQL

**Development**: Single PostgreSQL instance via Docker/K8s  
**Production**: Managed PostgreSQL (AWS RDS, GCP Cloud SQL)

| Database | Service | Default Port |
|----------|---------|-------------|
| gateway_db | Gateway service | 5432 |
| booking_db | Booking service | 5433 |
| business_db | Business service | 5434 |
| user_db | User service | 5435 |
| notification_db | Notification service | 5436 |
| ai_bot_db | AI Bot service | 5437 |
| chat_connector_db | Chat Connector service | 5438 |
| analytics_db | Analytics service | 5439 |

### Kafka

- **Broker**: `kafka:9092` (single broker for dev)
- **Topics**: Auto-created
- **Partitions**: 4 per topic
- **Replication**: 1 (dev) / 3 (production)

### Redis

- **Host**: `redis:6379`
- **Max Memory**: 256mb (dev)
- **Eviction**: `allkeys-lru`
- **Persistence**: AOF

---

## Monitoring

### Prometheus

- **URL**: http://localhost:9090
- **Scrape Targets**: All services via annotations
- **Retention**: 15 days (default)

### Grafana

- **URL**: http://localhost:3000
- **Default Login**: admin / admin
- **Dashboards**: Pre-configured for JVM, HTTP, K8s

### Health Check Endpoints

```bash
# Liveness probe (auto-restart if failing)
GET /actuator/health/liveness

# Readiness probe (remove from load balancer if failing)
GET /actuator/health/readiness

# Full health details
GET /actuator/health
```

### Key Metrics

| Metric | Description |
|--------|-------------|
| `http_server_requests_seconds` | HTTP request latency |
| `jvm_memory_used_bytes` | JVM memory usage |
| `system_cpu_usage` | CPU utilization |
| `resilience4j_circuitbreaker_state` | Circuit breaker state |
| `kafka_consumer_lag` | Kafka consumer lag |

---

## Security

### Container Security

- **Non-root user**: All containers run as UID 1000
- **Read-only root filesystem**: Writable only `/tmp`
- **Dropped capabilities**: All Linux capabilities dropped
- **No privilege escalation**: `allowPrivilegeEscalation: false`
- **Seccomp**: Runtime default profile
- **Resource limits**: Prevents DoS via resource exhaustion

### Network Security

- **mTLS**: Istio service mesh with mutual TLS
- **Network Policies**: Restrict inter-pod traffic
- **Ingress TLS**: HTTPS only with HSTS
- **Rate Limiting**: Per-IP and per-user request limits
- **CORS**: Whitelist-based origin validation

### Secret Management

Secrets are injected via Kubernetes Secrets:

```bash
# Create secrets manually (not recommended for production)
kubectl create secret generic booking-service-secrets \
  --from-literal=database-url=jdbc:postgresql://... \
  --from-literal=database-username=randev \
  --from-literal=database-password=<secure-password> \
  -n randev-production

# Or use external secret management
# - AWS Secrets Manager + External Secrets Operator
# - HashiCorp Vault
# - GCP Secret Manager
```

### Security Scanning

CI pipeline runs:
- **Trivy**: Container image and filesystem vulnerability scanning
- **TruffleHog**: Secret detection in code
- **Dependency Check**: Known vulnerability scanning for dependencies

---

## Troubleshooting

### Docker Compose Issues

```bash
# View all service status
docker compose ps

# View logs for specific service
docker compose logs -f booking-service

# Restart a service
docker compose restart booking-service

# Full reset (removes all data)
docker compose down -v
docker compose up -d
```

### Kubernetes Issues

```bash
# Check pod status
kubectl get pods -n randev-local
kubectl describe pod <pod-name> -n randev-local

# View logs
kubectl logs -f deployment/local-booking-service -n randev-local
kubectl logs -f deployment/local-booking-service -n randev-local --previous

# Exec into pod
kubectl exec -it deployment/local-booking-service -n randev-local -- /bin/sh

# Check events
kubectl get events -n randev-local --sort-by='.lastTimestamp'

# Resource usage
kubectl top pods -n randev-local
kubectl top nodes

# Port forward for local access
kubectl port-forward -n randev-local svc/local-gateway-service 8080:80
```

### Common Issues

| Issue | Cause | Solution |
|-------|-------|----------|
| `ImagePullBackOff` | Image not found | Check image name/tag; for local, build images first |
| `CrashLoopBackOff` | App crashing | Check logs: `kubectl logs` |
| `Pending` pods | No resources | Check node resources: `kubectl describe node` |
| Services can't connect | DNS issue | Check CoreDNS; verify service names |
| HPA not scaling | Missing metrics | Install metrics-server: `kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml` |

### Reset Everything

```bash
# Stop all services
docker compose down -v

# Remove local K8s namespace
kubectl delete namespace randev-local

# Re-deploy
./scripts/deploy.sh local
```

---

## CI/CD Integration

### GitHub Actions

| Workflow | Trigger | Purpose |
|----------|---------|---------|
| `ci.yml` | Push/PR | Build, test, scan |
| `cd.yml` | CI success | Deploy to staging/production |
| `pr-checklist.yml` | PR open/update | Quality gates |

### Pipeline Flow

```
Developer Push
    │
    ▼
CI Pipeline
├── Detect changed services
├── Build Java services (Gradle)
├── Test (Unit + Integration)
├── Build Flutter apps
├── Security scan (Trivy)
├── Architecture tests (ArchUnit)
└── K8s validation
    │
    ▼ (on main branch success)
CD Pipeline
├── Build Docker images
├── Push to GHCR
├── Deploy to Staging
├── E2E tests
└── Deploy to Production (manual approval)
```

---

## Maintenance

### Backup & Restore

```bash
# Backup PostgreSQL
docker compose exec postgres-gateway pg_dump -U randev gateway_db > backup.sql

# Restore PostgreSQL
docker compose exec -T postgres-gateway psql -U randev gateway_db < backup.sql
```

### Log Aggregation

Logs are structured JSON format. For centralized logging:
- **Development**: Docker logs
- **Staging**: Loki (Grafana) or CloudWatch
- **Production**: Loki + long-term S3 archival

### Certificate Rotation

```bash
# Check certificate expiry
kubectl get secret -n randev-production prod-randev-prod-tls -o jsonpath='{.data.tls\.crt}' | base64 -d | openssl x509 -noout -dates

# Force renewal
kubectl annotate ingress prod-gateway-service-ingress cert-manager.io/issue-ticket= -n randev-production
```

---

## Contributing

1. Make changes to base manifests or overlays
2. Validate with: `kustomize build .infrastructure/overlays/local | kubectl apply --dry-run=client -f -`
3. Test locally with `./scripts/deploy.sh local`
4. Submit PR with infrastructure changes

## References

- [Kustomize Documentation](https://kubectl.docs.kubernetes.io/references/kustomize/)
- [Spring Boot on Kubernetes](https://spring.io/projects/spring-boot)
- [Istio Service Mesh](https://istio.io/latest/docs/)
- [Keycloak Documentation](https://www.keycloak.org/documentation)
