# Detailed Product Requirements Document (PRD) — SaaS Warehouse Management System

**Document Version:** 1.0  
**Last Updated:** December 2025  
**Status:** Foundation Phase (Months 0–6)

---

## Table of Contents

1. [Executive Summary](#executive-summary)
2. [Product Overview](#product-overview)
3. [User Stories & Personas](#user-stories--personas)
4. [Core Features & Detailed Requirements](#core-features--detailed-requirements)
5. [Phase 1 Detailed Specifications](#phase-1-detailed-specifications)
6. [Data Model & Architecture](#data-model--architecture)
7. [Integration Points](#integration-points)
8. [Security & Compliance](#security--compliance)
9. [Performance & Scalability](#performance--scalability)
10. [UI/UX Guidelines](#uiux-guidelines)
11. [Success Metrics & Acceptance Criteria](#success-metrics--acceptance-criteria)
12. [Dependencies & Constraints](#dependencies--constraints)

---

## Executive Summary

The AI WMS is a cloud-native SaaS platform designed to modernize warehouse operations for mid-market businesses. Phase 1 delivers core inventory, receiving, basic picking, mobile scanning, and real-time visibility. The system is built on a microservices architecture with an API-first design, enabling rapid integration with e-commerce, ERP, and logistics ecosystems.

**Target Launch:** End of Phase 1 (Month 6)  
**Primary Use Case:** Mid-market warehouses (50–500 SKUs, 5–50 workers)  
**Business Model:** Subscription SaaS (per warehouse/month + transaction fees)

---

## Product Overview

### Vision
Reduce warehouse labor costs by 25–40% while improving accuracy and throughput through intelligent automation and real-time visibility.

### Core Pillars (Phase 1 Focus)
1. **Inventory Excellence** — Real-time tracking and multi-location support
2. **Intelligent Fulfillment** — Configurable workflows for picking/packing
3. **Labor Productivity** — Mobile scanning and task optimization
4. **Automation & Integration** — API-first, REST/GraphQL, prebuilt connectors
5. **Insights & Optimization** — Real-time dashboards and alerting

### Positioning
- **vs. Legacy WMS:** 70% faster deployment, 60% lower TCO, modern UX
- **vs. Open Source:** Enterprise SaaS with 24/7 support, compliance, multi-tenancy
- **vs. Competitors:** Configurable without code, true API-first, weekly releases

---

## User Stories & Personas

### Persona 1: Warehouse Manager (Lisa)
**Goals:** Daily visibility, labor efficiency, order accuracy  
**Pain Points:** Manual tracking, labor cost visibility, slow exception handling  
**Key Stories:**
- "As a warehouse manager, I want a real-time dashboard showing inventory levels across all bins so I can spot discrepancies immediately."
- "As a warehouse manager, I want to track picking accuracy and labor productivity per staff member to optimize incentives."
- "As a warehouse manager, I want to configure pick routes without code so I can adapt to seasonal changes."

### Persona 2: Operations Director (Marcus)
**Goals:** KPI tracking, compliance, cost reduction  
**Pain Points:** Manual reporting, no predictive insights, multi-warehouse visibility  
**Key Stories:**
- "As an operations director, I want a custom dashboard showing NPS, shrinkage rate, order accuracy across all warehouses."
- "As an operations director, I want automated alerts when inventory accuracy drops below 99.5%."
- "As an operations director, I want to export compliance reports (expiration audits, serial tracking) with one click."

### Persona 3: Picker/Packer (Juan)
**Goals:** Simple workflows, fast task completion, clear instructions  
**Pain Points:** Confusing systems, unclear pick lists, manual data entry  
**Key Stories:**
- "As a picker, I want a mobile app that shows me step-by-step pick instructions with photos so I can work faster."
- "As a picker, I want the system to validate every scan to prevent mistakes before they happen."
- "As a picker, I want to see my personal productivity stats to compete with teammates (gamification)."

### Persona 4: Systems Integrator / Tech Lead (Priya)
**Goals:** Easy API integration, stable webhooks, clear documentation  
**Pain Points:** Complex integrations, API rate limits, poor webhook delivery guarantees  
**Key Stories:**
- "As an integrator, I want a complete REST/GraphQL API with webhooks so I can sync inventory with the customer's ERP in real-time."
- "As an integrator, I want prebuilt connectors for Shopify, Odoo, and NetSuite so I can reduce custom development."
- "As an integrator, I want rate-limiting info and error codes in documentation so I can optimize integration architecture."

---

## Core Features & Detailed Requirements

### Feature 1: Inventory Management

#### 1.1 Inventory Visibility
**Requirement:** Real-time view of inventory across locations, bins, and SKUs

**Functional Requirements:**
- Search inventory by SKU, barcode, product name, or batch number
- Filter by warehouse, zone, location status (active, damaged, overstock)
- Display inventory metrics: on-hand qty, reserved qty, available qty, aging
- Support for lot/batch tracking with expiration dates
- Support for serial numbers with full audit trail
- Multi-UOM (unit of measure) support (e.g., pallet, case, unit)

**Technical Requirements:**
- Inventory queries return results in < 500ms for 100K SKUs
- Real-time updates via WebSocket for dashboard users
- Eventual consistency model: updates propagate within 5 seconds
- Audit log captures all inventory transactions (FIFO, LIFO, expiration selection)

**Acceptance Criteria:**
- User can view current inventory in < 2 seconds
- Discrepancies are logged with user, timestamp, and reason code
- Lot/batch filtering works across locations
- Serial number lookups are instant and auditable

#### 1.2 Cycle Counting & Audit
**Requirement:** Enable physical counts and variance detection

**Functional Requirements:**
- Create cycle count tasks targeting specific zones, locations, or SKU classes (ABC)
- Mobile scanning interface for fast counting with quick entry
- Variance detection: flag mismatches > 1 unit or 5% (configurable)
- Auto-generate adjustment batches for approval
- Audit trail of all counts, adjustments, and approvals
- Historical variance analysis (by zone, SKU, time period)

**Technical Requirements:**
- Cycle count data syncs offline, reconciles when connectivity returns
- Variance detection runs within 100ms of final count submission
- Adjustment batches queue for approval; locked until approved
- Archive old counts quarterly for compliance

**Acceptance Criteria:**
- Users can complete zone count in < 30 minutes for 500 SKUs
- Variance alerts trigger within 2 minutes of count finalization
- Audit trail shows all versions of counts and adjustments
- Historical reports show trend of accuracy by zone

---

### Feature 2: Receiving & Putaway

#### 2.1 Purchase Order (PO) Management
**Requirement:** Track inbound goods from PO to bin placement

**Functional Requirements:**
- Import POs via API or manual entry (SKU, qty, expected delivery, supplier)
- Track PO status: draft, transmitted, received, inspected, putaway complete
- Create Goods Receipt Receipts (GRN) for partial/full receipts
- Log discrepancies: short ships, overs, damaged goods
- Generate putaway tasks automatically or manually
- Support for blind receiving (scan and validate against PO)

**Technical Requirements:**
- Batch PO imports (100+ at a time) process within 5 seconds
- PO-to-putaway workflow triggers automatically on GRN creation
- Putaway optimization selects bin locations based on rules (zone affinity, cube utilization)

**Acceptance Criteria:**
- User creates PO to putaway task in < 2 minutes
- System flags short ships within 1 minute of receipt
- Putaway tasks route to correct zones without error
- Damaged goods are flagged and quarantined

#### 2.2 Putaway Workflow
**Requirement:** Optimize placement of received inventory

**Functional Requirements:**
- Intelligent bin selection: considers zone, cube, weight, fragility, ABC classification
- Putaway task list with mobile scanning interface
- Batch putaway (multiple SKUs per task) to reduce labor
- Exceptions flagging: over-full zone, overweight bin, putaway hold reasons
- Putaway confirmation with photo verification (optional)
- Re-putaway workflow for damaged or incorrect placements

**Technical Requirements:**
- Bin selection algorithm runs in < 100ms, evaluates 50+ rule conditions
- Putaway tasks are optimized by zone to minimize travel
- Photos are compressed to 500KB max for mobile bandwidth
- Putaway audit trail is immutable

**Acceptance Criteria:**
- Putaway tasks are correctly routed to optimal bins 99% of the time
- Putaway labor is 15% faster than manual bin selection
- Users can putaway 100 units/hour with mobile app
- Bin cube utilization improves 20% vs. manual methods

---

### Feature 3: Picking Workflows

#### 3.1 Single Pick / Simple Picking
**Requirement:** Enable basic pick-and-scan picking for simple orders

**Functional Requirements:**
- Create pick tasks from orders (1+ SKUs per order)
- Mobile picking interface with SKU, location, and qty guidance
- Scan validation: user scans barcode, system confirms quantity and location
- Exception handling: short picks, item not found, quantity mismatch
- Picking confirmation with optional photo verification
- Integration with wave planning (Phase 2)

**Technical Requirements:**
- Pick tasks are assigned in < 2 seconds per order
- Mobile app works offline and syncs when connectivity returns
- Scan validation happens in < 500ms (barcode validation + inventory check)
- Pick task sequencing minimizes travel distance (heuristic-based)

**Acceptance Criteria:**
- Pickers complete 50+ orders per hour
- Picking accuracy is 99.8%+ (< 2 errors per 1,000 items)
- Pickers spend < 5% time on exception handling
- System supports 100+ concurrent pickers

#### 3.2 Batch & Cluster Picking
**Requirement:** Enable labor-efficient batch picking for higher throughput

**Functional Requirements:**
- Group multiple orders into batches based on zone affinity
- Cluster picking route: optimize travel sequence within cluster
- Smart batch sizing: balance labor efficiency with inventory disruption
- Cluster breakdown and sort workflow
- Partial batch picks (e.g., pick half a cluster, return to staging)
- Batch consolidation and packing assignment

**Technical Requirements:**
- Batch creation algorithm runs in < 500ms for 100 orders
- Cluster routing uses traveling salesman heuristic for optimal travel
- System supports variable batch sizes (5–50 orders) based on rules
- Partial pick workflows maintain order integrity

**Acceptance Criteria:**
- Batch picking reduces labor vs. single picking by 25%+
- Picking accuracy remains > 99.5% in batch mode
- System supports 500+ orders per hour in batch mode
- Routing reduces travel distance by 30% vs. manual routing

---

### Feature 4: Mobile Scanning App (MVP)

#### 4.1 Mobile App Platform
**Requirement:** Provide offline-capable scanning interface for warehouse workers

**Functional Requirements:**
- Native iOS and Android apps (React Native or Flutter)
- Barcode scanning via camera (code128, code39, EAN-13, QR)
- Offline mode: app queues actions, syncs when online
- Login with warehouse ID, employee ID
- Multi-task interface: switch between picking, putaway, counting
- Real-time sync status indicator
- Voice guidance for picks (optional audio)

**Technical Requirements:**
- App works offline for up to 2 hours without connectivity
- Sync queue is resilient: automatically retries failed transactions
- App uses biometric authentication (fingerprint/face) for login
- App notifications for reassignments, priority orders
- App memory footprint < 100MB

**Acceptance Criteria:**
- App download size < 50MB
- Scan validation happens in < 1 second
- Offline sync queues up to 500 transactions
- App has < 1% crash rate (beta testing)
- Workers prefer app over paper picks 90%+

#### 4.2 Mobile UX
**Requirement:** Optimize UX for fast, error-free scanning

**Functional Requirements:**
- Large touch targets (minimum 48px button size)
- High contrast color scheme for warehouse lighting
- Audio feedback on successful/failed scans
- One-handed operation support
- Minimal form fields per screen (< 3 inputs)
- Quick-pick workflow: scan -> system auto-confirms qty -> move to next

**Technical Requirements:**
- Animations render at 60fps
- Page transitions < 300ms
- Camera autofocus optimized for barcodes at 6–12 inches
- Battery usage < 5% per hour active picking

**Acceptance Criteria:**
- Users prefer app over RF terminals by > 80%
- Picking speed increases 20% with app vs. RF terminals
- Error rates decrease 30% with guided scanning

---

### Feature 5: Core Reporting Dashboard

#### 5.1 Real-Time Metrics Dashboard
**Requirement:** Provide instant visibility into warehouse operations

**Functional Requirements:**
- KPI cards: inventory on-hand, orders in queue, pickers active, picking in progress
- Live heatmap: zones with high activity, bottlenecks
- Order status breakdown: received, picking, packed, shipped
- Labor metrics: pickers active, picking rate (units/hour), accuracy %
- Alerts: order delays, low inventory, system issues
- Customizable dashboard: drag-and-drop widgets

**Technical Requirements:**
- Dashboard updates in real-time (< 2 second latency)
- Heatmap refreshes every 30 seconds
- Support for 50+ concurrent dashboard users
- Data aggregation happens server-side (not client)
- Historical data archived monthly

**Acceptance Criteria:**
- Managers see all key metrics in < 5 seconds
- No performance degradation with 100 concurrent users
- Alerts trigger within 60 seconds of condition
- Dashboard mobile-responsive

#### 5.2 Standard Reports
**Requirement:** Enable data export and compliance reporting

**Functional Requirements:**
- Inventory valuation report (by SKU, location, cost)
- Picking efficiency report (by picker, shift, product)
- Receiving summary (POs received, variances)
- Shrinkage analysis (variance trends by zone)
- Expiration aging report (by product, location, days to expiration)
- Audit trail report (who did what, when)
- Export to CSV, PDF, Excel

**Technical Requirements:**
- Reports generate in < 10 seconds for 1 month of data
- Historical data queryable for 3 years
- PDF generation optimized for 1000+ pages
- Scheduled reports email via SMTP

**Acceptance Criteria:**
- User can export shrinkage report in < 2 minutes
- Reports are accurate to within 1 decimal place
- Audit trails show all changes with timestamps
- Compliance reports are audit-ready

---

### Feature 6: E-Commerce Integrations (Phase 1)

#### 6.1 Shopify Connector
**Requirement:** Sync orders from Shopify in real-time

**Functional Requirements:**
- OAuth integration with Shopify
- Real-time order sync via webhooks
- Automatic order validation and error logging
- Support for simple and variants
- Inventory sync back to Shopify (reserved qty, available qty)
- Returns/refund workflow integration

**Technical Requirements:**
- Orders sync within 5 minutes of Shopify creation
- Inventory updates back to Shopify within 2 minutes
- Webhook retry logic: 3 attempts over 10 minutes
- Rate limiting: respect Shopify API limits

**Acceptance Criteria:**
- 99%+ of orders sync without manual intervention
- Inventory accuracy in Shopify matches WMS within 1 hour
- Zero lost orders over 30-day period

#### 6.2 WooCommerce Connector
**Requirement:** Support self-hosted and hosted WooCommerce stores

**Functional Requirements:**
- REST API integration (WooCommerce REST API v3+)
- Order import polling (configurable interval, default 5 min)
- Product mapping interface: WooCommerce ID → WMS SKU
- Inventory sync to WooCommerce
- Order status updates (processing → shipped)

**Technical Requirements:**
- Support for 1000s of orders per day
- Polling architecture (no webhooks) tolerates 30+ minute delays
- Product mapping cached and refreshed hourly
- Error logging and manual sync UI

**Acceptance Criteria:**
- 99%+ order sync success rate
- Inventory data < 2 hours out of sync
- Manual sync available for failed orders

---

### Feature 7: Configuration & Customization Engine

#### 7.1 Workflow Configuration
**Requirement:** Enable non-technical users to customize picking/putaway workflows

**Functional Requirements:**
- Visual workflow designer: drag-and-drop steps, conditions, rules
- Pre-built templates: single-pick, batch-pick, wave-plan, putaway
- Rule builder: if-then logic without code
  - If: order > 20 items → Then: batch picking
  - If: zone = dock → Then: putaway hold for QC
- Workflow versioning and rollback
- A/B testing framework for workflow changes
- Workflow analytics: time per step, errors, abandonment

**Technical Requirements:**
- Visual editor runs in browser (no server-side compilation needed)
- Rule evaluation runs in < 100ms per transaction
- Workflow changes take effect within 1 minute for new tasks
- Historical audit of all workflow changes

**Acceptance Criteria:**
- Non-technical user can create new workflow in < 1 hour
- Workflow changes don't require code deployment
- Workflow changes are tested before production rollout

#### 7.2 Business Rules Engine
**Requirement:** Centralize inventory and fulfillment business logic

**Functional Requirements:**
- Configurable rules for:
  - Bin selection (zone, cube, weight, fragility)
  - Pick wave creation (time-based, qty-based, order-based)
  - Exception handling (when to hold, escalate, manual review)
  - Inventory valuation (FIFO, LIFO, weighted average)
  - Labor routing (assign pickers based on skill, zone affinity)
- Rule priority system (precedence when multiple rules apply)
- Rule testing sandbox

**Technical Requirements:**
- Rules engine evaluates in < 50ms for 100+ rule conditions
- Rules are versioned and changes are logged
- Rule conflicts are detected and flagged
- Rules can be toggled on/off without redeployment

**Acceptance Criteria:**
- User can add/modify 10+ business rules without IT support
- Picking accuracy improves 5%+ when using configured rules
- No production incidents due to rule conflicts

---

## Phase 1 Detailed Specifications

### Timeline & Milestones
- **Month 1–2:** Inventory, receiving, putaway, API scaffolding
- **Month 2–4:** Mobile app MVP, picking workflows, connectors
- **Month 4–6:** Dashboard, reporting, testing, launch prep

### MVP Feature Set (Months 0–6)
| Feature | Status | Acceptance Criteria |
|---------|--------|-------------------|
| Real-time inventory | Core | < 500ms queries for 100K SKUs |
| Receiving & putaway | Core | 99% auto-routing accuracy |
| Single picking | Core | 99.8% accuracy, 50 units/hour |
| Batch picking | Core | 25% labor reduction |
| Mobile app (iOS/Android) | Core | < 50MB, offline capable |
| Dashboard (real-time) | Core | < 2 second update latency |
| Shopify connector | Prebuilt | 99%+ sync success |
| WooCommerce connector | Prebuilt | 99%+ sync success |
| Basic reporting | Core | 10+ standard reports |
| API (REST + webhooks) | Core | Full CRUD for inventory, orders |

### Out of Scope (Phase 2+)
- Wave planning (advanced)
- Shipping module / carrier integration
- Multi-warehouse management
- Labor productivity tools (advanced)
- AI/ML forecasting
- Robotics/MHE framework
- Compliance photo capture
- Advanced reporting / BI tools

---

## Data Model & Architecture

### Entity Relationship Diagram (Conceptual)

```
Warehouse (1) ---> (many) Location
             ---> (many) SKU
             ---> (many) InventoryBatch
             ---> (many) Order
             ---> (many) Task
             ---> (many) User

InventoryBatch (many) ---> (1) SKU
                    ---> (1) Location
                    ---> (1) Warehouse

Order (many) ---> (1) Warehouse
           ---> (many) OrderLine
           ---> (many) Task

OrderLine (many) ---> (1) SKU
                ---> (1) InventoryBatch

Task (many) ---> (1) User
          ---> (1) OrderLine or InventoryBatch
          ---> (1) Location
```

### Core Entities

#### Warehouse
```
{
  id: UUID,
  name: string,
  status: "active" | "inactive",
  timezone: string,
  coordinates: { lat, lon },
  config: {
    pick_mode: "single" | "batch",
    bin_selection_rule: "zone_first" | "cube_optimal",
    cycle_count_frequency: "daily" | "weekly" | "monthly"
  },
  created_at: timestamp,
  updated_at: timestamp
}
```

#### SKU (Stock Keeping Unit)
```
{
  id: UUID,
  warehouse_id: UUID,
  sku: string (unique within warehouse),
  name: string,
  description: string,
  barcode: string,
  uom: enum ["unit", "case", "pallet"],
  dimensions: { length, width, height, unit },
  weight: float,
  fragile: boolean,
  hazmat: boolean,
  cost: float,
  valuation_method: "FIFO" | "LIFO" | "weighted_avg",
  reorder_point: integer,
  reorder_qty: integer,
  created_at: timestamp,
  updated_at: timestamp
}
```

#### Location (Bin)
```
{
  id: UUID,
  warehouse_id: UUID,
  zone: string (e.g., "A", "B1", "Dock"),
  aisle: string,
  level: string,
  position: string,
  address: string (e.g., "A-01-01-01"),
  location_type: "pick" | "storage" | "dock" | "qc",
  status: "active" | "blocked" | "decommissioned",
  cube_capacity: float (in cubic units),
  weight_capacity: float (in lbs),
  temperature_zone: "ambient" | "cool" | "frozen",
  created_at: timestamp,
  updated_at: timestamp
}
```

#### InventoryBatch (Lot)
```
{
  id: UUID,
  warehouse_id: UUID,
  sku_id: UUID,
  location_id: UUID,
  batch_number: string,
  serial_numbers: [string],
  quantity_on_hand: integer,
  quantity_reserved: integer,
  quantity_available: integer,
  cost_per_unit: float,
  received_date: date,
  expiration_date: date,
  status: "active" | "hold" | "damaged" | "quarantine",
  hold_reason: string,
  created_at: timestamp,
  updated_at: timestamp,
  audit_log: [{ action, user, timestamp, qty_before, qty_after }]
}
```

#### Order
```
{
  id: UUID,
  warehouse_id: UUID,
  order_number: string (unique within warehouse),
  status: "received" | "picking" | "packed" | "shipped" | "cancelled",
  order_date: timestamp,
  required_date: date,
  customer: { name, address, phone, email },
  total_lines: integer,
  total_units: integer,
  created_at: timestamp,
  updated_at: timestamp
}
```

#### OrderLine
```
{
  id: UUID,
  order_id: UUID,
  sku_id: UUID,
  quantity_ordered: integer,
  quantity_picked: integer,
  quantity_packed: integer,
  status: "pending" | "picking" | "picked" | "packed" | "short",
  allocated_batch_id: UUID,
  created_at: timestamp,
  updated_at: timestamp
}
```

#### Task (Pick, Putaway, Count)
```
{
  id: UUID,
  warehouse_id: UUID,
  task_type: "pick" | "putaway" | "count" | "recount",
  status: "assigned" | "in_progress" | "completed" | "on_hold" | "cancelled",
  assigned_user_id: UUID,
  source_location_id: UUID,
  dest_location_id: UUID,
  sku_id: UUID,
  batch_id: UUID,
  quantity: integer,
  priority: integer (0–100),
  created_at: timestamp,
  assigned_at: timestamp,
  completed_at: timestamp,
  audit_log: [{ action, user, timestamp }]
}
```

---

## Integration Points

### API Design Principles
- RESTful design with standard HTTP verbs
- GraphQL optional for complex queries
- Webhook events for real-time updates
- Rate limiting: 1000 requests/minute per API key
- Pagination: cursor-based for large datasets
- Versioning: API v1, v2, etc.

### REST API Endpoints (Phase 1)

#### Inventory API
```
GET    /api/v1/warehouses/{warehouse_id}/inventory
GET    /api/v1/warehouses/{warehouse_id}/inventory/{sku_id}
POST   /api/v1/warehouses/{warehouse_id}/inventory/adjust
GET    /api/v1/warehouses/{warehouse_id}/inventory/audit-log
```

#### Order API
```
POST   /api/v1/warehouses/{warehouse_id}/orders
GET    /api/v1/warehouses/{warehouse_id}/orders
GET    /api/v1/warehouses/{warehouse_id}/orders/{order_id}
PUT    /api/v1/warehouses/{warehouse_id}/orders/{order_id}
GET    /api/v1/warehouses/{warehouse_id}/orders/{order_id}/lines
```

#### Task API
```
GET    /api/v1/warehouses/{warehouse_id}/tasks
POST   /api/v1/warehouses/{warehouse_id}/tasks
GET    /api/v1/warehouses/{warehouse_id}/tasks/{task_id}
PUT    /api/v1/warehouses/{warehouse_id}/tasks/{task_id}
POST   /api/v1/warehouses/{warehouse_id}/tasks/{task_id}/complete
```

#### Receiving API
```
POST   /api/v1/warehouses/{warehouse_id}/purchase-orders
GET    /api/v1/warehouses/{warehouse_id}/purchase-orders
POST   /api/v1/warehouses/{warehouse_id}/goods-receipts
GET    /api/v1/warehouses/{warehouse_id}/goods-receipts
```

### Webhook Events
```
order.created
order.status_updated
inventory.adjusted
task.assigned
task.completed
inventory_batch.low_stock
shipment.ready
```

### Third-Party Integrations
- **Shopify:** OAuth, REST API, webhooks
- **WooCommerce:** REST API, polling
- **AWS S3:** Document/photo storage
- **SendGrid/Mailgun:** Email notifications
- **Slack/Teams:** Alert notifications

---

## Security & Compliance

### Authentication & Authorization
- Multi-tenant isolation (row-level security)
- OAuth 2.0 for API access + API key for service-to-service
- Role-based access control (RBAC):
  - Admin: all actions
  - Warehouse Manager: full warehouse visibility + user management
  - Picker: only assigned tasks + time-clocked work
  - Integrator: API-only, restricted scopes
- Audit logging: all user actions logged with timestamp, IP, user

### Data Security
- Encryption at rest: AES-256
- Encryption in transit: TLS 1.3
- PII masking in logs (credit cards, SSNs)
- Data backup: daily snapshots, 30-day retention
- Data deletion: GDPR-compliant, 30-day grace period

### Compliance
- GDPR: data portability, right to be forgotten
- SOC 2 Type II (target for Month 6)
- HIPAA: optional module for healthcare warehouses
- Inventory audit trail (immutable for financial reporting)

---

## Performance & Scalability

### Performance Targets (Phase 1)
| Operation | Target | Notes |
|-----------|--------|-------|
| Inventory lookup | < 500ms | For 100K SKUs |
| Order creation | < 2s | Including validation |
| Task assignment | < 2s | For 100+ tasks |
| Pick scan validation | < 1s | Barcode lookup + inventory check |
| Dashboard load | < 5s | With 50 concurrent users |
| Report generation | < 10s | For 1 month of data |
| Mobile sync | < 5s | 500 transaction queue |

### Scalability Targets
- **Concurrent users:** 1000+ (dashboard, mobile, API)
- **Concurrent pickers:** 100+
- **Transactions per second:** 1000+ (orders, picks, adjustments)
- **SKUs per warehouse:** 100K+
- **Locations per warehouse:** 50K+
- **Orders per day:** 10K+

### Architecture for Scale
- Microservices: inventory, orders, tasks, reporting
- Message queue (RabbitMQ, Kafka) for async tasks
- Caching layer (Redis) for real-time metrics
- Database sharding by warehouse_id for multi-tenancy
- CDN for static assets

---

## UI/UX Guidelines

### Design System
- **Color palette:** Blue (#0066CC) for primary, gray (#f5f5f5) for backgrounds
- **Typography:** Roboto for sans-serif, monospace for codes/barcodes
- **Spacing:** 8px grid system
- **Icons:** Material Design Icons

### Mobile App Patterns
- Bottom tab navigation: picking, putaway, counting, profile
- Large buttons: 48px minimum
- Minimal form fields: < 3 per screen
- Progress indication: visual progress bar for task completion
- Voice + visual feedback for scans

### Dashboard Patterns
- Card-based layout with KPI widgets
- Real-time refresh badges ("updated 2 minutes ago")
- Drill-down from dashboard to detail views
- Heatmaps for zone activity visualization
- Customizable widgets: save favorite views per user

### Accessibility (WCAG 2.1 AA)
- Color contrast ratio > 4.5:1
- Keyboard navigation support
- Screen reader compatible
- Touch targets > 44px (mobile)

---

## Success Metrics & Acceptance Criteria

### Product Metrics
| Metric | Target | Measurement |
|--------|--------|-------------|
| Implementation time | < 30 days | From order to production |
| Picking accuracy | 99.8%+ | Errors per 1000 items |
| Picking throughput | 50+ units/hour | With mobile app |
| Inventory accuracy | 99.5%+ | Post-cycle-count |
| Dashboard availability | 99.9%+ | Monthly uptime |
| API availability | 99.95%+ | Per SLA |
| Mobile app crashes | < 1% | Per 1000 sessions |

### Business Metrics
| Metric | Target | Measurement |
|--------|--------|-------------|
| Customer onboarding NPS | 8+ | Post-implementation survey |
| NRR (Net Revenue Retention) | > 120% | Annual |
| Time to value | < 7 days | Go-live date |
| Feature adoption (mobile) | 90%+ | % of pickers using app |
| Support ticket volume | < 5 per 100 users/month | Post-go-live |

### User Acceptance Criteria

**Warehouse Manager:**
- Can view real-time inventory in < 5 seconds
- Can identify variance within < 2 minutes
- Can configure pick workflow without IT support

**Picker:**
- Can complete 50+ picks per hour with app
- Mobile app works offline for 2+ hours
- Picking accuracy > 99%

**Integrator:**
- Can sync Shopify orders with 99%+ success rate
- API documentation is complete and examples work
- Webhook retry logic is transparent

---

## Dependencies & Constraints

### Technical Dependencies
- **Cloud provider:** AWS (preferred), Azure, or GCP
- **Database:** PostgreSQL 14+ (multi-tenancy via schema)
- **Message queue:** RabbitMQ or Apache Kafka
- **Cache:** Redis 6+
- **Frontend:** React 18+ or Vue 3+
- **Mobile:** React Native or Flutter
- **Infrastructure:** Kubernetes for orchestration (optional Phase 1)

### External Dependencies
- Shopify API (order sync, inventory updates)
- WooCommerce REST API v3+ (if using WooCommerce)
- AWS S3 (photo/document storage)
- SendGrid/Mailgun (email)
- Slack/Teams webhooks (alerts)

### Constraints
- Phase 1 supports single warehouse only (multi-warehouse Phase 2)
- Mobile app iOS 13+ / Android 10+ minimum
- API rate limit: 1000 req/min per customer
- Free tier limited to 500 SKUs, 1 warehouse
- Dashboard limited to 30 days of historical data on free tier

---

## Appendix A: Glossary

| Term | Definition |
|------|-----------|
| SKU | Stock Keeping Unit; unique product identifier |
| Batch/Lot | Group of identical items with shared characteristics (expiration, serial) |
| Location/Bin | Physical storage address in warehouse (e.g., A-01-01-01) |
| Putaway | Task to move received goods to storage location |
| Pick | Task to select item for order fulfillment |
| Wave | Group of orders processed together for efficiency |
| Cluster | Sub-group of orders within a wave, picked in one route |
| GRN | Goods Receipt Note; formal receipt of goods |
| Variance | Difference between physical count and system inventory |
| FIFO | First In, First Out; valuation/selection method |
| Cube | Volume capacity of bin/location |
| UOM | Unit of Measure (unit, case, pallet, etc.) |

---

## Appendix B: Use Case Walkthroughs

### Use Case 1: Order Fulfillment (End-to-End)

1. **Order received** (API from Shopify)
   - System creates Order with OrderLines
   - Inventory is reserved from available batches
   
2. **Pick assignment**
   - System creates Pick tasks based on batch/location
   - Tasks assigned to available pickers
   - Mobile app notifies pickers
   
3. **Pick execution**
   - Picker scans barcode, system validates SKU and location
   - Picker confirms quantity
   - System updates InventoryBatch (quantity_reserved → quantity_picked)
   - Task marked complete
   
4. **Pack & ship** (Phase 2)
   - Order marked as picked, ready for packing
   - Packed order shipped

### Use Case 2: Cycle Count Variance

1. **Cycle count initiated**
   - Manager creates count task for Zone A
   - System selects random locations in Zone A
   - Mobile app generates count tasks for assigned counter

2. **Count execution**
   - Counter scans location barcode
   - Counter inputs physical quantity
   - System compares to on-hand qty

3. **Variance detection**
   - Mismatch > 1 unit OR > 5% triggers variance flag
   - System creates adjustment batch for approval
   - Manager reviews variance, approves adjustment

4. **Audit trail**
   - All counts, adjustments logged with user, time, reason
   - Historical variance trends calculated

---

## Appendix C: Deployment & Configuration

### Warehouse Setup Checklist
- [ ] Warehouse location mapped (coordinates)
- [ ] Location hierarchy created (zones, aisles, levels)
- [ ] SKU master data imported (product catalog)
- [ ] E-commerce connector configured (Shopify/WooCommerce)
- [ ] Picking workflow configured (single vs. batch)
- [ ] Bin selection rules configured
- [ ] User roles created, staff assigned
- [ ] Mobile app distributed to pickers
- [ ] Training completed (managers, pickers, admins)
- [ ] Test orders processed end-to-end
- [ ] Go-live approved

---

**END OF DETAILED PRD**

---

**Next Steps:**
- Stakeholder review and sign-off (Week 1)
- Design review (Week 2)
- Development sprint planning (Week 3)
- Phase 1 development begins (Week 4)
