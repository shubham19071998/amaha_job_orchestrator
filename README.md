# Amaha Job Orchestrator

## Overview

This project implements a distributed **Job Orchestration System** built with **Ruby on Rails, MySQL, Redis, and Sidekiq**.

The system accepts job submissions from multiple clients and ensures that jobs are executed according to:

* **Strict state transitions**
* **Client-specific concurrency limits**
* **Priority-based scheduling**
* **Fault tolerance through heartbeats and stall detection**
* **Retry semantics with exponential backoff**

The goal of the orchestrator is to reliably execute jobs in a distributed environment while ensuring fairness and system resilience.

---

# Architecture

The system follows a **Scheduler–Executor architecture**.

### Components

**API Layer**

* Accepts job submissions
* Persists jobs in the database

**Scheduler**

* Responsible for selecting jobs eligible for execution
* Enforces client concurrency limits
* Applies priority ordering

**Executor Workers**

* Run job workloads asynchronously
* Emit heartbeats to Redis
* Update job status after completion

**Stall Detector**

* Detects crashed or frozen workers
* Moves jobs to `stalled` state if heartbeat is missing

---

# Job Lifecycle

Jobs follow a strict state machine:

```
queued → running → completed
                  → failed
                  → stalled
```

Transitions are enforced using a **state machine (AASM)** with database-level locking to prevent invalid transitions.

---

# Features

## Job Submission API

Endpoint

```
POST /jobs
```

Payload

```json
{
  "client_id": "1",
  "priority": "high",
  "workload": "scrape_task"
}
```

Response

```json
{
  "job_id": 1,
  "status": "queued"
}
```

The API persists the job in the database and schedules it for asynchronous execution.

---

## Distributed Concurrency Guard

Each client has a configurable concurrency limit stored in the database.

Example:

```
Client: nike
Concurrency Limit: 2
```

The scheduler ensures that **no more than N jobs for a client run simultaneously across all workers**.

---

## Priority Scheduling

Jobs are scheduled according to priority:

```
high > medium > low
```

Within the same priority level, jobs are executed in FIFO order.

---

## Dead Man's Switch (Heartbeat)

Running jobs emit heartbeats to Redis every **20 seconds**.

If no heartbeat is detected for **60 seconds**, the job is considered stalled and transitions to the `stalled` state.

This mechanism ensures recovery from worker crashes.

---

## Retry Semantics

Failed jobs are retried using **exponential backoff**.

Example retry delays:

```
Retry 1 → 2 seconds
Retry 2 → 4 seconds
Retry 3 → 8 seconds
Retry 4 → 16 seconds
```

Retries pass through the scheduler to ensure **concurrency limits are respected**.

---

# Observability

## Detailed Health Endpoint

Endpoint

```
GET /health/detailed
```

The endpoint returns system health status for:

* Database connectivity
* Redis connectivity
* Sidekiq queue latency

Example response:

```json
{
  "database": "ok",
  "redis": "ok",
  "sidekiq_latency": 1.2
}
```

Failure conditions (HTTP 503):

* Redis unavailable
* Database connection failure
* Sidekiq latency > 15 seconds

---

# Setup Instructions

## Prerequisites

* Ruby 3.x
* Rails 7
* MySQL
* Redis
* Sidekiq

---

## Installation

Clone the repository

```
git clone <repo_url>
cd amaha_job_orchestrator
```

Install dependencies

```
bundle install
```

Setup database

```
rails db:create
rails db:migrate
rails db:seed
```

Start Redis

```
redis-server
```

Start Sidekiq

```
bundle exec sidekiq
```

Start Rails server

```
rails server
```

---

# Running Tests

RSpec is used for testing.

Run the test suite:

```
bundle exec rspec
```

The test suite covers:

* Model state transitions
* Scheduler logic
* Job execution
* Retry semantics
* Heartbeat handling
* Stall detection
* API endpoints

---


## API Usage Examples

The following examples demonstrate how to interact with the Job Orchestrator API using `curl`.

Base URL:

```
http://localhost:3000
```

---

## 1. Create a Low Priority Job

```bash
curl -X POST http://localhost:3000/jobs \
-H "Content-Type: application/json" \
-d '{
  "client_id": 1,
  "priority": "low",
  "workload": "scrape_products"
}'
```

Example Response

```json
{
  "job_id": 1,
  "status": "queued"
}
```

---

## 2. Create a Medium Priority Job

```bash
curl -X POST http://localhost:3000/jobs \
-H "Content-Type: application/json" \
-d '{
  "client_id": 1,
  "priority": "medium",
  "workload": "sync_inventory"
}'
```

Example Response

```json
{
  "job_id": 2,
  "status": "queued"
}
```

---

## 3. Create a High Priority Job

```bash
curl -X POST http://localhost:3000/jobs \
-H "Content-Type: application/json" \
-d '{
  "client_id": 1,
  "priority": "high",
  "workload": "critical_scrape"
}'
```

Example Response

```json
{
  "job_id": 3,
  "status": "queued"
}
```

---

## 4. Invalid Priority Example

If an unsupported priority is provided, the API returns an error.

```bash
curl -X POST http://localhost:3000/jobs \
-H "Content-Type: application/json" \
-d '{
  "client_id": 1,
  "priority": "urgent",
  "workload": "test_job"
}'
```

Example Response

```json
{
  "error": "'urgent' is not a valid priority",
  "valid_priorities": ["low","medium","high"]
}
```

---

## 5. Invalid Client Example

If the client does not exist, the API returns a `404 Not Found`.

```bash
curl -X POST http://localhost:3000/jobs \
-H "Content-Type: application/json" \
-d '{
  "client_id": 999,
  "priority": "high",
  "workload": "scrape_products"
}'
```

Expected Response

```json
{
  "error": "Client not found",
  "message": "The provided client_id does not exist"
}
```

---

## 6. Health Check Endpoint

The health endpoint provides the current status of core system components including the database, Redis, and Sidekiq queue latency.

```bash
curl http://localhost:3000/health/detailed
```

Example Response

```json
{
  "database": "ok",
  "redis": "ok",
  "sidekiq_latency": 0
}
```

# Project Structure

```
app/
  controllers/
  models/
  services/
  jobs/

spec/
  models/
  services/
  sidekiq/
  requests/
```

---

# Design Considerations

This project focuses on:

* Distributed job scheduling
* Fault tolerance
* Concurrency control
* Observability

Further architectural discussions are documented in **DESIGN.md**.

---

# Technologies Used

* Ruby on Rails
* MySQL
* Redis
* Sidekiq
* RSpec
* AASM (state machine)

---

# Author

Shubham Tiwari
Senior Software Engineer (Ruby on Rails)
