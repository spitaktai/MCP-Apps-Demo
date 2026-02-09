# Use Node.js 20 as the base image
FROM node:20-slim

# Install pnpm
RUN npm install -g pnpm@10.29.2

# Set working directory
WORKDIR /app

# Copy dependency files
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./

# Install dependencies
RUN pnpm install --frozen-lockfile

# Copy source files
COPY . .

# Build the MCP app
RUN pnpm build

# Allow statements and log messages to immediately appear in the logs
ENV PYTHONUNBUFFERED=1

# Expose port (Cloud Run sets PORT environment variable)
ENV PORT=8080
EXPOSE 8080

# Run the server using tsx
CMD ["npx", "tsx", "server.ts"]
