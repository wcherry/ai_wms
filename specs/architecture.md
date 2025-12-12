# AI WMS — C4 Architecture Diagrams

> **Note:** These diagrams use Mermaid syntax for rendering. They can be viewed in GitHub, VS Code with Mermaid extension, or converted to visual formats using Mermaid CLI or online tools.

---

## Overview

The C4 Model uses four levels of abstraction to describe software architecture:
1. **C1 — Context:** System and external dependencies
2. **C2 — Container:** Major components/services
3. **C3 — Component:** Internal structure of containers
4. **C4 — Code:** Classes, methods, and detailed implementation

---

## C1: System Context Diagram

```mermaid
graph TB
    Customer["👤 Warehouse Customer<br/>(End User)"]
    Manager["👤 Warehouse Manager<br/>(Admin)"]
    Integrator["👤 Systems Integrator<br/>(API)"]
    
    WMS["<b>AI WMS Platform</b><br/>[SaaS Application]<br/>- Inventory Management<br/>- Order Fulfillment<br/>- Task Management<br/>- Real-time Visibility"]
    
    Shopify["🛍️ Shopify<br/>[E-Commerce Platform]"]
    WooCommerce["🛍️ WooCommerce<br/>[E-Commerce Platform]"]
    ERP["💼 ERP System<br/>(NetSuite, Odoo, SAP)<br/>[External System]"]
    
    Mobile["📱 Mobile Scanning App<br/>[iOS/Android Native App]<br/>- Picking<br/>- Putaway<br/>- Counting"]
    
    Dashboard["🖥️ Web Dashboard<br/>[React Web App]<br/>- Real-time KPIs<br/>- Reporting<br/>- Configuration"]
    
    Email["📧 Email Service<br/>[SendGrid/Mailgun]"]
    Slack["💬 Slack/Teams<br/>[Notification Hub]"]
    S3["💾 Cloud Storage<br/>[AWS S3 Photos]"]
    
    Customer -->|Uses| Mobile
    Manager -->|Uses| Dashboard
    Integrator -->|Calls API| WMS
    
    Mobile -->|Syncs Data| WMS
    Dashboard -->|Queries Data| WMS
    
    WMS -->|REST API| Shopify
    WMS -->|REST API| WooCommerce
    WMS -->|REST API| ERP
    
    WMS -->|Sends Notifications| Email
    WMS -->|Sends Alerts| Slack
    WMS -->|Stores Photos| S3
    
    style WMS fill:#0066CC,stroke:#004499,color:#fff
    style Customer fill:#99ccff,stroke:#0066CC
    style Manager fill:#99ccff,stroke:#0066CC
    style Integrator fill:#99ccff,stroke:#0066CC
    style Mobile fill:#ccffcc,stroke:#00AA00
    style Dashboard fill:#ccffcc,stroke:#00AA00
    style Shopify fill:#ffcccc,stroke:#AA0000
    style WooCommerce fill:#ffcccc,stroke:#AA0000
    style ERP fill:#ffcccc,stroke:#AA0000
    style Email fill:#ffcccc,stroke:#AA0000
    style Slack fill:#ffcccc,stroke:#AA0000
    style S3 fill:#ffcccc,stroke:#AA0000
```

### Context Diagram Description

| Element | Description |
|---------|-------------|
| **AI WMS Platform** | Core SaaS application managing inventory, orders, and warehouse operations |
| **Warehouse Customer** | Pickers/packers using mobile app for scanning and task execution |
| **Warehouse Manager** | Admin user accessing dashboard for visibility and configuration |
| **Systems Integrator** | External system consuming REST/GraphQL APIs |
| **E-Commerce Platforms** | Shopify, WooCommerce; source of orders via webhooks/APIs |
| **ERP System** | Optional integration with NetSuite, Odoo, SAP for order management |
| **Mobile App** | Native iOS/Android for offline picking, putaway, counting |
| **Web Dashboard** | React web app for real-time KPIs, reporting, configuration |
| **Notifications** | Email, Slack, Teams for alerts and exceptions |
| **Cloud Storage** | AWS S3 for photos, documents, audit logs |

---

## C2: Container Diagram

