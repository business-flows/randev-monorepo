# Randev - Smart Booking Platform

> The intelligent appointment scheduling platform for service businesses.
> Bookings powered by AI. Multi-channel. Multi-store. B2B2C.

## Overview

Randev is a production-grade, multi-tenant booking platform that connects service businesses (salons, barbers, mechanics, coaches, instructors) with their clients through an intelligent scheduling engine.

### B2B2C Model
- **Businesses** manage multiple stores, staff, services, and schedules
- **Staff** handle bookings, set availability, and view analytics
- **Clients** discover stores, book appointments, and manage their schedule
- **AI Bot** enables natural language booking via chat or voice
- **Super Admins** moderate the platform and manage all businesses

## Architecture

```
                    +------------------------------------+
                    |         API Gateway (8080)         |
                    +-----------------+------------------+
                                      |
        +-----------------------------+-----------------------------+
        |                             |                             |
  +-----v------+  +------v------+  +--v----------+  +-----v------+
  |  Booking   |  |  Business   |  |    User     |  |Notification|
  |  Service   |  |  Service    |  |  Service    |  |  Service   |
  |  (8081)    |  |   (8082)    |  |   (8083)    |  |   (8084)   |
  +------------+  +-------------+  +-------------+  +------------+
  | Slots      |  | Businesses  |  | Auth        |  | SMS        |
  | Calendar   |  | Stores      |  | Profiles    |  | Email      |
  | Walk-in    |  | Staff       |  | Roles       |  | Push       |
  | Bookings   |  | Services    |  | Clients     |  | Reminders  |
  +------+-----+  +------+------+  +------+------+  +------+-----+
         |               |               |               |
         +---------------+---------------+---------------+
                         |
                  +------v------+  +------v------+  +------v------+
                  |   AI Bot    |  |   Chat      |  |  Analytics  |
                  |   Service   |  | Connector   |  |   Service   |
                  |   (8085)    |  |  Service    |  |   (8087)    |
                  +-------------+  |   (8086)    |  +-------------+
                                   +-------------+
                                   | WhatsApp    |
                                   | Messenger   |
                                   | Telegram    |
                                   +-------------+
```

## Tech Stack

| Layer | Technology |
|-------|------------|
| **Backend** | Java 21, Spring Boot 4, Spring GraphQL, Clean Architecture |
| **Mobile** | Flutter, GetX, Clean Architecture, Freezed |
| **Web** | Alpine.js, HTMX, Tailwind CSS |
| **Database** | PostgreSQL (per service) |
| **Messaging** | Kafka (event-driven) |
| **Cache** | Redis |
| **AI Bot** | Intent recognition + entity extraction (LLM-ready) |
| **Auth** | JWT, Keycloak |
| **Infra** | Kubernetes, Kustomize, Istio |
| **CI/CD** | GitHub Actions |

## Project Structure

```
randev-monorepo/
├── backend/                          # Microservices (Java/Spring)
│   ├── booking-service/              # Core booking engine
│   ├── business-service/             # Business & store management
│   ├── user-service/                 # Users & authentication
│   ├── notification-service/         # SMS, email, push
│   ├── ai-bot-service/               # AI conversation engine
│   ├── chat-connector-service/       # WhatsApp, Messenger, Telegram
│   ├── analytics-service/            # Stats & reports
│   └── gateway-service/              # API Gateway
├── mobile/                           # Flutter apps
│   ├── packages/
│   │   ├── randev_core/              # Shared infrastructure
│   │   ├── randev_models/            # Shared data models
│   │   └── randev_ui/                # Shared UI components
│   └── apps/
│       ├── store_app/                # Staff & manager app
│       ├── marketplace_app/          # Client booking app
│       └── admin_app/                # Super admin app
├── web/                              # Web interfaces
│   ├── admin-dashboard/              # Admin panel (Alpine.js)
│   ├── business-website/             # One-page business site
│   └── booking-widget/               # Embeddable booking widget
├── .infrastructure/                  # Kubernetes manifests
│   ├── base/                         # Base Kustomize layer
│   └── overlays/                     # Local / Staging / Production
├── .github/workflows/                # CI/CD pipelines
└── scripts/                          # Setup & utility scripts
```

