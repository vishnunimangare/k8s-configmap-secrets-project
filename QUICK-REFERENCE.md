# Quick Reference Guide

Fast reference for common commands and operations.

## 🚀 Quick Deploy Commands

### Cloud Cluster (EKS/AKS/GKE)
```bash
# Build and push
docker buildx build --platform linux/amd64 -t atuljkamble/configmap-secrets-demo:latest --push .

# Deploy
kubectl apply -f k8s/

# Check status
kubectl get pods
kubectl get svc
```

### Local (Minikube)
```bash
# Build in minikube
eval $(minikube docker-env)
docker build -t configmap-secrets-demo:latest .

# Deploy
kubectl apply -f k8s/configmap.yaml
kubectl apply -f k8s/secret.yaml
kubectl apply -f k8s/deployment-local.yaml
kubectl apply -f k8s/service.yaml

# Access
minikube service configmap-secrets-svc
```

### Local (Kind)
```bash
# Build and load
docker build -t configmap-secrets-demo:latest .
kind load docker-image configmap-secrets-demo:latest

# Deploy
kubectl apply -f k8s/

# Access
kubectl port-forward svc/configmap-secrets-svc 8080:8080
```

---

## 📊 Status & Monitoring Commands

```bash
# View everything
kubectl get all

# View pods with details
kubectl get pods -o wide

# View pod logs
kubectl logs -f deployment/configmap-secrets-demo

# View logs from specific pod
kubectl logs <pod-name>

# View previous container logs (after crash)
kubectl logs <pod-name> --previous

# Follow logs from all pods
kubectl logs -l app=configmap-secrets-demo -f

# Describe pod (troubleshooting)
kubectl describe pod <pod-name>

# Check deployment status
kubectl rollout status deployment/configmap-secrets-demo

# View deployment history
kubectl rollout history deployment/configmap-secrets-demo

# View events
kubectl get events --sort-by=.metadata.creationTimestamp

# Resource usage
kubectl top pods
kubectl top nodes
```

---

## 🧪 Testing Commands

```bash
# Get pod name
POD_NAME=$(kubectl get pods -l app=configmap-secrets-demo -o jsonpath='{.items[0].metadata.name}')

# Test application
kubectl exec $POD_NAME -- python -c "import urllib.request; print(urllib.request.urlopen('http://localhost:8080/').read().decode())"

# Check environment variables
kubectl exec $POD_NAME -- env | grep -E "APP_NAME|DB_USER|DB_PASS"

# Interactive shell
kubectl exec -it $POD_NAME -- /bin/sh

# Port forward to local
kubectl port-forward $POD_NAME 8080:8080
# Then visit http://localhost:8080

# Test service endpoint
kubectl port-forward svc/configmap-secrets-svc 8080:8080
```

---

## ⚙️ Configuration Management

```bash
# View ConfigMap
kubectl get configmap app-config -o yaml

# Edit ConfigMap
kubectl edit configmap app-config

# View Secret (encoded)
kubectl get secret app-secret -o yaml

# View Secret (decoded)
kubectl get secret app-secret -o jsonpath='{.data.DB_PASS}' | base64 -d

# Edit Secret
kubectl edit secret app-secret

# Restart deployment (to pick up config changes)
kubectl rollout restart deployment/configmap-secrets-demo
```

---

## 🔄 Update & Rollback

```bash
# Update image
kubectl set image deployment/configmap-secrets-demo demo-app=atuljkamble/configmap-secrets-demo:v2

# Scale deployment
kubectl scale deployment configmap-secrets-demo --replicas=3

# Rollback to previous version
kubectl rollout undo deployment/configmap-secrets-demo

# Rollback to specific revision
kubectl rollout undo deployment/configmap-secrets-demo --to-revision=2

# Pause rollout
kubectl rollout pause deployment/configmap-secrets-demo

# Resume rollout
kubectl rollout resume deployment/configmap-secrets-demo
```

---

## 🧹 Cleanup Commands

```bash
# Delete all resources from manifests
kubectl delete -f k8s/

# Delete specific resources
kubectl delete deployment configmap-secrets-demo
kubectl delete deployment configmap-secrets-demo-local
kubectl delete service configmap-secrets-svc
kubectl delete configmap app-config
kubectl delete secret app-secret

# Delete all pods (will be recreated by deployment)
kubectl delete pods -l app=configmap-secrets-demo

# Delete old replica sets
kubectl delete rs <replicaset-name>

# Force delete stuck pod
kubectl delete pod <pod-name> --grace-period=0 --force
```

---

## 🐛 Troubleshooting Commands

```bash
# Check cluster info
kubectl cluster-info
kubectl get nodes

# Check pod status
kubectl get pods --all-namespaces

# Describe failing pod
kubectl describe pod <pod-name>

# Get pod YAML
kubectl get pod <pod-name> -o yaml

# Check deployment
kubectl describe deployment configmap-secrets-demo

# Check service endpoints
kubectl get endpoints configmap-secrets-svc

# Check if ConfigMap/Secret exists
kubectl get configmap
kubectl get secret

# Debug with temporary pod
kubectl run debug --image=busybox --rm -it --restart=Never -- /bin/sh

# Check DNS resolution
kubectl run dnsutils --image=gcr.io/kubernetes-e2e-test-images/dnsutils:1.3 --rm -it --restart=Never -- nslookup configmap-secrets-svc
```