```mermaid
graph TB
    subgraph "Client Layer"
        Mobile["📱 Mobile App<br/>(React Native/Flutter)<br/>- Offline Storage (SQLite)<br/>- Camera Integration<br/>- Background Sync"]
        Dashboard["🖥️ Dashboard<br/>(React 18)<br/>- Real-time Charts<br/>- WebSocket Listener<br/>- Redux State"]
    end
    
    subgraph "API Gateway & Load Balancing"
        LB["⚖️ Load Balancer<br/>(AWS ALB)<br/>- TLS Termination<br/>- Rate Limiting"]
        Gateway["🔌 API Gateway<br/>(Kong/AWS API GW)<br/>- Authentication<br/>- Request Routing<br/>- Logging"]
    end
    
    subgraph "Microservices (Containerized)"
        Inventory["📦 Inventory Service<br/>(Node.js/Python)<br/>- SKU Management<br/>- Location Management<br/>- Real-time Inventory<br/>- Audit Trails"]
        
        Order["📋 Order Service<br/>(Node.js/Python)<br/>- Order Management<br/>- OrderLine Tracking<br/>- Status Updates"]
        
        Task["✓ Task Service<br/>(Node.js/Python)<br/>- Task Creation<br/>- Task Assignment<br/>- Pick/Putaway/Count Logic"]
        
        Receiving["📥 Receiving Service<br/>(Node.js/Python)<br/>- PO Management<br/>- GRN Creation<br/>- Putaway Optimization"]
        
        Notification["🔔 Notification Service<br/>(Node.js)<br/>- Email (SendGrid)<br/>- Slack/Teams Webhooks<br/>- Push Notifications"]
        
        Integration["🔗 Integration Service<br/>(Node.js)<br/>- Shopify Sync<br/>- WooCommerce Sync<br/>- ERP Connectors<br/>- Webhook Management"]
        
        Reporting["📊 Reporting Service<br/>(Python/Node.js)<br/>- Report Generation<br/>- Data Aggregation<br/>- PDF Export"]
        
        Config["⚙️ Config Service<br/>(Node.js)<br/>- Workflow Builder<br/>- Business Rules<br/>- Rule Evaluation"]
    end
    
    subgraph "Data Layer"
        PrimaryDB["🗄️ PostgreSQL Primary<br/>- Transactional Data<br/>- Real-time Queries<br/>- Multi-tenancy (Schema)"]
        
        ReplicaDB["🗄️ PostgreSQL Replica<br/>- Read-only<br/>- Reporting Queries<br/>- Analytics"]
        
        Cache["⚡ Redis Cache<br/>- Session Store<br/>- Real-time Metrics<br/>- Task Queue"]
        
        Queue["📤 Message Queue<br/>(RabbitMQ/Kafka)<br/>- Async Events<br/>- Service Communication"]
    end
    
    subgraph "Monitoring & Observability"
        Logs["📝 Log Aggregation<br/>(ELK/Loki)<br/>- Application Logs<br/>- Access Logs"]
        
        Metrics["📈 Metrics<br/>(Prometheus)<br/>- Service Health<br/>- Performance"]
        
        Trace["🔍 Distributed Tracing<br/>(Jaeger)<br/>- Request Flow<br/>- Latency Analysis"]
    end
    
    subgraph "External Systems"
        S3["☁️ AWS S3<br/>- Photos<br/>- Documents<br/>- Backups"]
        
        Email["📧 SendGrid<br/>- Transactional Email"]
        
        Slack["💬 Slack API<br/>- Alerts<br/>- Notifications"]
    end
    
    Mobile -->|HTTPS| Gateway
    Dashboard -->|HTTPS + WS| Gateway
    
    Gateway -->|Routes| Inventory
    Gateway -->|Routes| Order
    Gateway -->|Routes| Task
    Gateway -->|Routes| Receiving
    Gateway -->|Routes| Config
    Gateway -->|Routes| Reporting
    
    Inventory -->|Read/Write| PrimaryDB
    Order -->|Read/Write| PrimaryDB
    Task -->|Read/Write| PrimaryDB
    Receiving -->|Read/Write| PrimaryDB
    Config -->|Read/Write| PrimaryDB
    
    Inventory -->|Publish Events| Queue
    Order -->|Publish Events| Queue
    Task -->|Publish Events| Queue
    Receiving -->|Publish Events| Queue
    
    Queue -->|Subscribe| Notification
    Queue -->|Subscribe| Integration
    Queue -->|Subscribe| Reporting
    
    Inventory -->|Cache| Cache
    Task -->|Cache| Cache
    
    Reporting -->|Read| ReplicaDB
    
    Notification -->|Send| Email
    Notification -->|Send| Slack
    
    Integration -->|API Call| S3
    Reporting -->|Store| S3
    
    Inventory -->|Logs| Logs
    Order -->|Logs| Logs
    Task -->|Logs| Logs
    
    Metrics -->|Scrape| Inventory
    Metrics -->|Scrape| Order
    Metrics -->|Scrape| Task
    
    style Mobile fill:#ccffcc,stroke:#00AA00,stroke-width:2px
    style Dashboard fill:#ccffcc,stroke:#00AA00,stroke-width:2px
    style LB fill:#fff0cc,stroke:#CC8800,stroke-width:2px
    style Gateway fill:#fff0cc,stroke:#CC8800,stroke-width:2px
    style Inventory fill:#99ccff,stroke:#0066CC,stroke-width:2px
    style Order fill:#99ccff,stroke:#0066CC,stroke-width:2px
    style Task fill:#99ccff,stroke:#0066CC,stroke-width:2px
    style Receiving fill:#99ccff,stroke:#0066CC,stroke-width:2px
    style Notification fill:#99ccff,stroke:#0066CC,stroke-width:2px
    style Integration fill:#99ccff,stroke:#0066CC,stroke-width:2px
    style Reporting fill:#99ccff,stroke:#0066CC,stroke-width:2px
    style Config fill:#99ccff,stroke:#0066CC,stroke-width:2px
    style PrimaryDB fill:#ff99cc,stroke:#AA0055,stroke-width:2px
    style ReplicaDB fill:#ff99cc,stroke:#AA0055,stroke-width:2px
    style Cache fill:#ff99cc,stroke:#AA0055,stroke-width:2px
    style Queue fill:#ff99cc,stroke:#AA0055,stroke-width:2px
    style Logs fill:#ffcccc,stroke:#AA0000
    style Metrics fill:#ffcccc,stroke:#AA0000
    style Trace fill:#ffcccc,stroke:#AA0000
    style S3 fill:#ffdddd,stroke:#660000
    style Email fill:#ffdddd,stroke:#660000
    style Slack fill:#ffdddd,stroke:#660000
```

