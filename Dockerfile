# Multi-platform Dockerfile for React application
# Supports: linux/amd64, linux/arm64, linux/arm/v7, windows/amd64

# Stage 1: Build stage
FROM node:16-alpine AS builder

# Set working directory
WORKDIR /app

# Copy package files
COPY package.json yarn.lock* package-lock.json* ./

# Install dependencies
# Use yarn if yarn.lock exists, otherwise use npm
RUN if [ -f yarn.lock ]; then \
      yarn install --frozen-lockfile --network-timeout 100000; \
    else \
      npm ci --legacy-peer-deps; \
    fi

# Copy all source files
COPY . .

# Build the application
RUN if [ -f yarn.lock ]; then \
      yarn build; \
    else \
      npm run build; \
    fi

# Stage 2: Production stage with nginx
FROM nginx:alpine AS production

# Copy custom nginx config (optional)
# COPY nginx.conf /etc/nginx/conf.d/default.conf

# Copy built files from builder stage
COPY --from=builder /app/build /usr/share/nginx/html

# Expose port 80
EXPOSE 80

# Add healthcheck
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget --quiet --tries=1 --spider http://localhost:80/ || exit 1

# Start nginx
CMD ["nginx", "-g", "daemon off;"]