---

## 🔍 Common Error Solutions

### ImagePullBackOff
```bash
# Check image name and tag
kubectl describe pod <pod-name> | grep Image

# Verify image exists
docker pull atuljkamble/configmap-secrets-demo:latest

# Push image if missing
docker push atuljkamble/configmap-secrets-demo:latest
```

### CrashLoopBackOff
```bash
# Check logs
kubectl logs <pod-name>
kubectl logs <pod-name> --previous

# Check if ConfigMap exists
kubectl get configmap app-config

# Check if Secret exists
kubectl get secret app-secret
```

### ErrImageNeverPull
```bash
# For minikube: build in minikube environment
eval $(minikube docker-env)
docker build -t configmap-secrets-demo:latest .

# For kind: load image
kind load docker-image configmap-secrets-demo:latest
```

### Platform Mismatch
```bash
# Rebuild for AMD64
docker buildx build --platform linux/amd64 -t atuljkamble/configmap-secrets-demo:latest --push .
```

---

## 📦 Docker Commands

```bash
# Build image
docker build -t atuljkamble/configmap-secrets-demo:latest .

# Build for specific platform
docker buildx build --platform linux/amd64 -t atuljkamble/configmap-secrets-demo:latest .

# Build and push
docker buildx build --platform linux/amd64 -t atuljkamble/configmap-secrets-demo:latest --push .

# Login to Docker Hub
docker login -u atuljkamble

# Tag image
docker tag configmap-secrets-demo:latest atuljkamble/configmap-secrets-demo:latest

# Push image
docker push atuljkamble/configmap-secrets-demo:latest

# Pull image
docker pull atuljkamble/configmap-secrets-demo:latest

# List images
docker images | grep configmap

# Remove image
docker rmi atuljkamble/configmap-secrets-demo:latest

# Run locally
docker run -p 8080:8080 -e APP_NAME="Test" -e DB_USER="test" -e DB_PASS="pass" atuljkamble/configmap-secrets-demo:latest
```

---

## 🔐 Secret Management

```bash
# Create secret from literal
kubectl create secret generic app-secret --from-literal=DB_PASS=newsecret

# Create secret from file
echo -n 'supersecret' > ./password.txt
kubectl create secret generic app-secret --from-file=DB_PASS=./password.txt

# Encode secret manually
echo -n 'supersecret' | base64

# Decode secret
kubectl get secret app-secret -o jsonpath='{.data.DB_PASS}' | base64 -d

# Update secret
kubectl delete secret app-secret
kubectl apply -f k8s/secret.yaml
kubectl rollout restart deployment/configmap-secrets-demo
```

---

## 🌐 Service Access

```bash
# Port forward service
kubectl port-forward svc/configmap-secrets-svc 8080:8080

# Port forward pod
kubectl port-forward <pod-name> 8080:8080

# Get service URL (minikube)
minikube service configmap-secrets-svc --url

# Open service in browser (minikube)
minikube service configmap-secrets-svc

# Get node IPs (cloud)
kubectl get nodes -o wide

# Access via NodePort
curl http://<NODE_IP>:30080/

# Get service details
kubectl describe svc configmap-secrets-svc
```

---

## 📝 One-Line Utilities

```bash
# Get all pod names
kubectl get pods -o name

# Get pod IPs
kubectl get pods -o wide | awk '{print $1, $6}'

# Count running pods
kubectl get pods --field-selector=status.phase=Running --no-headers | wc -l

# Watch pod status
watch kubectl get pods

# Get all container images
kubectl get pods -o jsonpath='{.items[*].spec.containers[*].image}' | tr -s '[[:space:]]' '\n'

# Delete all failed pods
kubectl delete pods --field-selector=status.phase=Failed

# Get pod age
kubectl get pods -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{.metadata.creationTimestamp}{"\n"}{end}'

# Export resource to YAML
kubectl get deployment configmap-secrets-demo -o yaml > deployment-backup.yaml
```

---

## 🎯 Helpful Aliases

Add to your `~/.bashrc` or `~/.zshrc`:

```bash
# Kubectl shortcuts
alias k='kubectl'
alias kg='kubectl get'
alias kd='kubectl describe'
alias kl='kubectl logs'
alias ke='kubectl exec -it'
alias ka='kubectl apply -f'
alias kdel='kubectl delete'

# Common operations
alias kgp='kubectl get pods'
alias kgs='kubectl get svc'
alias kgd='kubectl get deployments'
alias kga='kubectl get all'
alias kgw='kubectl get pods -o wide'

# Logs
alias klf='kubectl logs -f'
alias klp='kubectl logs --previous'

# Describe
alias kdp='kubectl describe pod'
alias kdd='kubectl describe deployment'

# Apply/Delete
alias kaf='kubectl apply -f k8s/'
alias kdelf='kubectl delete -f k8s/'
```

---

**Pro Tip:** Use `kubectl` autocompletion for faster commands:

```bash
# Bash
source <(kubectl completion bash)

# Zsh
source <(kubectl completion zsh)
```