### Container Diagram Description

#### Client Layer
| Container | Technology | Responsibilities |
|-----------|-----------|-----------------|
| **Mobile App** | React Native / Flutter | Offline picking/putaway/counting, camera scanning, background sync |
| **Dashboard** | React 18 + Redux | Real-time KPIs, configuration, reporting, WebSocket listener |

#### API & Gateway Layer
| Container | Technology | Responsibilities |
|-----------|-----------|-----------------|
| **Load Balancer** | AWS ALB | TLS termination, traffic distribution, DDoS protection |
| **API Gateway** | Kong / AWS API Gateway | Authentication, request routing, rate limiting, logging |

#### Microservices Layer
| Service | Language | Responsibilities |
|---------|----------|-----------------|
| **Inventory Service** | Node.js/Python | SKU management, location management, real-time inventory, audit trails |
| **Order Service** | Node.js/Python | Order creation/updates, order line tracking, status management |
| **Task Service** | Node.js/Python | Task creation, assignment, picking/putaway/counting logic |
| **Receiving Service** | Node.js/Python | PO management, GRN creation, putaway optimization |
| **Notification Service** | Node.js | Email/Slack/Teams/push notifications |
| **Integration Service** | Node.js | Shopify/WooCommerce/ERP sync, webhook management |
| **Reporting Service** | Python/Node.js | Report generation, data aggregation, PDF export |
| **Config Service** | Node.js | Workflow configuration, business rules, rule evaluation |

#### Data Layer
| Container | Technology | Responsibilities |
|-----------|-----------|-----------------|
| **PostgreSQL Primary** | PostgreSQL 14+ | Transactional data, real-time queries, multi-tenant isolation |
| **PostgreSQL Replica** | PostgreSQL 14+ | Read-only, reporting queries, analytics |
| **Redis Cache** | Redis 6+ | Session store, real-time metrics, task queue |
| **Message Queue** | RabbitMQ / Kafka | Async events, service-to-service communication |

#### Monitoring & Observability
| Container | Technology | Responsibilities |
|-----------|-----------|-----------------|
| **Log Aggregation** | ELK Stack / Loki | Application logs, access logs, audit trails |
| **Metrics** | Prometheus + Grafana | Service health, performance monitoring, alerting |
| **Distributed Tracing** | Jaeger | Request flow tracking, latency analysis |

---

## C3: Component Diagram (Inventory Service Example)

```mermaid
graph TB
    API["🔌 REST API<br/>GET /inventory<br/>POST /inventory/adjust<br/>GET /audit-log"]
    
    subgraph "Controllers"
        InvController["InventoryController<br/>- handleGetInventory()<br/>- handleAdjustInventory()<br/>- handleGetAuditLog()"]
    end
    
    subgraph "Services (Business Logic)"
        InvService["InventoryService<br/>- getInventory(warehouseId)<br/>- adjustInventory(sku, qty)<br/>- calculateAvailable()<br/>- validateBatch()"]
        
        BatchService["BatchService<br/>- allocateBatch(sku, qty)<br/>- selectByExpiration()<br/>- selectByLot()"]
        
        AuditService["AuditService<br/>- logTransaction()<br/>- getAuditTrail()<br/>- generateVarianceReport()"]
    end
    
    subgraph "Data Access (DAL)"
        SKURepo["SKURepository<br/>- getSKU(sku_id)<br/>- listSKUs(warehouse)<br/>- upsertSKU()"]
        
        LocationRepo["LocationRepository<br/>- getLocation(location_id)<br/>- listLocationsByZone()<br/>- updateLocationStatus()"]
        
        BatchRepo["InventoryBatchRepository<br/>- getBatch(batch_id)<br/>- listBatchesBySKU()<br/>- updateBatchQty()"]
        
        AuditRepo["AuditLogRepository<br/>- insertLog(transaction)<br/>- getTransactionHistory()"]
    end
    
    subgraph "External Dependencies"
        Cache["⚡ Redis Cache<br/>- getInventorySummary()<br/>- setInventorySummary()"]
        Queue["📤 Message Queue<br/>- publishInventoryEvent()"]
    end
    
    subgraph "Data Layer"
        DB["🗄️ PostgreSQL<br/>- sku table<br/>- location table<br/>- inventory_batch table<br/>- audit_log table"]
    end
    
    API -->|Routes to| InvController
    InvController -->|Calls| InvService
    InvController -->|Calls| AuditService
    
    InvService -->|Calls| BatchService
    InvService -->|Calls| SKURepo
    InvService -->|Calls| LocationRepo
    InvService -->|Calls| BatchRepo
    
    BatchService -->|Calls| BatchRepo
    
    AuditService -->|Calls| AuditRepo
    
    InvService -->|Read/Write Cache| Cache
    InvService -->|Publish Event| Queue
    
    SKURepo -->|Query/Insert| DB
    LocationRepo -->|Query/Insert| DB
    BatchRepo -->|Query/Insert| DB
    AuditRepo -->|Query/Insert| DB
    
    style InvController fill:#ccffcc,stroke:#00AA00
    style InvService fill:#99ccff,stroke:#0066CC
    style BatchService fill:#99ccff,stroke:#0066CC
    style AuditService fill:#99ccff,stroke:#0066CC
    style SKURepo fill:#ff99cc,stroke:#AA0055
    style LocationRepo fill:#ff99cc,stroke:#AA0055
    style BatchRepo fill:#ff99cc,stroke:#AA0055
    style AuditRepo fill:#ff99cc,stroke:#AA0055
    style Cache fill:#ffff99,stroke:#CCAA00
    style Queue fill:#ffff99,stroke:#CCAA00
    style DB fill:#ffdddd,stroke:#AA0000
```

