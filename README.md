# MCP Apps Demo

A demonstration of Model Context Protocol (MCP) Apps with a simple time retrieval application.

## Overview

This project showcases how to build an MCP App that communicates with an MCP server. The app provides a UI to fetch and display the current server time using the MCP protocol.

## Features

- **MCP Server**: Exposes a `get-time` tool via HTTP
- **MCP App UI**: Interactive web interface to call the time tool
- **Resource Management**: Serves bundled HTML as an MCP resource

## Prerequisites

- Node.js (v18 or higher)
- pnpm

## Installation

```bash
pnpm install
```

## Usage

### Build the App

```bash
pnpm build
```

This bundles `mcp-app.html` and `src/mcp-app.ts` into the `dist/` directory.

### Run the Server

```bash
pnpm serve
```

The server will start on `http://localhost:3001/mcp`.

## Project Structure

```
.
├── src/
│   └── mcp-app.ts          # MCP App client code
├── mcp-app.html            # App HTML template
├── server.ts               # MCP server implementation
├── vite.config.ts          # Vite build configuration
└── package.json            # Project dependencies
```

## How It Works

1. The **MCP Server** (`server.ts`) registers:
   - A `get-time` tool that returns the current server time
   - A resource that serves the bundled HTML app

2. The **MCP App** (`src/mcp-app.ts`):
   - Connects to the MCP host
   - Receives initial tool results
   - Allows users to click a button to fetch the time

3. The **Build Process** uses Vite to bundle the HTML and TypeScript into a single file in `dist/`.

## Deploy to Google Cloud Run

This MCP server can be deployed to Google Cloud Run using the provided Dockerfile.

### Prerequisites for Cloud Run

- Google Cloud account with billing enabled
- [gcloud CLI](https://cloud.google.com/sdk/docs/install) installed and configured
- Docker (for local testing)

### Deployment Steps

1. **Set your Google Cloud project**:

```bash
gcloud config set project YOUR_PROJECT_ID
```

2. **Create an Artifact Registry repository** (first time only):

```bash
gcloud artifacts repositories create mcp-servers \
  --repository-format=docker \
  --location=us-central1 \
  --description="MCP server container images"
```

3. **Build and push the container image to Artifact Registry**:

```bash
gcloud builds submit --region=us-central1 \
  --tag us-central1-docker.pkg.dev/YOUR_PROJECT_ID/mcp-servers/mcp-app:latest
```

4. **Deploy to Cloud Run**:

```bash
gcloud run deploy mcp-app-server \
  --image us-central1-docker.pkg.dev/YOUR_PROJECT_ID/mcp-servers/mcp-app:latest \
  --region=us-central1 \
  --platform=managed \
  --allow-unauthenticated
```

For authenticated deployments (recommended for production), use `--no-allow-unauthenticated` instead and set up [Cloud Run Invoker IAM permissions](https://cloud.google.com/run/docs/securing/managing-access).

5. **Get your service URL**:

After deployment, Cloud Run will provide a service URL like:
```
https://mcp-app-server-xxxxx-uc.a.run.app
```

Access your MCP server at: `https://mcp-app-server-xxxxx-uc.a.run.app/mcp`

### Authenticate MCP Clients (for private deployments)

If you deployed with `--no-allow-unauthenticated`, MCP clients must authenticate:

1. Grant Cloud Run Invoker role to your service account:

```bash
gcloud run services add-iam-policy-binding mcp-app-server \
  --region=us-central1 \
  --member="user:YOUR_EMAIL@example.com" \
  --role="roles/run.invoker"
```

2. Use the Cloud Run proxy for local testing:

```bash
gcloud run services proxy mcp-app-server --region=us-central1
```

This creates an authenticated tunnel to `http://127.0.0.1:8080/mcp`.

### Environment Variables

The server automatically uses:
- `PORT`: Set by Cloud Run (defaults to 8080)
- `NODE_ENV=production`: Binds to `0.0.0.0` for Cloud Run compatibility
