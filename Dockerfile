# Node.js Docker Production Build
# Optimized multi-stage build for Node.js applications
# Supports npm, yarn, and pnpm package managers

# Build stage
FROM node:20-alpine AS builder

# Set working directory
WORKDIR /app

# Install build dependencies for native modules
RUN apk add --no-cache python3 make g++ libc6-compat

# Copy package manager files
COPY package*.json yarn.lock* pnpm-lock.yaml* ./

# Install dependencies based on available lock file
RUN \
  if [ -f pnpm-lock.yaml ]; then \
    npm install -g pnpm && \
    pnpm install --frozen-lockfile --prod=false; \
  elif [ -f yarn.lock ]; then \
    yarn install --frozen-lockfile; \
  else \
    npm ci --include=dev; \
  fi

# Copy source code
COPY . .

# Build the application
RUN \
  if [ -f pnpm-lock.yaml ]; then \
    pnpm run build; \
  elif [ -f yarn.lock ]; then \
    yarn build; \
  else \
    npm run build; \
  fi

# Production stage
FROM node:20-alpine AS production

# Install security updates and create non-root user
RUN apk update && apk upgrade && \
    apk add --no-cache dumb-init && \
    addgroup -g 1001 -S nodejs && \
    adduser -S nodeuser -u 1001

# Set working directory
WORKDIR /app

# Copy package manager files
COPY package*.json yarn.lock* pnpm-lock.yaml* ./

# Install production dependencies only
RUN \
  if [ -f pnpm-lock.yaml ]; then \
    npm install -g pnpm && \
    pnpm install --frozen-lockfile --prod; \
  elif [ -f yarn.lock ]; then \
    yarn install --frozen-lockfile --production; \
  else \
    npm ci --only=production && npm cache clean --force; \
  fi

# Copy built application from builder stage
COPY --from=builder /app/dist ./dist

# Copy any additional runtime files if needed
COPY --from=builder /app/public ./public* || true
COPY --from=builder /app/scripts ./scripts* || true

# Create necessary directories and set permissions
RUN mkdir -p /app/logs /app/tmp && \
    chown -R nodeuser:nodejs /app && \
    chmod -R 755 /app

# Switch to non-root user
USER nodeuser

# Expose the application port
EXPOSE 3000

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD node -e "const http = require('http'); \
              const options = { hostname: 'localhost', port: 3000, path: '/health', timeout: 2000 }; \
              const req = http.request(options, (res) => { \
                process.exit(res.statusCode === 200 ? 0 : 1); \
              }); \
              req.on('error', () => process.exit(1)); \
              req.end();"

# Set environment variables
ENV NODE_ENV=production
ENV PORT=3000

# Use dumb-init to handle signals properly
ENTRYPOINT ["dumb-init", "--"]

# Start the application
CMD ["node", "dist/index.js"]