### Component Diagram Description (Inventory Service)

#### Controllers
- **InventoryController:** HTTP endpoint handlers, request validation, response formatting

#### Services (Business Logic)
- **InventoryService:** Core business logic for inventory queries, adjustments, availability calculations
- **BatchService:** Batch allocation logic, expiration date selection (FIFO, LIFO), lot tracking
- **AuditService:** Transaction logging, audit trail generation, variance reporting

#### Data Access Layer (DAL)
- **SKURepository:** CRUD operations for SKU master data
- **LocationRepository:** Location (bin) management
- **InventoryBatchRepository:** Inventory batch tracking and updates
- **AuditLogRepository:** Immutable transaction logging

#### External Dependencies
- **Redis Cache:** Caches real-time inventory summaries for dashboard performance
- **Message Queue:** Publishes inventory change events to other services (Notification, Reporting)

---

## C3: Component Diagram (Task Service)

```mermaid
graph TB
    API["🔌 REST API<br/>GET /tasks<br/>POST /tasks<br/>PUT /tasks/{id}/complete"]
    
    subgraph "Controllers"
        TaskController["TaskController<br/>- handleGetTasks()<br/>- handleCreateTask()<br/>- handleCompleteTask()"]
    end
    
    subgraph "Services (Business Logic)"
        TaskService["TaskService<br/>- createTask(order/count)<br/>- assignTask(user)<br/>- completeTask(user)<br/>- optimizeRoute()"]
        
        RoutingService["RoutingService<br/>- optimizePath(locations)<br/>- calculateDistance()<br/>- estimateTime()"]
        
        RulesEngine["RulesEngine<br/>- evaluatePickMode()<br/>- evaluateBatchSize()<br/>- evaluateExceptions()"]
    end
    
    subgraph "Data Access (DAL)"
        TaskRepo["TaskRepository<br/>- getTask(task_id)<br/>- listTasksByUser()<br/>- listTasksByStatus()"]
        
        UserRepo["UserRepository<br/>- getUser(user_id)<br/>- listUsersByZone()"]
        
        LocationRepo["LocationRepository<br/>- getLocation(location_id)"]
    end
    
    subgraph "External Dependencies"
        InventoryService["📦 Inventory Service<br/>- reserveInventory()<br/>- releaseInventory()"]
        
        NotificationService["🔔 Notification Service<br/>- notifyUserAssignment()"]
        
        Queue["📤 Message Queue<br/>- publishTaskEvent()"]
    end
    
    subgraph "Data Layer"
        DB["🗄️ PostgreSQL<br/>- task table<br/>- user table<br/>- location table"]
    end
    
    API -->|Routes to| TaskController
    TaskController -->|Calls| TaskService
    
    TaskService -->|Calls| RulesEngine
    TaskService -->|Calls| RoutingService
    TaskService -->|Calls| TaskRepo
    TaskService -->|Calls| UserRepo
    TaskService -->|Calls| LocationRepo
    
    TaskService -->|Reserve/Release| InventoryService
    TaskService -->|Notify| NotificationService
    TaskService -->|Publish Event| Queue
    
    TaskRepo -->|Query/Insert| DB
    UserRepo -->|Query/Insert| DB
    LocationRepo -->|Query/Insert| DB
    
    style TaskController fill:#ccffcc,stroke:#00AA00
    style TaskService fill:#99ccff,stroke:#0066CC
    style RoutingService fill:#99ccff,stroke:#0066CC
    style RulesEngine fill:#99ccff,stroke:#0066CC
    style TaskRepo fill:#ff99cc,stroke:#AA0055
    style UserRepo fill:#ff99cc,stroke:#AA0055
    style LocationRepo fill:#ff99cc,stroke:#AA0055
    style InventoryService fill:#ffff99,stroke:#CCAA00
    style NotificationService fill:#ffff99,stroke:#CCAA00
    style Queue fill:#ffff99,stroke:#CCAA00
    style DB fill:#ffdddd,stroke:#AA0000
```

### Component Diagram Description (Task Service)

#### Controllers
- **TaskController:** Handles task CRUD operations and lifecycle

#### Services (Business Logic)
- **TaskService:** Task creation, assignment, completion, and orchestration
- **RoutingService:** Path optimization, distance calculation, time estimation
- **RulesEngine:** Evaluates business rules for task assignment (pick mode, batch sizing, exception handling)

#### Data Access Layer
- **TaskRepository:** Task CRUD and querying
- **UserRepository:** User/picker information
- **LocationRepository:** Location references

