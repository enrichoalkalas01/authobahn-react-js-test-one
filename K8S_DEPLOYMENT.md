# Kubernetes Deployment Guide

Panduan lengkap untuk deploy aplikasi React Authobahn ke Kubernetes cluster.

## Prerequisites

- Kubernetes cluster yang sudah running
- `kubectl` configured dan terkoneksi ke cluster
- Docker image sudah di-push ke registry (Harbor)
- Image pull secret sudah dikonfigurasi (harbor-secret)

## File Kubernetes

1. **k8s-deployment.yml** - Simple deployment (single node, ARM64)
2. **k8s-deployment-multi-platform.yml** - Advanced deployment dengan HPA dan Ingress

## Quick Start

### 1. Build dan Push Docker Image

```bash
# Build untuk ARM64 (untuk node aml-s9xx-box)
docker buildx build \
  --platform linux/arm64 \
  -t 192.168.20.21/other/authobahn-app:arm64 \
  --push \
  .

# Build untuk multi-platform
docker buildx build \
  --platform linux/amd64,linux/arm64 \
  -t 192.168.20.21/other/authobahn-app:latest \
  --push \
  .
```

### 2. Create Image Pull Secret (jika belum ada)

```bash
kubectl create secret docker-registry harbor-secret \
  --docker-server=192.168.20.21 \
  --docker-username=admin \
  --docker-password=your-password \
  --docker-email=your-email@example.com
```

### 3. Deploy ke Kubernetes

#### Simple Deployment:

```bash
# Apply deployment
kubectl apply -f k8s-deployment.yml

# Check deployment status
kubectl get deployments
kubectl get pods
kubectl get services

# Check logs
kubectl logs -f deployment/authobahn-app
```

#### Advanced Deployment:

```bash
# Apply advanced deployment
kubectl apply -f k8s-deployment-multi-platform.yml

# Check all resources
kubectl get all -l app=authobahn-app

# Check HPA
kubectl get hpa
```

## Accessing the Application

### Via NodePort:

```bash
# Get node IP
kubectl get nodes -o wide

# Access application
# http://<NODE_IP>:30186
```

### Via Ingress (jika configured):

```bash
# Check ingress
kubectl get ingress

# Access via domain
# http://authobahn.local
```

## Management Commands

### View Resources

```bash
# Get all resources for authobahn-app
kubectl get all -l app=authobahn-app

# Get detailed deployment info
kubectl describe deployment authobahn-app

# Get pod details
kubectl describe pod <pod-name>

# View logs
kubectl logs -f deployment/authobahn-app

# View logs dari container tertentu
kubectl logs -f <pod-name> -c authobahn-app
```

### Scale Deployment

```bash
# Manual scaling
kubectl scale deployment authobahn-app --replicas=3

# Check scaling
kubectl get pods -l app=authobahn-app
```

### Update Deployment

```bash
# Update image
kubectl set image deployment/authobahn-app \
  authobahn-app=192.168.20.21/other/authobahn-app:v2

# Check rollout status
kubectl rollout status deployment/authobahn-app

# View rollout history
kubectl rollout history deployment/authobahn-app
```

### Rollback Deployment

```bash
# Rollback ke revision sebelumnya
kubectl rollout undo deployment/authobahn-app

# Rollback ke revision tertentu
kubectl rollout undo deployment/authobahn-app --to-revision=2
```

### Restart Deployment

```bash
# Restart all pods
kubectl rollout restart deployment/authobahn-app
```

### Delete Resources

```bash
# Delete deployment dan service
kubectl delete -f k8s-deployment.yml

# Delete specific resource
kubectl delete deployment authobahn-app
kubectl delete service authobahn-app-service

# Delete all resources with label
kubectl delete all -l app=authobahn-app
```

## Troubleshooting

### Check Pod Status

```bash
# Get pod status
kubectl get pods -l app=authobahn-app

# Get detailed pod info
kubectl describe pod <pod-name>

# Check events
kubectl get events --sort-by='.lastTimestamp'
```

### Debug Pod Issues

```bash
# View logs
kubectl logs <pod-name>
kubectl logs <pod-name> --previous  # logs dari container sebelumnya

# Execute command dalam pod
kubectl exec -it <pod-name> -- sh

# Port forward untuk testing
kubectl port-forward deployment/authobahn-app 8080:80
# Access: http://localhost:8080
```

