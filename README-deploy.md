# Deployment Guide - ConfigMap & Secrets Demo

This guide provides detailed deployment instructions for the Kubernetes ConfigMap and Secrets demonstration project.

## 🎯 Deployment Options

### Option 1: Cloud Cluster Deployment (EKS/AKS/GKE)

**Best for:** Production and cloud-hosted Kubernetes clusters

#### Prerequisites
- Kubernetes cluster running (EKS, AKS, or GKE)
- `kubectl` configured to access your cluster
- Docker Hub account (or access to a container registry)

#### Steps

1. **Build the Docker image for AMD64 architecture:**

   ```bash
   docker buildx build --platform linux/amd64 \
     -t atuljkamble/configmap-secrets-demo:latest \
     --push .
   ```

   **Important Notes:**
   - Use `--platform linux/amd64` to ensure compatibility with cloud cluster nodes
   - Replace `atuljkamble` with your Docker Hub username
   - The `--push` flag automatically pushes to Docker Hub after building

2. **Update deployment manifests (if using different username):**

   Edit `k8s/deployment.yaml` and `k8s/deployment-local.yaml`:
   ```yaml
   image: your-dockerhub-username/configmap-secrets-demo:latest
   ```

3. **Deploy to Kubernetes:**

   ```bash
   # Apply all manifests at once
   kubectl apply -f k8s/
   
   # Or apply individually for better control
   kubectl apply -f k8s/configmap.yaml
   kubectl apply -f k8s/secret.yaml
   kubectl apply -f k8s/deployment.yaml
   kubectl apply -f k8s/service.yaml
   ```

4. **Verify deployment:**

   ```bash
   # Check deployment status
   kubectl rollout status deployment/configmap-secrets-demo
   
   # View pods
   kubectl get pods -o wide
   
   # View services
   kubectl get svc
   ```

5. **Access the application:**

   ```bash
   # Get node external IPs
   kubectl get nodes -o wide
   
   # Access via NodePort (replace with actual node IP)
   curl http://<NODE_EXTERNAL_IP>:30080/
   ```

---

### Option 2: Local Cluster Deployment (Minikube)

**Best for:** Local development and testing

#### Prerequisites
- Minikube installed and running
- Docker installed

#### Steps

1. **Start Minikube (if not running):**

   ```bash
   minikube start
   ```

2. **Build image in Minikube's Docker environment:**

   ```bash
   # Use Minikube's Docker daemon
   eval $(minikube docker-env)
   
   # Build the image
   docker build -t configmap-secrets-demo:latest .
   ```

3. **Deploy to Kubernetes:**

   ```bash
   # Apply manifests
   kubectl apply -f k8s/configmap.yaml
   kubectl apply -f k8s/secret.yaml
   kubectl apply -f k8s/deployment-local.yaml
   kubectl apply -f k8s/service.yaml
   ```

4. **Access the application:**

   ```bash
   # Minikube provides easy service access
   minikube service configmap-secrets-svc
   
   # Or get the URL
   minikube service configmap-secrets-svc --url
   ```

**Alternative Minikube Approach:**

```bash
# Build image directly with minikube
minikube image build -t configmap-secrets-demo:latest .

# Apply all manifests
kubectl apply -f k8s/
```

---

### Option 3: Kind (Kubernetes in Docker)

**Best for:** CI/CD and local testing without VM overhead

#### Prerequisites
- Kind installed
- Docker installed

#### Steps

1. **Create a Kind cluster (if needed):**

   ```bash
   kind create cluster --name demo
   ```

2. **Build the Docker image locally:**

   ```bash
   docker build -t configmap-secrets-demo:latest .
   ```

3. **Load image into Kind cluster:**

   ```bash
   kind load docker-image configmap-secrets-demo:latest --name demo
   ```

4. **Update deployment to use local image:**

   Ensure `k8s/deployment-local.yaml` has:
   ```yaml
   image: configmap-secrets-demo:latest
   imagePullPolicy: Never
   ```