#### External Dependencies
- **Inventory Service:** Reserves/releases inventory when tasks are created/completed
- **Notification Service:** Alerts users of task assignments
- **Message Queue:** Publishes task events for other services

---

## C3: Component Diagram (Integration Service)

```mermaid
graph TB
    Webhook["🔗 Webhook Receiver<br/>POST /webhooks/shopify<br/>POST /webhooks/woocommerce"]
    
    subgraph "Controllers"
        WebhookController["WebhookController<br/>- handleShopifyWebhook()<br/>- handleWooCommerceWebhook()<br/>- validateSignature()"]
    end
    
    subgraph "Connectors (Protocol Adapters)"
        ShopifyConnector["ShopifyConnector<br/>- parseOrderEvent()<br/>- fetchOrderDetails()<br/>- syncInventory()<br/>- handleRefund()"]
        
        WooConnector["WooCommerceConnector<br/>- parseOrderEvent()<br/>- pollOrders()<br/>- syncInventory()<br/>- mapProducts()"]
        
        ERPConnector["ERPConnector<br/>(Extensible)<br/>- fetchPOs()<br/>- sendShipments()<br/>- syncMasterData()"]
    end
    
    subgraph "Transformation & Validation"
        OrderMapper["OrderMapper<br/>- mapShopifyOrder()<br/>- mapWooOrder()<br/>- validateOrder()"]
        
        InventoryMapper["InventoryMapper<br/>- mapInventoryOut()<br/>- calculateAvailable()"]
    end
    
    subgraph "Data Access"
        IntegrationRepo["IntegrationRepository<br/>- getConnectorConfig()<br/>- logSyncEvent()<br/>- trackExternalRef()"]
        
        OrderService["📋 Order Service<br/>- createOrder()<br/>- updateOrderStatus()"]
        
        InventoryService["📦 Inventory Service<br/>- getInventory()<br/>- updateReserved()"]
    end
    
    subgraph "External Systems"
        ShopifyAPI["🛍️ Shopify API<br/>GET /orders<br/>POST /inventory_levels"]
        
        WooAPI["🛍️ WooCommerce API<br/>GET /orders<br/>POST /products"]
        
        Queue["📤 Message Queue<br/>- publishSyncEvent()"]
    end
    
    Webhook -->|Routes| WebhookController
    WebhookController -->|Routes| ShopifyConnector
    WebhookController -->|Routes| WooConnector
    
    ShopifyConnector -->|Transform| OrderMapper
    WooConnector -->|Transform| OrderMapper
    
    OrderMapper -->|Create| OrderService
    OrderMapper -->|Transform| InventoryMapper
    
    InventoryMapper -->|Sync| InventoryService
    
    ShopifyConnector -->|API Call| ShopifyAPI
    WooConnector -->|API Call| WooAPI
    
    ShopifyConnector -->|Log| IntegrationRepo
    WooConnector -->|Log| IntegrationRepo
    
    ShopifyConnector -->|Publish| Queue
    WooConnector -->|Publish| Queue
    
    style WebhookController fill:#ccffcc,stroke:#00AA00
    style ShopifyConnector fill:#99ccff,stroke:#0066CC
    style WooConnector fill:#99ccff,stroke:#0066CC
    style ERPConnector fill:#99ccff,stroke:#0066CC
    style OrderMapper fill:#ffff99,stroke:#CCAA00
    style InventoryMapper fill:#ffff99,stroke:#CCAA00
    style IntegrationRepo fill:#ff99cc,stroke:#AA0055
    style OrderService fill:#ff99cc,stroke:#AA0055
    style InventoryService fill:#ff99cc,stroke:#AA0055
    style ShopifyAPI fill:#ffdddd,stroke:#AA0000
    style WooAPI fill:#ffdddd,stroke:#AA0000
    style Queue fill:#ffff99,stroke:#CCAA00
```

### Component Diagram Description (Integration Service)

#### Controllers
- **WebhookController:** Receives and validates webhooks from external platforms

#### Connectors (Protocol Adapters)
- **ShopifyConnector:** Shopify-specific logic (order parsing, inventory sync)
- **WooCommerceConnector:** WooCommerce-specific logic (polling, product mapping)
- **ERPConnector:** Extensible framework for ERP integrations (NetSuite, Odoo, SAP)

#### Transformation & Validation
- **OrderMapper:** Converts external order formats to internal Order model
- **InventoryMapper:** Maps inventory calculations for external platform sync

#### Data Access
- **IntegrationRepository:** Connector configuration, sync event logging, external reference tracking
- **Order Service:** Creates/updates orders from external sources
- **Inventory Service:** Syncs reserved quantities back to external platforms

---

## Data Flow Diagrams

### Flow 1: Order Fulfillment (Picking)

