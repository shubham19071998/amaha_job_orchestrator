# Amaha Job Orchestrator – System Design

## Overview

This system implements a distributed job orchestration layer built on top of Ruby on Rails, MySQL, Redis, and Sidekiq.

The goal is to move beyond simple background jobs and provide:

* Strict job lifecycle guarantees
* Distributed concurrency control
* Fair scheduling across clients
* Crash detection using heartbeats
* Reliable retries with exponential backoff
* Observability and health monitoring

The system separates orchestration and execution responsibilities to ensure scalability and resilience.

---

# Architecture Overview

The system consists of the following core components:

### 1. API Layer

Responsible for job submission.

Endpoint:
POST /jobs

Responsibilities:

* Validate request payload
* Persist job to database
* Trigger scheduling asynchronously

Jobs are stored with an initial state of `queued`.

---

### 2. Scheduler

The Scheduler is responsible for deciding **which job should run next**.

Responsibilities:

* Enforce client concurrency limits
* Apply priority-based scheduling
* Ensure fairness across clients
* Dispatch jobs to executor queues

Scheduler runs as a Sidekiq worker using the `scheduler` queue.

Key responsibilities include:

* Preventing more than N jobs per client from running simultaneously
* Selecting the next client fairly using round-robin scheduling
* Choosing the highest priority job for that client
* Dispatching the job to executor workers

This separation ensures that scheduling logic remains lightweight and deterministic.

---

### 3. Executor

Executors perform the actual job work.

Responsibilities:

* Start job heartbeat
* Execute the workload
* Update job state
* Trigger retry logic on failure

Executors run in separate Sidekiq queues:

* executor_high
* executor_medium
* executor_low

This allows prioritization of high priority jobs while ensuring lower priority jobs still receive execution time.

---

# Job Lifecycle

Jobs follow a strict state machine:

queued → running → completed
queued → running → failed
queued → running → stalled

State transitions are implemented using the AASM state machine library.

Database-level row locks (`with_lock`) ensure that transitions are atomic and prevent race conditions across distributed workers.

---

# Concurrency Control

Each client has a `concurrency_limit` stored in the database.

The scheduler enforces this limit by checking the number of currently running jobs for that client before starting a new one.

To avoid race conditions across workers:

* Client rows are locked using `client.with_lock`
* Job rows are locked before state transitions

This ensures that the concurrency limit is respected even when multiple schedulers operate simultaneously.

---

# Priority Scheduling

Jobs support three priority levels:

* high
* medium
* low

Executors are mapped to priority queues:

high → executor_high
medium → executor_medium
low → executor_low

Sidekiq queue weights can be configured to ensure higher priority jobs receive more CPU time.

Example:

executor_high weight = 5
executor_medium weight = 3
executor_low weight = 1

---

# Fair Scheduling

To prevent a single client from monopolizing system resources, a fair scheduling strategy is used.

The scheduler selects the next client using a **round-robin approach**.

Process:

1. Select the client with queued jobs that has not been scheduled recently
2. Pick the highest priority job for that client
3. Dispatch the job to the executor queue
4. Update the client timestamp

This ensures that clients submitting large numbers of jobs cannot starve other clients.

---

# Heartbeat and Dead Man's Switch

Running jobs emit a heartbeat to Redis every 20 seconds.

Key format:

```
job_heartbeat:<job_id>
```

Heartbeat TTL is set to 60 seconds.

A periodic worker (`StallDetectorJob`) scans running jobs and marks jobs as `stalled` if their heartbeat disappears.

This protects the system from worker crashes, process kills, or infrastructure failures.

---

# Retry Strategy

Retries use exponential backoff:

delay = 2^retry_count seconds

Retry flow:

1. Job fails
2. Retry counter increments
3. Job state reset to `queued`
4. Scheduler re-evaluates job eligibility

Retries go through the scheduler rather than directly executing to ensure concurrency limits remain enforced.

Maximum retries: 5.

---

# Observability

The system exposes a health endpoint:

GET /health/detailed

The endpoint verifies:

* Database connectivity
* Redis connectivity
* Sidekiq queue latency

The system returns HTTP 503 if:

* Redis connection fails
* Database connection fails
* Sidekiq queue latency exceeds 15 seconds

Example response:

{
"database": true,
"redis": true,
"sidekiq_latency": 3.2
}

---

# Scaling to 100k Jobs per Hour

To scale the system efficiently:

### 1. Scheduler / Executor Separation

Schedulers perform lightweight orchestration logic while executors perform heavy work.

This prevents scheduler starvation under high load.

### 2. Queue Sharding

Jobs can be sharded by `client_id` to reduce Redis contention.

Example:

executor_high_1
executor_high_2
executor_high_3

Clients can be mapped to shards via consistent hashing.

### 3. Batch Scheduling

Schedulers can fetch multiple queued jobs in batches to reduce database round trips.

---

# Failure Mode Analysis

### Redis Flush (FLUSHALL)

If Redis loses heartbeat keys:

* Running jobs will miss heartbeats
* Stall detector will transition jobs to `stalled`

Operators can choose to retry stalled jobs manually or automatically.

---

### Split Brain (Multiple Workers Stalling Same Job)

Row-level database locks ensure only one worker can transition a job to the `stalled` state.

If two workers detect missing heartbeat simultaneously:

* One worker acquires the lock
* The second worker skips due to state change

---

### Frozen Worker (Long GC Pause)

If a worker pauses for more than 60 seconds:

* Heartbeat expires
* Job becomes `stalled`

This protects against cases where a process becomes unresponsive.

---

# Abuse Protection

If a client submits a massive number of jobs (e.g., 1 million jobs):

Several safeguards protect the system:

1. Client concurrency limits restrict simultaneous execution.
2. Fair scheduling prevents monopolization.
3. API rate limiting can be applied using Rack middleware.
4. Job submission can be throttled per client.

These mechanisms ensure system responsiveness even under abusive workloads.

---

# Conclusion

This architecture separates scheduling and execution concerns while enforcing strict state guarantees and fairness.

Key properties of the system include:

* Strict lifecycle enforcement
* Fair multi-tenant scheduling
* Resilience to worker crashes
* Horizontal scalability
* Observability and health monitoring

The design ensures that critical background workflows remain reliable even under high load and infrastructure failures.