5. **Deploy to Kubernetes:**

   ```bash
   kubectl apply -f k8s/configmap.yaml
   kubectl apply -f k8s/secret.yaml
   kubectl apply -f k8s/deployment-local.yaml
   kubectl apply -f k8s/service.yaml
   ```

6. **Access the application:**

   ```bash
   # Port forward to access locally
   kubectl port-forward svc/configmap-secrets-svc 8080:8080
   
   # Then visit http://localhost:8080
   ```

---

## 🔧 Dockerfile Details

The Dockerfile has been optimized to work correctly with Kubernetes:

```dockerfile
FROM python:3.9-slim

WORKDIR /

# Install dependencies
COPY app/requirements.txt /app/requirements.txt
RUN pip install --no-cache-dir -r /app/requirements.txt

# Copy application code
COPY app/ /app/

# Expose port
ENV PORT=8080
EXPOSE 8080

# Run with gunicorn, fallback to python
CMD ["sh", "-c", "gunicorn --bind 0.0.0.0:$PORT app.server:app || python /app/server.py"]
```

**Key Points:**
- Uses `/app` as the application directory
- Runs `gunicorn` with module path `app.server:app`
- Fallback to direct Python execution if gunicorn fails
- Supports PORT environment variable configuration

---

## 🔍 Deployment Manifests Explained

### deployment.yaml (Cloud/Registry)
- **Image:** `atuljkamble/configmap-secrets-demo:latest`
- **Pull Policy:** `IfNotPresent` (default)
- **Use Case:** Cloud clusters pulling from Docker Hub

### deployment-local.yaml (Local Development)
- **Image:** `atuljkamble/configmap-secrets-demo:latest`
- **Pull Policy:** `Never`
- **Use Case:** Local clusters with pre-loaded images

**When to use which:**
- Use `deployment.yaml` for EKS/AKS/GKE
- Use `deployment-local.yaml` for minikube/kind/docker-desktop

---

## ⚠️ Common Issues and Solutions

### Issue 1: ImagePullBackOff

**Symptom:**
```bash
kubectl get pods
# Shows: ImagePullBackOff
```

**Cause:** Image not in registry or authentication failure

**Solution:**
```bash
# Ensure image is pushed
docker push atuljkamble/configmap-secrets-demo:latest

# Verify image exists
docker pull atuljkamble/configmap-secrets-demo:latest

# If private registry, create imagePullSecret
kubectl create secret docker-registry regcred \
  --docker-server=https://index.docker.io/v1/ \
  --docker-username=yourusername \
  --docker-password=yourpassword
```

### Issue 2: Platform Architecture Mismatch

**Symptom:**
```
no match for platform in manifest: not found
```

**Cause:** Built image for wrong architecture (ARM64 vs AMD64)

**Solution:**
```bash
# Build for AMD64 (cloud clusters)
docker buildx build --platform linux/amd64 \
  -t atuljkamble/configmap-secrets-demo:latest \
  --push .
```

### Issue 3: ErrImageNeverPull

**Symptom:**
```bash
kubectl get pods
# Shows: ErrImageNeverPull
```

**Cause:** `imagePullPolicy: Never` but image not on node

**Solution:**
```bash
# For minikube
eval $(minikube docker-env)
docker build -t configmap-secrets-demo:latest .

# For kind
kind load docker-image configmap-secrets-demo:latest
```

### Issue 4: CrashLoopBackOff

**Symptom:**
```bash
kubectl get pods
# Shows: CrashLoopBackOff
```

**Diagnosis:**
```bash
# Check logs
kubectl logs <pod-name>

# Check events
kubectl describe pod <pod-name>
```

**Common Causes:**
- Missing ConfigMap/Secret
- Application error
- Wrong command/entrypoint

---

## 🧪 Testing the Deployment

### Comprehensive Test Script