```mermaid
sequenceDiagram
    participant Customer as 👤 Customer (Mobile)
    participant API as 🔌 API Gateway
    participant TaskSvc as ✓ Task Service
    participant InvSvc as 📦 Inventory Service
    participant Queue as 📤 Message Queue
    participant NotifSvc as 🔔 Notification Service
    participant DB as 🗄️ Database
    
    Note over Customer,DB: Order Received (from Shopify)
    API->>TaskSvc: POST /tasks (create pick task)
    TaskSvc->>InvSvc: Reserve inventory
    InvSvc->>DB: Update inventory_batch (reserved qty)
    TaskSvc->>DB: Insert task record
    TaskSvc->>Queue: Publish task.created event
    Queue->>NotifSvc: Subscribe task.created
    NotifSvc->>Customer: Push notification "Task assigned"
    
    Note over Customer,DB: Picker Accepts Task
    Customer->>API: GET /tasks/{task_id}
    API->>TaskSvc: Fetch task details
    TaskSvc->>DB: Query task, location, SKU
    DB-->>TaskSvc: Task details
    TaskSvc-->>API: Response
    API-->>Customer: Task in mobile app
    
    Note over Customer,DB: Picker Scans Barcode
    Customer->>API: POST /tasks/{id}/scan (barcode, qty)
    API->>TaskSvc: Validate scan
    TaskSvc->>InvSvc: Validate inventory
    InvSvc->>DB: Check batch available qty
    DB-->>InvSvc: Inventory valid
    InvSvc-->>TaskSvc: Scan valid
    TaskSvc->>DB: Update task (qty picked)
    TaskSvc->>Queue: Publish task.scan event
    
    Note over Customer,DB: Picker Completes Pick
    Customer->>API: POST /tasks/{id}/complete
    API->>TaskSvc: Complete task
    TaskSvc->>InvSvc: Confirm inventory deduction
    InvSvc->>DB: Update inventory_batch (reserved→picked)
    TaskSvc->>DB: Update task status=completed
    TaskSvc->>Queue: Publish task.completed event
    Queue->>NotifSvc: Subscribe task.completed
    NotifSvc->>API: Update order status = picking_done
```

### Flow 2: Shopify Order Sync

```mermaid
sequenceDiagram
    participant Shopify as 🛍️ Shopify
    participant API as 🔌 API Gateway
    participant IntSvc as 🔗 Integration Service
    participant OrderSvc as 📋 Order Service
    participant InvSvc as 📦 Inventory Service
    participant Queue as 📤 Message Queue
    participant DB as 🗄️ Database
    
    Note over Shopify,DB: Customer places order on Shopify
    Shopify->>API: POST /webhooks/shopify (order.created)
    API->>IntSvc: Route webhook
    IntSvc->>IntSvc: Validate webhook signature
    IntSvc->>IntSvc: Parse Shopify order
    
    IntSvc->>OrderSvc: Create order (customer, lines)
    OrderSvc->>DB: Insert order, order_lines
    OrderSvc->>Queue: Publish order.created
    
    Queue->>InvSvc: Subscribe order.created
    InvSvc->>DB: Reserve inventory (allocate batch)
    InvSvc->>Queue: Publish inventory.reserved
    
    Queue->>IntSvc: Subscribe inventory.reserved
    IntSvc->>Shopify: PATCH /inventory_levels (update available qty)
    Shopify-->>IntSvc: Inventory updated
    
    IntSvc->>DB: Log sync event (external_order_id, warehouse_order_id)
    IntSvc-->>API: Webhook acknowledged
```

### Flow 3: Inventory Adjustment (Cycle Count)

```mermaid
sequenceDiagram
    participant Manager as 👤 Manager (Dashboard)
    participant API as 🔌 API Gateway
    participant TaskSvc as ✓ Task Service
    participant InvSvc as 📦 Inventory Service
    participant Counter as 👤 Counter (Mobile)
    participant DB as 🗄️ Database
    
    Note over Manager,DB: Manager initiates cycle count
    Manager->>API: POST /cycle-count (zone: A)
    API->>TaskSvc: Create count tasks
    TaskSvc->>DB: Insert count task records
    TaskSvc->>Counter: Assign count tasks
    
    Note over Counter,DB: Counter scans and counts
    Counter->>API: GET /tasks/{task_id}
    API->>TaskSvc: Fetch count task
    TaskSvc->>DB: Query location, expected qty
    DB-->>API: Task details
    Counter->>API: POST /tasks/{id}/count (physical_qty)
    API->>TaskSvc: Submit count
    
    Note over Counter,DB: System validates variance
    TaskSvc->>InvSvc: Calculate variance
    InvSvc->>DB: Query inventory_batch.quantity_on_hand
    DB-->>InvSvc: On-hand qty
    InvSvc->>InvSvc: Variance = physical_qty - on_hand_qty
    alt Variance > threshold
        InvSvc->>DB: Flag variance record
        InvSvc->>API: Alert manager
        Note over Manager,DB: Manager reviews & approves adjustment
        Manager->>API: POST /inventory/adjust (adjust_qty, reason)
        API->>InvSvc: Execute adjustment
        InvSvc->>DB: Update inventory_batch qty
        InvSvc->>DB: Insert audit_log
    else Variance within tolerance
        InvSvc->>DB: Mark count complete
    end
```

---

## Deployment Architecture