## Quick Start

### Prerequisites
- Docker & Docker Compose
- Java 21+
- Flutter 3.24+
- kubectl (for Kubernetes deployment)

### Local Development

```bash
# Clone and setup
git clone https://github.com/yregaieg/randev-monorepo.git
cd randev-monorepo

# Run setup script (starts all infrastructure + builds)
chmod +x scripts/setup.sh
./scripts/setup.sh

# Or manually with Docker Compose
docker-compose up -d

# Backend services will be available at:
# Gateway:    http://localhost:8080
# Booking:    http://localhost:8081/graphiql
# Business:   http://localhost:8082/graphiql
# User:       http://localhost:8083/graphiql
# AI Bot:     http://localhost:8085/graphiql

# Admin Dashboard: http://localhost:3000 (served via nginx)

# Seed sample data
./scripts/seed-data.sh
```

### Mobile Apps

```bash
cd mobile

# Get dependencies for all packages
flutter pub get -C packages/randev_core
flutter pub get -C packages/randev_models
flutter pub get -C packages/randev_ui

# Run Store App
flutter run -C apps/store_app

# Run Marketplace App
flutter run -C apps/marketplace_app

# Run Admin App
flutter run -C apps/admin_app
```

## Key Features

### Booking Engine
- Real-time availability calculation
- Multi-step booking flow (service -> staff -> date -> time)
- Walk-in instant booking with client autocomplete
- Booking sources: App, Web, Walk-in, WhatsApp, Messenger, Telegram, AI Bot
- Status lifecycle: Pending -> Confirmed -> Completed/Cancelled/No-show
- Automated reminders (24h before, 1h before)

### AI Bot
- Natural language understanding
- Intent recognition: BOOK, CANCEL, RESCHEDULE, CHECK_AVAILABILITY
- Entity extraction: services, dates, times, staff names
- Conversation management with context
- Multi-channel: chat and voice ready

### Multi-Store Management
- One business, multiple locations
- Per-store staff, services, and schedules
- Cross-store analytics for business managers
- Per-store analytics for store managers
- Staff performance tracking

### Role-Based Access
| Role | Permissions |
|------|-------------|
| SUPER_ADMIN | Full platform access |
| BUSINESS_MANAGER | All stores, cross-store analytics |
| STORE_MANAGER | One store, staff management, store analytics |
| STAFF | Own calendar, bookings, holiday requests |
| CLIENT | Book, manage own appointments |

## AI Orchestration

The `.agents/` directory contains vendor-neutral AI workflow definitions:
- `feature-delivery` workflow for AI-assisted development
- `context/` hierarchy for project knowledge
- `adapters/` for multiple AI agents (Claude Code, Junie, etc.)

## Deployment

### Local (Docker Compose)
```bash
docker-compose up -d
```

### Staging (Kubernetes)
```bash
./scripts/deploy.sh staging
```

### Production (Kubernetes)
```bash
./scripts/deploy.sh production
```

## Clean Architecture

Every backend service follows Clean Architecture:

```
domain/          <- No framework dependencies
  model/         <- Entities, Value Objects
  repository/    <- Repository interfaces
  event/         <- Domain events
  exception/     <- Domain exceptions

application/     <- Depends only on domain
  port/in/       <- Use case interfaces
  port/out/      <- Output port interfaces
  service/       <- Use case implementations

infrastructure/  <- Framework code
  config/        <- Spring configuration
  persistence/   <- JPA entities, mappers
  messaging/     <- Kafka producers/consumers
  graphql/       <- GraphQL controllers

api/             <- Public API
  graphql/       <- Schema definitions
```

## Quality Gates

- **ArchUnit** — Architecture compliance tests
- **Unit Tests** — Domain + application layer
- **Integration Tests** — Testcontainers + PostgreSQL
- **Security Scans** — Trivy container scanning
- **Format Checks** — Spotless code formatting

## License

Apache License 2.0

## Powered By

Built with Clean Architecture principles (Uncle Bob), vendor-neutral AI orchestration, and a commitment to long-term maintainability.