```bash
#!/bin/bash

echo "=== Checking Pods ==="
kubectl get pods

echo -e "\n=== Checking Services ==="
kubectl get svc

echo -e "\n=== Checking ConfigMap ==="
kubectl get configmap app-config -o yaml

echo -e "\n=== Checking Secret ==="
kubectl get secret app-secret

echo -e "\n=== Testing Application ==="
POD_NAME=$(kubectl get pods -l app=configmap-secrets-demo -o jsonpath='{.items[0].metadata.name}')
echo "Pod: $POD_NAME"

kubectl exec $POD_NAME -- python -c "import urllib.request; print(urllib.request.urlopen('http://localhost:8080/').read().decode())"

echo -e "\n=== Environment Variables ==="
kubectl exec $POD_NAME -- env | grep -E "APP_NAME|DB_USER|DB_PASS"
```

### Expected Output

```html
<h2>🚀 Cloudnautic App Demo</h2><p>Database User: adminuser</p><p>Password: supersecurepassword123</p>
```

---

## 📊 Monitoring and Logs

### View Application Logs

```bash
# Follow logs in real-time
kubectl logs -f deployment/configmap-secrets-demo

# View last 50 lines
kubectl logs deployment/configmap-secrets-demo --tail=50

# View logs from all replicas
kubectl logs -l app=configmap-secrets-demo --all-containers=true
```

### Check Resource Usage

```bash
# Pod resource usage
kubectl top pods

# Node resource usage
kubectl top nodes
```

---

## 🔄 Update and Rollback

### Update Application

```bash
# Update image
docker buildx build --platform linux/amd64 \
  -t atuljkamble/configmap-secrets-demo:v2 \
  --push .

# Update deployment
kubectl set image deployment/configmap-secrets-demo \
  demo-app=atuljkamble/configmap-secrets-demo:v2

# Watch rollout
kubectl rollout status deployment/configmap-secrets-demo
```

### Rollback Deployment

```bash
# View rollout history
kubectl rollout history deployment/configmap-secrets-demo

# Rollback to previous version
kubectl rollout undo deployment/configmap-secrets-demo

# Rollback to specific revision
kubectl rollout undo deployment/configmap-secrets-demo --to-revision=2
```

---

## 🧹 Cleanup

### Remove All Resources

```bash
# Delete all resources
kubectl delete -f k8s/

# Or delete individually
kubectl delete deployment configmap-secrets-demo configmap-secrets-demo-local
kubectl delete service configmap-secrets-svc
kubectl delete configmap app-config
kubectl delete secret app-secret
```

### Clean Docker Images

```bash
# Remove local images
docker rmi atuljkamble/configmap-secrets-demo:latest

# Clean up build cache
docker builder prune
```

---

## 📝 Production Considerations

1. **Use specific image tags** instead of `latest`
2. **Add resource limits and requests** to prevent resource exhaustion
3. **Use managed secrets** (AWS Secrets Manager, Azure Key Vault, etc.)
4. **Enable RBAC** for proper access control
5. **Add liveness and readiness probes**
6. **Use Ingress** instead of NodePort for production
7. **Enable TLS/SSL** for secure communication
8. **Implement logging and monitoring** (Prometheus, Grafana)

Example production deployment snippet:
```yaml
containers:
  - name: demo-app
    image: atuljkamble/configmap-secrets-demo:v1.0.0
    resources:
      requests:
        memory: "128Mi"
        cpu: "100m"
      limits:
        memory: "256Mi"
        cpu: "200m"
    livenessProbe:
      httpGet:
        path: /
        port: 8080
      initialDelaySeconds: 10
      periodSeconds: 5
    readinessProbe:
      httpGet:
        path: /
        port: 8080
      initialDelaySeconds: 5
      periodSeconds: 3
```

---

## 🎓 Learning Resources

- [Kubernetes Best Practices](https://kubernetes.io/docs/concepts/configuration/overview/)
- [ConfigMap Documentation](https://kubernetes.io/docs/concepts/configuration/configmap/)
- [Secret Documentation](https://kubernetes.io/docs/concepts/configuration/secret/)
- [Docker Multi-platform Builds](https://docs.docker.com/build/building/multi-platform/)

---

**Last Updated:** October 10, 2025  
**Tested On:** EKS 1.32, Minikube, Kind
