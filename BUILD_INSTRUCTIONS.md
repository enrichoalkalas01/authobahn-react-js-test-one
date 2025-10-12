# Docker Build Instructions

Panduan lengkap untuk build dan run aplikasi React dengan Docker di berbagai platform.

## Prerequisites

- Docker Desktop (Windows/Mac) atau Docker Engine (Linux)
- Docker Buildx (untuk multi-platform builds)

## Quick Start

### 1. Build Image (Single Platform)

```bash
# Build untuk platform saat ini
docker build -t react-app:latest .
```

### 2. Run Container

```bash
# Run production mode
docker run -d -p 3000:80 --name react-app react-app:latest

# Akses aplikasi di: http://localhost:3000
```

### 3. Using Docker Compose

```bash
# Production mode
docker-compose up -d

# Development mode (dengan hot-reload)
docker-compose --profile dev up -d
```

## Multi-Platform Build

### Setup Buildx (one-time setup)

```bash
# Create dan gunakan builder baru
docker buildx create --name multiplatform-builder --use

# Bootstrap builder
docker buildx inspect --bootstrap
```

### Build untuk Multiple Platforms

```bash
# Build untuk Linux AMD64, ARM64, dan ARM v7
docker buildx build \
  --platform linux/amd64,linux/arm64,linux/arm/v7 \
  -t yourusername/react-app:latest \
  --push \
  .

# Build dan load untuk platform lokal
docker buildx build \
  --platform linux/amd64 \
  -t react-app:latest \
  --load \
  .
```

### Build untuk Windows

```bash
# Build untuk Windows AMD64 (requires Windows containers mode)
docker buildx build \
  --platform windows/amd64 \
  -t react-app:windows-latest \
  .
```

## Platform-Specific Commands

### Linux/Mac

```bash
# Build
docker build -t react-app:latest .

# Run
docker run -d -p 3000:80 --name react-app react-app:latest

# View logs
docker logs -f react-app

# Stop
docker stop react-app

# Remove
docker rm react-app
```

### Windows (PowerShell)

```powershell
# Build
docker build -t react-app:latest .

# Run
docker run -d -p 3000:80 --name react-app react-app:latest

# View logs
docker logs -f react-app

# Stop
docker stop react-app

# Remove
docker rm react-app
```

### Raspberry Pi (ARM)

```bash
# Build untuk ARM
docker buildx build \
  --platform linux/arm64 \
  -t react-app:arm64 \
  --load \
  .

# Run
docker run -d -p 3000:80 --name react-app react-app:arm64
```

## Development Mode

### Using Dockerfile.dev

```bash
# Build development image
docker build -f Dockerfile.dev -t react-app-dev:latest .

# Run with volume mounting for hot-reload
docker run -d \
  -p 3001:3000 \
  -v $(pwd)/src:/app/src \
  -v $(pwd)/public:/app/public \
  --name react-app-dev \
  react-app-dev:latest
```

### Using Docker Compose

```bash
# Start development mode
docker-compose --profile dev up -d

# View logs
docker-compose logs -f react-app-dev

# Stop
docker-compose --profile dev down
```

## Advanced Usage

### Custom Nginx Configuration

Uncomment baris berikut di Dockerfile:

```dockerfile
COPY nginx.conf /etc/nginx/conf.d/default.conf
```

### Environment Variables

```bash
# Pass environment variables
docker run -d \
  -p 3000:80 \
  -e NODE_ENV=production \
  --name react-app \
  react-app:latest
```

### Health Check

```bash
# Check container health
docker inspect --format='{{.State.Health.Status}}' react-app

# View health check logs
docker inspect --format='{{json .State.Health}}' react-app
```

### Build with BuildKit

```bash
# Enable BuildKit for faster builds
DOCKER_BUILDKIT=1 docker build -t react-app:latest .
```

## Push to Registry

### Docker Hub

```bash
# Login
docker login

# Tag image
docker tag react-app:latest yourusername/react-app:latest

# Push
docker push yourusername/react-app:latest
```

### GitHub Container Registry

```bash
# Login
echo $GITHUB_TOKEN | docker login ghcr.io -u USERNAME --password-stdin

# Tag
docker tag react-app:latest ghcr.io/username/react-app:latest

# Push
docker push ghcr.io/username/react-app:latest
```

## Troubleshooting

### Clear Build Cache

```bash
# Remove all build cache
docker builder prune -a

# Remove specific builder cache
docker buildx prune
```

### Check Platform

```bash
# Check current platform
docker info | grep "OS/Arch"

# Check image platform
docker image inspect react-app:latest | grep Architecture
```

### Debug Build

```bash
# Build with verbose output
docker build --progress=plain -t react-app:latest .

# Build without cache
docker build --no-cache -t react-app:latest .
```

## File Structure

```
.
├── Dockerfile              # Production multi-platform Dockerfile
├── Dockerfile.dev          # Development Dockerfile
├── docker-compose.yml      # Docker Compose configuration
├── .dockerignore           # Files to exclude from build
├── nginx.conf              # Nginx configuration
└── BUILD_INSTRUCTIONS.md   # This file
```

## Notes

- Production image menggunakan Nginx untuk serve static files
- Development image menggunakan React development server
- Multi-platform builds memerlukan Docker Buildx
- Windows containers memerlukan Windows mode di Docker Desktop
- ARM builds dapat berjalan di Raspberry Pi dan Apple Silicon (M1/M2)
