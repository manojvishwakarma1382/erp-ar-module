Markdown
# Enterprise Accounts Receivable (AR) Module

This module handles multi-tenant invoicing, payments, and automated General Ledger (GL) posting using a strict Hexagonal (Ports & Adapters) Architecture.

## Architecture
- **Domain Core:** Pure Java. Contains financial rules, state transitions, and `Money` value objects.
- **Ports:** Interfaces defining system boundaries (`UseCase` for inbound, `Port` for outbound).
- **Adapters:** Infrastructure implementations (Spring Web, Data JPA, Kafka).

## Requirements
- Java 17+
- Maven 3.8+
- Docker & Docker Compose

## Quick Start
1. Start the infrastructure (PostgreSQL & Kafka):
   ```bash
   cd docker
   docker-compose up -d