```mermaid
graph TB
    subgraph "AWS Account"
        subgraph "VPC"
            subgraph "Public Subnet"
                CloudFront["☁️ CloudFront CDN<br/>- Static Assets<br/>- API Caching"]
                ALB["⚖️ Application Load Balancer<br/>- TLS Termination<br/>- Traffic Distribution"]
            end
            
            subgraph "Private Subnet (EKS Cluster)"
                K8s["🐳 Kubernetes Cluster<br/>(EKS)"]
                
                subgraph "Pods"
                    InvPod["📦 Inventory<br/>Replicas: 3"]
                    OrderPod["📋 Order<br/>Replicas: 3"]
                    TaskPod["✓ Task<br/>Replicas: 3"]
                    IntPod["🔗 Integration<br/>Replicas: 2"]
                    NotifPod["🔔 Notification<br/>Replicas: 2"]
                    ReportPod["📊 Reporting<br/>Replicas: 1"]
                end
            end
            
            subgraph "Data Layer"
                RDS["🗄️ RDS PostgreSQL<br/>- Primary (Multi-AZ)<br/>- Read Replicas"]
                ElastiCache["⚡ ElastiCache Redis<br/>- Cache Cluster<br/>- Session Store"]
                MQ["📤 RabbitMQ Cluster<br/>- Message Queue<br/>- Event Stream"]
            end
            
            subgraph "Storage & Logs"
                S3["☁️ S3 Buckets<br/>- Photos<br/>- Documents<br/>- Backups"]
                CloudWatch["📊 CloudWatch<br/>- Logs<br/>- Metrics<br/>- Alarms"]
                ELK["📝 ELK Stack<br/>- Elasticsearch<br/>- Kibana"]
            end
        end
        
        subgraph "Monitoring"
            Prometheus["📈 Prometheus<br/>- Metrics Scraping"]
            Grafana["📊 Grafana<br/>- Dashboards<br/>- Alerting"]
            PagerDuty["🔔 PagerDuty<br/>- Incident Management"]
        end
    end
    
    subgraph "Edge"
        Mobile["📱 Mobile Apps<br/>(iOS/Android)"]
        Browser["🖥️ Web Browsers<br/>(React Dashboard)"]
    end
    
    Mobile -->|HTTPS| ALB
    Browser -->|HTTPS| ALB
    Browser -->|Static| CloudFront
    
    ALB -->|Routes| K8s
    
    K8s -->|Reads/Writes| RDS
    K8s -->|Caches| ElastiCache
    K8s -->|Publishes/Consumes| MQ
    
    InvPod -->|Scales| K8s
    OrderPod -->|Scales| K8s
    TaskPod -->|Scales| K8s
    IntPod -->|Scales| K8s
    
    K8s -->|Stores| S3
    K8s -->|Sends Logs| CloudWatch
    K8s -->|Sends Logs| ELK
    
    Prometheus -->|Scrapes| K8s
    Grafana -->|Queries| Prometheus
    Grafana -->|Alerts| PagerDuty
    
    CloudWatch -->|Alerts| PagerDuty
    
    style CloudFront fill:#ffcc99,stroke:#CC6600,stroke-width:2px
    style ALB fill:#ffcc99,stroke:#CC6600,stroke-width:2px
    style K8s fill:#99ccff,stroke:#0066CC,stroke-width:2px
    style InvPod fill:#ccffcc,stroke:#00AA00
    style OrderPod fill:#ccffcc,stroke:#00AA00
    style TaskPod fill:#ccffcc,stroke:#00AA00
    style IntPod fill:#ccffcc,stroke:#00AA00
    style NotifPod fill:#ccffcc,stroke:#00AA00
    style ReportPod fill:#ccffcc,stroke:#00AA00
    style RDS fill:#ff99cc,stroke:#AA0055,stroke-width:2px
    style ElastiCache fill:#ff99cc,stroke:#AA0055,stroke-width:2px
    style MQ fill:#ff99cc,stroke:#AA0055,stroke-width:2px
    style S3 fill:#ffdddd,stroke:#660000
    style CloudWatch fill:#ffdddd,stroke:#660000
    style ELK fill:#ffdddd,stroke:#660000
    style Prometheus fill:#ffff99,stroke:#CCAA00
    style Grafana fill:#ffff99,stroke:#CCAA00
    style PagerDuty fill:#ffff99,stroke:#CCAA00
    style Mobile fill:#ccffcc,stroke:#00AA00,stroke-width:2px
    style Browser fill:#ccffcc,stroke:#00AA00,stroke-width:2px
```

### Deployment Notes
- **Kubernetes (EKS):** Microservices deployed as containerized pods with auto-scaling
- **Multi-AZ RDS:** High availability with synchronous replicas
- **ElastiCache:** In-memory cache for real-time metrics and session state
- **RabbitMQ Cluster:** Distributed message queue with durable queues
- **S3:** Scalable object storage for photos, documents, backups
- **CloudFront CDN:** Global content delivery for static assets
- **Monitoring Stack:** Prometheus + Grafana for metrics, ELK for centralized logging, PagerDuty for alerting

---

## Technology Stack Summary

### Frontend
| Layer | Technology | Justification |
|-------|-----------|---------------|
| Web Dashboard | React 18 + TypeScript | Modern, component-driven, strong ecosystem |
| State Management | Redux Toolkit | Predictable state, time-travel debugging |
| Real-time Updates | WebSocket + Socket.io | Real-time KPI updates, low latency |
| Charting | Chart.js / Recharts | Lightweight, responsive charts |
| Mobile App | React Native or Flutter | Cross-platform iOS/Android, code reuse |

