#!/usr/bin/env bash
set -euo pipefail

# Run from repo root
cd "$(dirname "$0")/.."

# Create directories
mkdir -p services/inventory services/order services/task web mobile

# Root package.json with workspaces
cat > package.json <<'JSON'
{
  "name": "ai_wms",
  "version": "0.1.0",
  "private": true,
  "workspaces": ["services/*", "web", "mobile"],
  "scripts": {
    "bootstrap": "npm ci",
    "start:dev": "echo \"Run individual service dev scripts from package.json\""
  }
}
JSON

# Create simple services with package.json and minimal src
for svc in services/inventory services/order services/task; do
  svcname=$(basename "$svc")
  mkdir -p "$svc/src"
  cat > "$svc/package.json" <<JSON
{
  "name": "@ai_wms/$svcname",
  "version": "0.1.0",
  "private": true,
  "main": "src/index.js",
  "scripts": {
    "dev": "node src/index.js",
    "start": "node src/index.js",
    "test": "echo \"No tests yet for $svcname\""
  }
}
JSON
  cat > "$svc/src/index.js" <<JS
// Minimal ${svcname} service placeholder
console.log('Starting service: ${svcname}');
JS
  # Minimal Dockerfile
  cat > "$svc/Dockerfile" <<DOCKER
FROM node:18-alpine
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production || true
COPY . .
CMD ["node","src/index.js"]
DOCKER
  # README
  cat > "$svc/README.md" <<MD
# ${svcname} service

This is a scaffold for the ${svcname} service.

Dev:

```bash
npm run dev
```

MD
done

# Web placeholder (minimal React app structure)
mkdir -p web/src
cat > web/package.json <<JSON
{
  "name": "web",
  "version": "0.1.0",
  "private": true,
  "scripts": {
    "dev": "echo \"Run your frontend dev server (e.g., Vite)\"",
    "build": "echo \"Build step placeholder\""
  }
}
JSON
cat > web/src/index.html <<HTML
<!doctype html>
<html>
  <head><meta charset="utf-8"><title>AI WMS - Web</title></head>
  <body>
    <div id="root">AI WMS Web placeholder</div>
  </body>
</html>
HTML
cat > web/src/main.jsx <<JS
console.log('AI WMS Web placeholder');
JS
cat > web/README.md <<MD
# Web (frontend)

This is a placeholder for the web dashboard. Use Vite/Next.js to scaffold a full app.

Commands:

```bash
cd web
npm run dev
```
MD

# Mobile placeholder (README)
mkdir -p mobile
cat > mobile/package.json <<JSON
{
  "name": "mobile",
  "version": "0.1.0",
  "private": true,
  "scripts": {
    "start": "echo \"Use React Native CLI or Expo to bootstrap the mobile app\""
  }
}
JSON
cat > mobile/README.md <<MD
# Mobile

This is a placeholder for the mobile app. Recommended: React Native + TypeScript.

To bootstrap a new RN app (example using Expo):

```bash
cd mobile
npx create-expo-app .
```

MD

# Create docker-compose.yml for local infra
cat > docker-compose.yml <<YML
version: '3.8'
services:
  postgres:
    image: postgres:14-alpine
    environment:
      POSTGRES_USER: aiwms
      POSTGRES_PASSWORD: aiwms
      POSTGRES_DB: aiwms
    ports:
      - "5432:5432"
    volumes:
      - pgdata:/var/lib/postgresql/data
  redis:
    image: redis:7-alpine
    ports:
      - "6379:6379"
  rabbitmq:
    image: rabbitmq:3-management
    environment:
      RABBITMQ_DEFAULT_USER: guest
      RABBITMQ_DEFAULT_PASS: guest
    ports:
      - "5672:5672"
      - "15672:15672"
volumes:
  pgdata:
YML

# Create top-level README
cat > README.md <<MD
# AI WMS (scaffold)

This repo is scaffolded with basic monorepo workspaces and a local infra stack.

Services:
- services/inventory
- services/order
- services/task
- web
- mobile

Local infra (docker-compose): Postgres, Redis, RabbitMQ

Quickstart:

```bash
# Start local infra
docker-compose up -d

# Start a service (example)
cd services/inventory
npm run dev
```

MD

echo "Scaffold complete"