### Check Image Pull Issues

```bash
# Check if secret exists
kubectl get secret harbor-secret

# Describe secret
kubectl describe secret harbor-secret

# Check pod events untuk image pull errors
kubectl describe pod <pod-name> | grep -A 10 Events
```

### Check Network Issues

```bash
# Check service
kubectl get svc authobahn-app-service

# Get service endpoints
kubectl get endpoints authobahn-app-service

# Test dari dalam cluster
kubectl run test-pod --rm -it --image=alpine -- sh
# Dalam pod: wget -O- http://authobahn-app-service
```

### Check Resource Usage

```bash
# Check resource usage
kubectl top pods -l app=authobahn-app
kubectl top nodes

# Check HPA status
kubectl get hpa authobahn-app-hpa
kubectl describe hpa authobahn-app-hpa
```

## Configuration Details

### Resource Limits

```yaml
resources:
    requests:
        memory: "128Mi"  # Minimum memory
        cpu: "250m"      # Minimum CPU (0.25 cores)
    limits:
        memory: "256Mi"  # Maximum memory
        cpu: "500m"      # Maximum CPU (0.5 cores)
```

### Probes

- **Liveness Probe**: Restart container jika tidak responsive
- **Readiness Probe**: Remove dari service jika tidak ready
- **Startup Probe**: Untuk aplikasi dengan startup time yang lama

### NodePort Range

- Default range: 30000-32767
- authobahn-app: 30186

### Multi-Platform Considerations

- **ARM64**: Untuk Raspberry Pi, Apple Silicon, ARM-based servers
- **AMD64**: Untuk Intel/AMD processors
- Gunakan node selector atau node affinity untuk targeting spesifik

## Best Practices

1. **Always tag images** dengan version, jangan gunakan `:latest` di production
2. **Set resource limits** untuk prevent OOM kills
3. **Use readiness probes** untuk zero-downtime deployments
4. **Enable HPA** untuk auto-scaling berdasarkan load
5. **Use namespaces** untuk isolasi environment (dev, staging, prod)
6. **Set up monitoring** dengan Prometheus/Grafana
7. **Configure ingress dengan TLS** untuk production
8. **Regular backups** dari manifest files
9. **Use ConfigMaps dan Secrets** untuk configuration
10. **Implement pod disruption budgets** untuk high availability

## Advanced Features

### ConfigMap untuk Nginx Configuration

```bash
# Create ConfigMap dari nginx.conf
kubectl create configmap authobahn-nginx-config \
  --from-file=nginx.conf

# Update deployment untuk use ConfigMap
# Tambahkan volume mount di deployment
```

### Namespace Isolation

```bash
# Create namespace
kubectl create namespace authobahn-prod

# Deploy ke specific namespace
kubectl apply -f k8s-deployment.yml -n authobahn-prod

# Set default namespace
kubectl config set-context --current --namespace=authobahn-prod
```

### Health Check Endpoint

Aplikasi sudah include health check endpoint di `/health` (via nginx.conf).

```bash
# Test health endpoint
curl http://<NODE_IP>:30186/health
# Response: healthy
```

## Monitoring

### Check Application Health

```bash
# Check all pods
kubectl get pods -l app=authobahn-app -o wide

# Watch pods
kubectl get pods -l app=authobahn-app -w

# Check pod logs
kubectl logs -f -l app=authobahn-app --tail=100
```

### Metrics

```bash
# Pod metrics (requires metrics-server)
kubectl top pod -l app=authobahn-app

# Node metrics
kubectl top nodes
```

## CI/CD Integration

### Example GitLab CI Pipeline

```yaml
deploy:
  stage: deploy
  script:
    - docker build -t 192.168.20.21/other/authobahn-app:$CI_COMMIT_SHORT_SHA .
    - docker push 192.168.20.21/other/authobahn-app:$CI_COMMIT_SHORT_SHA
    - kubectl set image deployment/authobahn-app authobahn-app=192.168.20.21/other/authobahn-app:$CI_COMMIT_SHORT_SHA
    - kubectl rollout status deployment/authobahn-app
  only:
    - main
```

## Support

Untuk issue atau pertanyaan:
1. Check logs: `kubectl logs -f deployment/authobahn-app`
2. Check events: `kubectl get events`
3. Describe resources: `kubectl describe deployment authobahn-app`