### Backend
| Layer | Technology | Justification |
|-------|-----------|---------------|
| API | Node.js (Express/Fastify) | Fast, async I/O, JavaScript ecosystem |
| Orchestration | Kubernetes (EKS) | Auto-scaling, rolling updates, self-healing |
| Message Queue | RabbitMQ or Apache Kafka | Durable events, fan-out, exactly-once delivery |
| Cache | Redis | Fast, in-memory, pub/sub support |
| Search | Elasticsearch (optional) | Full-text inventory search, analytics |

### Data
| Layer | Technology | Justification |
|-------|-----------|---------------|
| Primary DB | PostgreSQL 14+ | ACID, JSON, native partitioning, JSON query |
| Data Warehouse | Snowflake or Redshift | Columnar, historical analytics, cost-effective |
| Archive | S3 + Glacier | Long-term retention, audit compliance |

### DevOps & Infrastructure
| Layer | Technology | Justification |
|-------|-----------|---------------|
| Infrastructure | AWS (Terraform) | IaC, multi-AZ, managed services |
| Container Registry | ECR | Native AWS integration |
| CI/CD | GitHub Actions / GitLab CI | Built-in, cost-effective, workflow-driven |
| Monitoring | Prometheus + Grafana | Open-source, extensible, industry standard |
| Log Aggregation | ELK Stack or Loki | Centralized logs, searchable, real-time |
| APM | Jaeger or Datadog | Distributed tracing, latency insights |

---

## Architecture Decision Records (ADRs)

### ADR-1: Microservices Architecture

**Decision:** Adopt microservices pattern with independent services per business domain

**Rationale:**
- ✅ Independent scalability (pick service scales 10x, reporting scales 2x)
- ✅ Technology flexibility (pick service in Node.js, reporting in Python)
- ✅ Team autonomy (teams own entire service lifecycle)
- ❌ Operational complexity (service coordination, debugging)
- ❌ Network latency (inter-service calls)

**Mitigations:**
- Use API gateway for unified entry point and logging
- Async messaging for non-critical updates
- Service mesh (Istio) for observability and resilience

---

### ADR-2: Event-Driven Architecture

**Decision:** Use message queue (RabbitMQ) for asynchronous service communication

**Rationale:**
- ✅ Decouples services (inventory doesn't need to know about reporting)
- ✅ Handles spikes (queue buffers traffic during peak picking)
- ✅ Enables audit trail (all events immutable and logged)
- ❌ Eventual consistency (inventory changes aren't instant everywhere)
- ❌ Operational burden (queue management, DLQ handling)

**Mitigations:**
- Synchronous API for critical paths (order creation, inventory validation)
- Async messaging only for non-blocking operations (notifications, reporting)
- Dead letter queues (DLQ) for failed messages with monitoring

---

### ADR-3: Multi-Tenancy via Schema Isolation

**Decision:** Isolate customers at schema level in single PostgreSQL instance

**Rationale:**
- ✅ Cost-effective (shared infrastructure)
- ✅ Easy backup/restore per customer (one schema)
- ✅ Simple RBAC (schema-level permissions)
- ❌ Limited scaling (single DB becomes bottleneck)
- ❌ Shared resource contention (one noisy tenant affects all)

**Mitigations:**
- Monitor per-schema query performance
- Implement connection pooling per customer
- Plan for shard migration (Phase 2) as customers grow

---

### ADR-4: PostgreSQL as Primary Data Store

**Decision:** Use PostgreSQL as primary transactional database

**Rationale:**
- ✅ ACID compliance (inventory transactions must be consistent)
- ✅ Advanced features (JSON, full-text search, partitioning)
- ✅ Mature ecosystem and tooling
- ✅ Excellent Node.js drivers (pg, Knex, TypeORM)
- ❌ Doesn't scale horizontally as easily as NoSQL

**Mitigations:**
- Use read replicas for reporting/analytics
- Implement caching layer (Redis) for hot data
- Archive old data to data warehouse (Snowflake)

---

### ADR-5: Real-Time Dashboard via WebSocket

**Decision:** Use WebSocket for real-time metric updates instead of polling

**Rationale:**
- ✅ Low latency (< 1 second updates vs. 30 second polls)
- ✅ Efficient (server pushes, not client pulls)
- ✅ Better UX (instant KPI changes)
- ❌ Stateful connections (harder to scale)
- ❌ Browser compatibility (older browsers need fallback)

**Mitigations:**
- Use Socket.io for automatic fallback (polling if WebSocket unavailable)
- Implement connection pooling per user
- Auto-reconnect logic on disconnect

---

## Conclusion

This C4 architecture provides a solid foundation for the AI WMS Phase 1 launch. Key strengths:
- **Modularity:** Independent services enable team scaling and technology choice
- **Resilience:** Event-driven design tolerates service failures
- **Scalability:** Kubernetes + auto-scaling handles growth
- **Observability:** Comprehensive monitoring and tracing
- **Multi-Tenancy:** Efficient resource utilization for SaaS economics

**Next Steps:**
1. Create detailed API specifications (OpenAPI/Swagger)
2. Design database schema and indexing strategy
3. Prototype critical path (order → task → pick)
4. Set up development environment (Docker Compose, local K8s)
5. Begin Phase 1 development (Month 1)
