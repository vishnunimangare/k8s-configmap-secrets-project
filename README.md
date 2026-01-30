# 🧩 Kubernetes ConfigMap and Secret Demo

A complete demonstration of using Kubernetes ConfigMaps and Secrets to manage application configuration, featuring a Flask web application deployed to Kubernetes.

## 📋 Table of Contents

- [Overview](#overview)
- [Project Structure](#project-structure)
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Detailed Setup](#detailed-setup)
- [Testing the Application](#testing-the-application)
- [Configuration Management](#configuration-management)
- [Troubleshooting](#troubleshooting)
- [Clean Up](#clean-up)

---

## 🎯 Overview

This project demonstrates:
- ✅ Using **ConfigMaps** for non-sensitive configuration data
- ✅ Using **Secrets** for sensitive data like passwords
- ✅ Injecting environment variables into pods
- ✅ Building and deploying containerized applications
- ✅ Exposing services via NodePort

**Application Stack:**
- **Language:** Python 3.9
- **Framework:** Flask 3.0.2
- **Server:** Gunicorn 21.2.0
- **Container Runtime:** Docker
- **Orchestration:** Kubernetes

---

## 📁 Project Structure

```
k8s-configmap-secrets-project/
├── app/
│   ├── server.py              # Flask application
│   └── requirements.txt       # Python dependencies
├── k8s/
│   ├── configmap.yaml         # Non-sensitive configuration
│   ├── secret.yaml            # Sensitive data (passwords)
│   ├── deployment.yaml        # Main deployment manifest
│   ├── deployment-local.yaml  # Local development deployment
│   └── service.yaml           # NodePort service
├── Dockerfile                 # Container image definition
├── README.md                  # This file
├── README-deploy.md           # Deployment details
└── DEPLOYMENT-SUCCESS.md      # Latest deployment report
```

---

## 🔧 Prerequisites

### Required Tools
- **Docker** (for building images)
- **kubectl** (Kubernetes CLI)
- **Kubernetes Cluster** (EKS, AKS, GKE, minikube, or kind)
- **Docker Hub account** (or private registry)

### Verify Installation
```bash
# Check Docker
docker --version

# Check kubectl
kubectl version --client

# Check cluster connection
kubectl cluster-info
```

---

## 🚀 Quick Start

### Option 1: Deploy to Cloud Cluster (EKS/AKS/GKE)

```bash
# 1. Clone the repository
git clone https://github.com/atulkamble/k8s-configmap-secrets-project.git
cd k8s-configmap-secrets-project

# 2. Build and push Docker image (replace 'yourusername')
docker buildx build --platform linux/amd64 \
  -t yourusername/configmap-secrets-demo:latest \
  --push .

# 3. Update deployment manifests with your image name
# Edit k8s/deployment.yaml and k8s/deployment-local.yaml
# Change image: atuljkamble/configmap-secrets-demo:latest
# to:     image: yourusername/configmap-secrets-demo:latest

# 4. Deploy to Kubernetes
kubectl apply -f k8s/

# 5. Verify deployment
kubectl get pods
kubectl get svc
```

### Option 2: Local Development (minikube/kind)

```bash
# For minikube
eval $(minikube docker-env)
docker build -t configmap-secrets-demo:latest .
kubectl apply -f k8s/configmap.yaml
kubectl apply -f k8s/secret.yaml
kubectl apply -f k8s/deployment-local.yaml
kubectl apply -f k8s/service.yaml

# For kind
docker build -t configmap-secrets-demo:latest .
kind load docker-image configmap-secrets-demo:latest
kubectl apply -f k8s/
```

---

## 📚 Detailed Setup

### Step 1: Understanding the Application

The Flask app (`app/server.py`) reads environment variables:

```python
from flask import Flask
import os

app = Flask(__name__)

@app.route('/')
def index():
    app_name = os.getenv('APP_NAME', 'DefaultApp')
    db_user = os.getenv('DB_USER', 'root')
    db_pass = os.getenv('DB_PASS', 'password')
    return f"<h2>🚀 {app_name} Demo</h2><p>Database User: {db_user}</p><p>Password: {db_pass}</p>"

if __name__ == '__main__':
    port = int(os.getenv('PORT', '8080'))
    app.run(host='0.0.0.0', port=port)
```

### Step 2: ConfigMap (Non-Sensitive Data)

**File:** `k8s/configmap.yaml`

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: app-config
data:
  APP_NAME: "Cloudnautic App"
  DB_USER: "adminuser"
```

Apply:
```bash
kubectl apply -f k8s/configmap.yaml
```

### Step 3: Secret (Sensitive Data)

**File:** `k8s/secret.yaml`

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: app-secret
type: Opaque
stringData:
  DB_PASS: "supersecurepassword123"
```

Apply:
```bash
kubectl apply -f k8s/secret.yaml
```

### Step 4: Build Docker Image

**Important:** Use `--platform linux/amd64` for cloud clusters (EKS, AKS, GKE):

```bash
# Login to Docker Hub
docker login -u yourusername

# Build for AMD64 (cloud clusters)
docker buildx build --platform linux/amd64 \
  -t yourusername/configmap-secrets-demo:latest \
  --push .

# Or build for local development
docker build -t configmap-secrets-demo:latest .
```

### Step 5: Deploy Application

**File:** `k8s/deployment.yaml`

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: configmap-secrets-demo
spec:
  replicas: 1
  selector:
    matchLabels:
      app: configmap-secrets-demo
  template:
    metadata:
      labels:
        app: configmap-secrets-demo
    spec:
      containers:
        - name: demo-app
          image: atuljkamble/configmap-secrets-demo:latest
          ports:
            - containerPort: 8080
          envFrom:
            - configMapRef:
                name: app-config
            - secretRef:
                name: app-secret
          env:
            - name: PORT
              value: "8080"
```

Apply:
```bash
kubectl apply -f k8s/deployment.yaml
```

### Step 6: Expose Service

**File:** `k8s/service.yaml`

```yaml
apiVersion: v1
kind: Service
metadata:
  name: configmap-secrets-svc
spec:
  type: NodePort
  selector:
    app: configmap-secrets-demo
  ports:
    - port: 8080
      targetPort: 8080
      nodePort: 30080
```

Apply:
```bash
kubectl apply -f k8s/service.yaml
```

---

## � Testing the Application

### Check Deployment Status

```bash
# View all resources
kubectl get all

# Check pods
kubectl get pods -o wide

# Check services
kubectl get svc

# View pod logs
kubectl logs -f deployment/configmap-secrets-demo
```

### Test Inside the Pod

```bash
# Get pod name
POD_NAME=$(kubectl get pods -l app=configmap-secrets-demo -o jsonpath='{.items[0].metadata.name}')

# Test the application
kubectl exec $POD_NAME -- python -c "import urllib.request; print(urllib.request.urlopen('http://localhost:8080/').read().decode())"
```

Expected output:
```html
<h2>🚀 Cloudnautic App Demo</h2><p>Database User: adminuser</p><p>Password: supersecurepassword123</p>
```

### Access via NodePort

```bash
# For cloud clusters (EKS/AKS/GKE)
# Get node external IP
kubectl get nodes -o wide

# Access application (replace with actual node IP)
curl http://<NODE_EXTERNAL_IP>:30080/

# For minikube
minikube service configmap-secrets-svc

# For kind (port-forward)
kubectl port-forward svc/configmap-secrets-svc 8080:8080
# Then visit http://localhost:8080
```

### Verify Environment Variables

```bash
# Check environment variables in pod
kubectl exec $POD_NAME -- env | grep -E "APP_NAME|DB_USER|DB_PASS"
```

Expected output:
```
APP_NAME=Cloudnautic App
DB_USER=adminuser
DB_PASS=supersecurepassword123
```

---

## ⚙️ Configuration Management

### Update ConfigMap

```bash
# Edit ConfigMap
kubectl edit configmap app-config

# Or update via file
kubectl apply -f k8s/configmap.yaml

# Restart deployment to pick up changes
kubectl rollout restart deployment/configmap-secrets-demo
```

### Update Secret

```bash
# Edit Secret
kubectl edit secret app-secret

# Or update via file
kubectl apply -f k8s/secret.yaml

# Restart deployment
kubectl rollout restart deployment/configmap-secrets-demo
```

### Scale Deployment

```bash
# Scale to 3 replicas
kubectl scale deployment configmap-secrets-demo --replicas=3

# Check status
kubectl get pods
```

### View Rollout History

```bash
# View deployment history
kubectl rollout history deployment/configmap-secrets-demo

# Rollback to previous version
kubectl rollout undo deployment/configmap-secrets-demo
```

---

## 🔍 Troubleshooting

### Common Issues

#### 1. ImagePullBackOff
```bash
# Check pod events
kubectl describe pod <pod-name>

# Solution: Ensure image is pushed to registry
docker push yourusername/configmap-secrets-demo:latest
```

#### 2. CrashLoopBackOff
```bash
# Check logs
kubectl logs <pod-name>

# Check if ConfigMap/Secret exists
kubectl get configmap app-config
kubectl get secret app-secret
```

#### 3. Platform Architecture Mismatch
```bash
# Error: "no match for platform in manifest"
# Solution: Build for correct platform
docker buildx build --platform linux/amd64 -t yourusername/configmap-secrets-demo:latest --push .
```

#### 4. ErrImageNeverPull
```bash
# Solution: Change imagePullPolicy or ensure image is on node
kubectl set image deployment/configmap-secrets-demo demo-app=yourusername/configmap-secrets-demo:latest
```

### Debugging Commands

```bash
# Get detailed pod information
kubectl describe pod <pod-name>

# View pod logs
kubectl logs <pod-name> --previous

# Execute commands in pod
kubectl exec -it <pod-name> -- /bin/sh

# View events
kubectl get events --sort-by=.metadata.creationTimestamp

# Check resource usage
kubectl top pods
kubectl top nodes
```

---

## 🧹 Clean Up

### Delete All Resources

```bash
# Delete all resources created by manifests
kubectl delete -f k8s/

# Or delete individually
kubectl delete deployment configmap-secrets-demo
kubectl delete deployment configmap-secrets-demo-local
kubectl delete service configmap-secrets-svc
kubectl delete configmap app-config
kubectl delete secret app-secret
```

### Clean Up Old ReplicaSets

```bash
# List all ReplicaSets
kubectl get rs

# Delete old ReplicaSets (with 0 pods)
kubectl delete rs <replicaset-name>
```

---

## 📖 Additional Resources

- [Kubernetes ConfigMaps Documentation](https://kubernetes.io/docs/concepts/configuration/configmap/)
- [Kubernetes Secrets Documentation](https://kubernetes.io/docs/concepts/configuration/secret/)
- [Flask Documentation](https://flask.palletsprojects.com/)
- [Docker Documentation](https://docs.docker.com/)

---

## � Notes

- **Security:** Never commit secrets to version control. Use `.gitignore` for `k8s/secret.yaml` in production.
- **Production:** Use managed secrets solutions (AWS Secrets Manager, Azure Key Vault, HashiCorp Vault).
- **Image Tags:** Use specific version tags instead of `latest` in production.
- **Resources:** Add resource limits and requests to deployment manifests for production use.

---

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

---

## 📄 License

This project is open source and available under the MIT License.

---

## 👤 Author

**Atul Kamble**
- GitHub: [@atulkamble](https://github.com/atulkamble)
- Docker Hub: [atuljkamble](https://hub.docker.com/u/atuljkamble)

---

## ✅ Deployment Status

Last successful deployment: October 10, 2025

See [DEPLOYMENT-SUCCESS.md](./DEPLOYMENT-SUCCESS.md) for detailed deployment report.
