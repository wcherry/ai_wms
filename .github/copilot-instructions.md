<!-- .github/copilot-instructions.md -->
# Copilot / AI Agent Instructions — ai_wms

Purpose: Help AI coding agents be immediately productive in this repository by summarizing the architecture, developer touchpoints, naming conventions, and where to look for authoritative information.

- **Authoritative specs:** Inspect `specs/detailed_prd.md` and `specs/architecture.md` first — they contain the product requirements, data model, C4 diagrams (Mermaid), API shape, and integration patterns.

- **Big picture (single-line):** This is a cloud-native SaaS WMS (microservices + event-driven patterns) with core domains: Inventory, Orders, Tasks, Receiving, Integration, Reporting, and Configuration/Rules.

- **Key files to read immediately:**
  - `specs/architecture.md` — system context, containers, component diagrams, message flows, and deployment layout (Mermaid diagrams).
  - `specs/detailed_prd.md` — feature requirements, entity definitions (SKU, InventoryBatch, Order, OrderLine, Task), acceptance criteria, and API endpoint examples.

- **Service & code layout (expected):** Look for folders like `services/inventory`, `services/order`, `services/task`, `services/receiving`, `services/integration`, `web/`, and `mobile/`. If they don't exist yet, create them following the patterns in `specs/` (one service per domain).

- **Naming & conventions (follow these):**
  - Service names: `inventory`, `order`, `task`, `receiving`, `integration`, `reporting`, `config`.
  - REST endpoints follow `/api/v1/warehouses/{warehouse_id}/...` as shown in the PRD.
  - Events published to message queue use dot-separated names (e.g., `order.created`, `task.completed`, `inventory.adjusted`).
  - Core DB tables suggested: `sku`, `inventory_batch`, `location`, `order`, `order_line`, `task`, `audit_log`.

- **Integration patterns to preserve:**
  - Webhooks for e-commerce (Shopify) and polling adapters for WooCommerce (per PRD).
  - Synchronous API paths for critical validations (inventory reserve on pick), asynchronous messaging for notifications/reporting.

- **Developer workflows & checks (what to run / look for):**
  - If a `package.json` exists in a service: `npm ci` then `npm run test` and `npm run dev` (or `yarn` equivalents).
  - If Dockerfiles present: prefer `docker build` + `docker-compose up` or the repo's `Makefile`/`dev` scripts. Search for `docker-compose.yaml`, `Makefile`, or `.github/workflows/*.yml`.
  - Look for CI workflow files in `.github/workflows/` for test/lint commands to mirror locally.

- **Logging, monitoring, and observability:**
  - Services should emit structured JSON logs and produce Prometheus metrics (see `specs/architecture.md`). Keep logs backward-compatible to the architecture doc's observability stack.

- **Testing & acceptance:**
  - Unit tests: place alongside service code. Follow the acceptance criteria in `specs/detailed_prd.md` when creating integration tests (e.g., inventory lookup latency, picking accuracy scenarios).
  - Integration tests: simulate events (e.g., `order.created` → inventory reserve → task creation) using the message queue adapter or HTTP mocks.

- **Code changes & PR style for AI-generated patches:**
  - Keep service boundaries small. Change only within the domain unless cross-cutting change is necessary.
  - Use small, focused commits with message format: `service(scope): brief description` (e.g., `inventory(api): add SKU search endpoint`).
  - Add or update tests for any behavioral change. Mention relevant PRD acceptance criteria in the PR description.

- **When you can't find code to modify:**
  - If repository contains only `specs/` (as now), propose a scaffold: `services/` for each domain with `package.json`, a small `src/` server, Dockerfile, and basic tests. Attach the scaffold as a PR and include a one-paragraph rationale referencing the PRD.

- **Search patterns for quick discovery:**
  - Look for `package.json`, `pyproject.toml`, `Dockerfile`, `k8s/`, `charts/`, `.github/workflows/` to infer tooling.
  - Grep for event names: `order.created|task.completed|inventory.adjusted` to find integration points.
  - Grep for API path fragments: `/api/v1/warehouses` to locate route implementations.

- **Examples (from this repo's specs):**
  - To add an inventory lookup endpoint, implement `GET /api/v1/warehouses/{warehouse_id}/inventory` in `services/inventory/src/controllers/inventory.js` and use `sku`, `inventory_batch`, and `location` tables described in `specs/detailed_prd.md`.
  - To integrate Shopify: implement a webhook receiver at `POST /webhooks/shopify` in `services/integration` and map external orders to internal `order` entities per `specs/architecture.md`.

- **If unsure, ask these targeted questions to the user:**
  1. Do you want code scaffolds for the microservices now, or only docs and diagrams?  
  2. Which language should services use by default (Node.js/TypeScript or Python)?  
  3. Which CI runner and cloud provider do you prefer for the first prototype (GitHub Actions + AWS recommended)?

Keep instructions concise. When making changes, reference lines or sections in `specs/detailed_prd.md` or `specs/architecture.md` to justify implementation choices.

---
<!-- End of copilot-instructions.md -->