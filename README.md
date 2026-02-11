# Middleware Service – E-commerce ↔ OMS Integration

## Overview

This project is a **Rails-based middleware service** that sits between an **E-commerce platform** and an **Order Management System (OMS)**.
Its primary responsibility is to **consume events**, **apply business logic**, **orchestrate integrations**, and **maintain eventual consistency** across systems using an **event-driven architecture**.

> **Note:** This repository is a **sanitized and partial code sample** extracted from a larger production application. Sensitive logic, credentials, and proprietary details have been intentionally omitted.

---

## High-Level Architecture

* **Event-driven integration** using RabbitMQ
* **Asynchronous processing** with Sidekiq
* **Webhook-based communication** from OMS
* **Rails Event Store** for decoupled domain events
* **External service integrations** (OMS APIs, SMS provider)
* **Resilient retry and notification mechanisms**

---

## Core Features

### 1. Order Creation Flow (E-commerce → OMS)

* The service **consumes RabbitMQ events** when an order is created on the E-commerce platform.
* Incoming payloads are **mapped and transformed** into OMS-compatible fields.
* Core business rules and value calculations are handled in:

  ```
  app/models/order.rb
  ```
* The mapped order is then **created in OMS via API integration**.

---

### 2. OMS Webhooks – Order & Fulfilment Updates

After order creation, OMS communicates state changes via webhooks:

* **Order state updates**
* **Fulfilment state updates**

Relevant controllers:

```
controllers/webhook/v1/orders_controller
controllers/webhook/v1/fulfilment_controller
```

**Processing approach:**

* Webhook requests are validated and acknowledged quickly.
* Heavy processing is **offloaded to background workers** to ensure reliability and performance.
* Downstream actions include:

  * Publishing update events to RabbitMQ
  * Syncing state back to the main system
  * Triggering notifications (email, etc.)

---

### 3. Event-Driven Architecture (Rails Event Store)

The application uses **Rails Event Store** to:

* Maintain **decoupled domain logic**
* Enable **event-based workflows**
* Support **transactional consistency**
* Improve extensibility for future features

This allows the system to scale without tightly coupling business logic across services.

---

### 4. OTP Delivery via SMS (OMS → User)

* OMS generates OTPs and sends them via webhook.
* The service receives the webhook and **offloads processing to Sidekiq**.
* SMS delivery is handled via **Vonage**, using the official **Vonage Ruby SDK**.
* OTP messages are sent asynchronously to end users.

---

### 5. SMS Failure Handling & Alerting

* A **retry mechanism** is implemented for failed SMS deliveries.
* If SMS delivery fails due to a valid provider-side reason:

  * Vonage sends a failure webhook
  * The service processes it via:

    ```
    controllers/webhook/v1/vonage_controller
    ```
* Alerts are sent to:

  * **Slack**
  * **Microsoft Teams**
* Messages are routed to specific channels for faster operational visibility.

---

## Background Processing

* **Sidekiq** is used for:

  * Webhook processing
  * External API calls
  * Message publishing
  * Notifications
* Ensures non-blocking request handling and system resilience.

---

## Testing & Code Quality

* Comprehensive test coverage across:

  * Controllers
  * Services
  * Models
  * External integrations (mocked)
* ~**80% test coverage**
* **Rubocop** enforced for consistent code style and best practices

---

## CI/CD

* GitHub Actions pipeline configured for:

  * Automated test execution
  * Linting and code quality checks
  * Deployment readiness validation

---

## What This Sample Demonstrates

* Real-world **integration-heavy system design**
* Event-driven architecture in Rails
* Background processing and reliability patterns
* Clean separation of concerns
* Production-grade error handling and observability
* Testability and maintainability

---

## Disclaimer

This repository represents a **subset of a larger production system**.
Some functionality has been simplified or removed to comply with confidentiality requirements while preserving architectural and engineering intent.

---
