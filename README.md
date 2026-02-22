# Nemile — High-Performance Social Communication Platform

Nemile is a sophisticated, scalable communication application featuring real-time audio/video calling, secure chat, and a server-authoritative billing engine. This repository represents Phase 1 of the product development, focusing on the core communication and revenue infrastructure.

## 🏗 High-Level Architecture

The system follows **Clean Architecture** principles to ensure high testability, scalability, and maintainability.

```ascii
+-------------------------------------------------------------+
|                     PRESENTATION LAYER                      |
| (UI Widgets, BLoC State Management, Media Rendering (Agora))|
+--------------------------+----------------------------------+
                           |
+--------------------------v----------------------------------+
|                        DOMAIN LAYER                         |
|    (Entities, Use Cases, Repository Contracts, Business Logic)|
+--------------------------+----------------------------------+
                           |
+--------------------------v----------------------------------+
|                         DATA LAYER                          |
| (Repository Impl, Data Sources (REST/Socket), Local Storage)|
+--------------------------+----------------------------------+
                           |
+--------------------------v----------------------------------+
|                      BACKEND INFRASTRUCTURE                 |
|   (Auth, Node.js API, Socket.IO, Redis, PostgreSQL, Agora)  |
+-------------------------------------------------------------+
```

## 🚀 Backend Microservices Architecture (Phase 2 Design)

To support 50,000+ concurrent sessions, the backend is designed using a distributed microservices approach:

```ascii
                                +-------------------+
                                |   API Gateway     |
                                |    (Nginx/HPA)    |
                                +---------+---------+
                                          |
                +-------------------------+-------------------------+
                |                         |                         |
        +-------v-------+         +-------v-------+         +-------v-------+
        |  Auth Service |         | User Service  |         | Discovery Svc |
        |  (PostgreSQL) |         | (PostgreSQL)  |         |   (Redis)     |
        +---------------+         +---------------+         +---------------+
                |                         |                         |
        +-------v-------+         +-------v-------+         +-------v-------+
        |  Chat Service |         |  Call Service |         |  Billing Svc  |
        |   (MongoDB)   |         | (Socket/Redis)|         |  (Ledger DB)  |
        +---------------+         +-------+-------+         +---------------+
                                          |
                                +---------v---------+         +-------------+
                                |   Agora Media     | <-----> | Kafka Topic |
                                |   Infrastructure  |         | (Events)    |
                                +-------------------+         +-------------+
```

## 💳 Billing Engine & Revenue Integrity

Nemile implements a **Server-Authoritative Billing Model**. No mathematical operations involving currency or duration are performed on the client.

### 1. Pre-Authorization & Credit Lock
- **Initiation**: When a Caller requests a call, the `Call Service` checks the `Billing Service`.
- **Pre-Auth**: A 1-minute credit lock is applied to the Caller's wallet. If the lock fails (Insufficient Balance), the signaling server returns a `402 Payment Required` equivalent error.
- **Release**: If the call is cancelled, declined, or times out before media connection, the lock is released atomically.

### 2. Live Atomic Billing (The "Ticker" Pattern)
- **Master Timer**: The source of truth for duration lives in the Backend `Session Manager`.
- **Billing Ticks**: Every second, the server emits a `billing_update` event via Socket.IO containing `{ currentDuration, runningCost, hostEarnings, billingEventId }`.
- **Ledger Entries**: Every 60 seconds (or upon call termination), the `Billing Service` commits a transaction to the PostgreSQL Ledger.
- **Idempotency**: Every `billingEventId` is stored in Redis for the session lifetime. The database uses a strictly unique constraint on `(session_id, sequence_id)` to ensure no duration is ever billed twice.

### 3. Auto-End Guarantee
- When the balance reaches zero, the `Billing Service` triggers a `FORCED_CLOSE` event.
- The `Call Service` terminates the Socket.IO session and invalidates the Agora RTC token.
- Both clients transition to the `CallSummaryScreen` to prevent "Ghost Calls".

## 📡 Reconnection & State Recovery

- **Session Resume**: Upon socket reconnection, the client emits `call:resume`. The server restores the active state from Redis, including the last billing tick.
- **Single active call per user**: Enforced via Redis-based session locks. Attempting to start a call on a second device while one is active will trigger a `409 Conflict`.

## 🛠 Scalability Plan

1. **Stateless Signaling**: Socket.IO nodes are scaled horizontally using the Redis adapter.
2. **Database Sharding**: Wallet transactions are sharded by `user_id`.
3. **Async Reconciliation**: Post-call data (usage logs, analytics) is processed asynchronously via **Kafka** to minimize request latency.

## 🔒 Security & Privacy
- **Agora Token Guard**: RTC tokens are short-lived and tied to specific `channelName` and `uid`.
- **Secure Storage**: JWTs and sensitive keys are stored using `flutter_secure_storage`.
- **Screenshot Protection**: Crucial screens utilize platform-level flags to prevent unauthorized capture.

## 📊 Evaluation & Trade-offs
- **Current Limitation**: Real-time billing ticks are frequent (~1/sec); in a high-density production environment, this would be buffered on the server and flushed every 15-30 seconds to reduce DB load.
- **Simplification**: Discovery logic uses a mock provider for Phase 1. Real implementation would use ElasticSearch for proximity-based host discovery.

---
**Phase 1 Completion Status: DONE**
"Video done — ready for billing finalization + README"
