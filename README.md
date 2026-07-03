# ABC Technologies — DevOps Project

[![Jenkins Build](https://img.shields.io/badge/Jenkins-Build%20Passing-brightgreen)](http://localhost:8080)
[![Docker](https://img.shields.io/badge/Docker-Containerized-blue)](https://hub.docker.com)
[![Kubernetes](https://img.shields.io/badge/Kubernetes-Deployed-326CE5)](https://kubernetes.io)
[![Nginx](https://img.shields.io/badge/Nginx-Alpine-009639)](https://nginx.org)

> A complete DevOps project demonstrating CI/CD pipeline, containerization, Kubernetes orchestration, and full-stack monitoring for a corporate static website.

---

## Table of Contents
1. [Project Overview](#project-overview)
2. [Project Structure](#project-structure)
3. [Prerequisites](#prerequisites)
4. [Step 1 — Run Locally](#step-1--run-locally)
5. [Step 2 — Docker Build & Run](#step-2--docker-build--run)
6. [Step 3 — Jenkins CI/CD Pipeline](#step-3--jenkins-cicd-pipeline)
7. [Step 4 — Kubernetes Deployment](#step-4--kubernetes-deployment)
8. [Step 5 — Monitoring Stack](#step-5--monitoring-stack)
9. [Step 6 — Grafana Dashboard](#step-6--grafana-dashboard)
10. [Step 7 — Nagios Monitoring](#step-7--nagios-monitoring)
11. [Step 8 — Graphite Metrics](#step-8--graphite-metrics)
12. [Submission Links](#submission-links)
13. [Final Checklist](#final-checklist)

---

## Project Overview

**Use Case**: Corporate Company Website Deployment for ABC Technologies.

The website consists of 6 HTML pages served via Nginx inside a Docker container, orchestrated by Kubernetes, with a full monitoring stack (Nagios + Graphite + Grafana).

| Component | Technology |
|-----------|-----------|
| Website | HTML5 + CSS3 + JavaScript |
| Web Server | Nginx Alpine |
| Container | Docker |
| Orchestration | Kubernetes |
| CI/CD | Jenkins (Declarative Pipeline) |
| Metrics Collection | Graphite + StatsD |
| Availability Monitoring | Nagios |
| Visualization | Grafana |

---

## Project Structure

```
devops_project/
├── index.html              # Home page
├── about.html              # About Us page
├── services.html           # Services page
├── careers.html            # Careers page
├── contact.html            # Contact Us page
├── gallery.html            # Gallery page
├── css/
│   └── style.css           # Shared custom styles
├── js/
│   └── main.js             # Shared JavaScript
├── Dockerfile              # Nginx container definition
├── nginx.conf              # Nginx config (stub_status, gzip, security headers)
├── Jenkinsfile             # Declarative CI/CD pipeline
├── kubernetes/
│   ├── deployment.yaml     # K8s Deployment (3 replicas)
│   ├── service.yaml        # NodePort Service (port 30080)
│   └── configmap.yaml      # Nginx config as K8s ConfigMap
├── monitoring/
│   ├── docker-compose.yml  # Graphite + Grafana + Nagios stack
│   ├── nagios/
│   │   └── hosts.cfg       # Nagios host/service definitions
│   └── grafana/
│       └── provisioning/
│           ├── datasources/
│           │   └── datasources.yaml      # Graphite datasource
│           └── dashboards/
│               ├── dashboards.yaml       # Dashboard provider config
│               └── abc-dashboard.json    # Pre-built monitoring dashboard
└── README.md               # This file
```

---

## Prerequisites

Install the following tools before beginning:

| Tool | Version | Install |
|------|---------|---------|
| Docker | 24+ | https://docs.docker.com/get-docker/ |
| Docker Compose | 2.0+ | Included with Docker Desktop |
| kubectl | 1.28+ | https://kubernetes.io/docs/tasks/tools/ |
| Minikube (local K8s) | 1.32+ | https://minikube.sigs.k8s.io/docs/start/ |
| Jenkins | LTS | https://www.jenkins.io/download/ |
| Git | 2.40+ | https://git-scm.com/ |

---

## Step 1 — Run Locally

Open any HTML file directly in your browser, or serve locally:

```bash
# Using Python
python -m http.server 5500

# Or using npx serve
npx serve .
```

Open: **http://localhost:5500/index.html**

Verify all 6 pages load correctly:
- http://localhost:5500/index.html
- http://localhost:5500/about.html
- http://localhost:5500/services.html
- http://localhost:5500/careers.html
- http://localhost:5500/contact.html
- http://localhost:5500/gallery.html

---

## Step 2 — Docker Build & Run

### Build the Docker Image

```bash
# Build image tagged with version
docker build -t abc-technologies:1.0 -t abc-technologies:latest .

# Verify image was created
docker images | grep abc-technologies
```

### Run the Container

```bash
# Run container on port 8080
docker run -d \
  --name abc-website \
  --restart unless-stopped \
  -p 8080:80 \
  abc-technologies:latest

# Verify container is running
docker ps | grep abc-website
```

### Access the Website

Open: **http://localhost:8080/index.html**

### Check Container Logs

```bash
docker logs abc-website
docker logs -f abc-website   # Follow logs
```

### Verify Health

```bash
curl http://localhost:8080/health
# Expected: {"status":"UP","service":"abc-technologies-website"}
```

### Stop the Container

```bash
docker stop abc-website
docker rm abc-website
```

### (Optional) Push to Docker Hub

```bash
docker tag abc-technologies:latest YOUR_DOCKERHUB_USERNAME/abc-technologies:latest
docker push YOUR_DOCKERHUB_USERNAME/abc-technologies:latest
```

---

## Step 3 — Jenkins CI/CD Pipeline

### 3.1 Prerequisites
- Jenkins LTS installed and running
- Docker installed on the Jenkins agent
- Docker daemon accessible from Jenkins (add `jenkins` user to `docker` group):

```bash
sudo usermod -aG docker jenkins
sudo systemctl restart jenkins
```

### 3.2 Create Jenkins Job

1. Open Jenkins → **New Item**
2. Enter name: `abc-technologies-website`
3. Select **Pipeline** → Click **OK**
4. Under **Pipeline** section:
   - Definition: `Pipeline script from SCM`
   - SCM: `Git`
   - Repository URL: `YOUR_GITHUB_REPO_URL`
   - Branch: `*/main`
   - Script Path: `Jenkinsfile`
5. Click **Save**

### 3.3 Run the Pipeline

Click **Build Now** and monitor each stage:

| Stage | Action |
|-------|--------|
| Checkout | Pulls code from Git |
| Validate | Checks all 6 HTML files exist |
| Build Docker Image | `docker build -t abc-technologies:BUILD_NUMBER` |
| Stop Old Container | Removes previous deployment |
| Deploy Container | Runs new container on port 8080 |
| Smoke Test | Tests HTTP 200 on all 6 pages |

### 3.4 View Build Results

- **Console Output**: Shows each stage in detail
- **Build Status**: Blue (pass) / Red (fail)
- **Website**: http://localhost:8080 after successful build

---

## Step 4 — Kubernetes Deployment

### 4.1 Start Minikube (Local)

```bash
# Start minikube
minikube start --driver=docker

# Verify cluster is running
kubectl cluster-info
kubectl get nodes
```

### 4.2 Load Docker Image into Minikube

```bash
# Load the image directly (no registry needed)
minikube image load abc-technologies:latest

# Verify image is available
minikube image list | grep abc-technologies
```

### 4.3 Apply Kubernetes Manifests

```bash
# Apply in order: ConfigMap → Deployment → Service
kubectl apply -f kubernetes/configmap.yaml
kubectl apply -f kubernetes/deployment.yaml
kubectl apply -f kubernetes/service.yaml

# Verify resources created
kubectl get configmap abc-nginx-config
kubectl get deployment abc-technologies
kubectl get service abc-technologies-service
kubectl get pods -l app=abc-technologies
```

### 4.4 Wait for Pods to be Ready

```bash
# Watch pods come up
kubectl get pods -l app=abc-technologies -w

# Check rollout status
kubectl rollout status deployment/abc-technologies
```

Expected output:
```
NAME                                READY   STATUS    RESTARTS   AGE
abc-technologies-6d6f84d9b8-abc12   1/1     Running   0          30s
abc-technologies-6d6f84d9b8-def34   1/1     Running   0          30s
abc-technologies-6d6f84d9b8-ghi56   1/1     Running   0          30s
```

### 4.5 Access the Website

```bash
# Get the minikube node IP and access
minikube service abc-technologies-service --url
# OR
curl http://$(minikube ip):30080/index.html
```

Open in browser: **http://MINIKUBE_IP:30080**

### 4.6 Useful K8s Commands

```bash
# View pod logs
kubectl logs -l app=abc-technologies

# Describe a pod
kubectl describe pod -l app=abc-technologies

# Execute into a pod
kubectl exec -it PODNAME -- /bin/sh

# Scale deployment
kubectl scale deployment abc-technologies --replicas=5

# Update image (triggers rolling update)
kubectl set image deployment/abc-technologies abc-website=abc-technologies:2.0
```

---

## Step 5 — Monitoring Stack

### 5.1 Start the Monitoring Stack

```bash
cd monitoring/
docker-compose up -d

# Verify all containers are running
docker-compose ps
```

Expected services:
| Service | Port | URL |
|---------|------|-----|
| Graphite Web UI | 8081 | http://localhost:8081 |
| Grafana | 3000 | http://localhost:3000 |
| Nagios | 8080 | http://localhost:8080/nagios |
| Nginx Exporter | 9113 | http://localhost:9113/metrics |

### 5.2 Stop the Monitoring Stack

```bash
docker-compose down
# To also remove volumes:
docker-compose down -v
```

---

## Step 6 — Grafana Dashboard

### 6.1 Login to Grafana

1. Open http://localhost:3000
2. Login: **admin / admin** (change on first login)

### 6.2 Import Dashboard (Manual)

If not auto-provisioned:

1. Click **Dashboards** → **Import**
2. Upload `monitoring/grafana/provisioning/dashboards/abc-dashboard.json`
3. Select **Graphite** as the datasource
4. Click **Import**

### 6.3 Dashboard Panels

The dashboard includes these panels:

| Panel | Metric | Purpose |
|-------|--------|---------|
| HTTP Availability | nagios.*. availability | 1=UP, 0=DOWN |
| CPU Usage | servers.*.cpu.user | CPU utilization % |
| Memory Usage | servers.*.memory.percent_used | RAM utilization % |
| System Uptime | servers.*.uptime | Uptime in seconds |
| HTTP Response Time | nginx.*.response_time | Latency in ms |
| Active Connections | nginx.*.active_connections | Concurrent connections |
| CPU Over Time | Time series chart | CPU trend |
| Memory Over Time | Time series chart | Memory trend |
| Network In/Out | servers.*.network.eth0.* | Bandwidth Bps |
| HTTP Requests/s | nginx.*.requests_per_second | Throughput |
| HTTP Availability Timeline | nagios.*.availability | Uptime history |
| Uptime Timeline | servers.*.uptime | Uptime history |

### 6.4 Add Graphite Datasource (if not auto-provisioned)

1. Settings → Data Sources → Add new
2. Type: **Graphite**
3. URL: `http://graphite:80` (if inside Docker network) or `http://localhost:8081` (if external)
4. Click **Save & Test** → Should show "Data source is working"

---

## Step 7 — Nagios Monitoring

### 7.1 Access Nagios

1. Open http://localhost:8080/nagios
2. Login: **nagiosadmin / nagios**

### 7.2 Verify Hosts & Services

Navigate to:
- **Current Status** → **Hosts**: Should show `abc-website-host` and `abc-docker-container` as **UP**
- **Current Status** → **Services**: Should show HTTP checks as **OK**

### 7.3 Expected Nagios Status

| Host | Status |
|------|--------|
| abc-website-host | **UP** (green) |
| abc-docker-container | **UP** (green) |
| abc-k8s-node | **UP** (green) |

| Service | Status |
|---------|--------|
| HTTP - Website (Docker :8080) | **OK** |
| HTTP - About Page (:8080) | **OK** |
| HTTP - Services Page (:8080) | **OK** |
| HTTP - Careers Page (:8080) | **OK** |
| HTTP - Health Endpoint | **OK** |
| HTTP Response Time | **OK** |
| PING - Host Alive | **OK** |
| SSH - Port 22 | **OK** |

### 7.4 Force a Service Check

To immediately check without waiting for interval:
1. Click a service → **Re-schedule the next check of this service**
2. Check time: now
3. Click **Commit**

---

## Step 8 — Graphite Metrics

### 8.1 Access Graphite Web UI

Open: **http://localhost:8081**

### 8.2 Send Test Metrics

```bash
# Send a test metric via Carbon (plaintext protocol)
# Format: <metric_path> <value> <timestamp>
echo "nginx.abc-website.active_connections 42 $(date +%s)" | nc -q1 localhost 2003

echo "servers.abc-website-host.cpu.user 23.5 $(date +%s)" | nc -q1 localhost 2003

echo "servers.abc-website-host.memory.percent_used 45.2 $(date +%s)" | nc -q1 localhost 2003

echo "servers.abc-website-host.uptime 86400 $(date +%s)" | nc -q1 localhost 2003

echo "nagios.abc-website-host.HTTP___Website__Docker__8080_.availability 1 $(date +%s)" | nc -q1 localhost 2003
```

### 8.3 Send Metrics via Bash Loop (Simulate Live Data)

```bash
while true; do
    # Get CPU from /proc/stat
    CPU_IDLE=$(top -bn1 | grep "Cpu(s)" | awk '{print $8}' | cut -d'%' -f1 2>/dev/null || echo "20")
    CPU_USED=$(echo "100 - $CPU_IDLE" | bc 2>/dev/null || echo "30")

    # Get memory from /proc/meminfo
    MEM_TOTAL=$(grep MemTotal /proc/meminfo | awk '{print $2}')
    MEM_AVAIL=$(grep MemAvailable /proc/meminfo | awk '{print $2}')
    MEM_USED_PCT=$(echo "scale=1; (($MEM_TOTAL - $MEM_AVAIL) * 100) / $MEM_TOTAL" | bc)

    # Get uptime in seconds
    UPTIME=$(cat /proc/uptime | awk '{print int($1)}')

    # Nginx active connections (from stub_status)
    ACTIVE_CONN=$(curl -s http://localhost:8080/nginx_status 2>/dev/null | grep "Active connections" | awk '{print $3}' || echo "1")

    TS=$(date +%s)

    {
        echo "servers.abc-website-host.cpu.user $CPU_USED $TS"
        echo "servers.abc-website-host.memory.percent_used $MEM_USED_PCT $TS"
        echo "servers.abc-website-host.uptime $UPTIME $TS"
        echo "nginx.abc-website.active_connections $ACTIVE_CONN $TS"
        echo "nginx.abc-website.requests_per_second 5 $TS"
        echo "nagios.abc-website-host.HTTP___Website__Docker__8080_.availability 1 $TS"
    } | nc -q1 localhost 2003

    echo "Metrics sent at $(date)"
    sleep 30
done
```

### 8.4 View Metrics in Graphite

1. Open http://localhost:8081
2. In the **Metric Browser** on the left, expand:
   - `servers` → `abc-website-host` → `cpu`
   - `nginx` → `abc-website`
   - `nagios` → `abc-website-host`
3. Click a metric to graph it in the right panel

---

## Submission Links

| # | Item | Link |
|---|------|------|
| 1 | GitHub Repository | `https://github.com/YOUR_USERNAME/RegisterNumber-DevOps-Project` |
| 2 | Jenkins Build URL | `http://localhost:8080/job/abc-technologies-website/` (screenshot if local) |
| 3 | Docker Hub Repository | `https://hub.docker.com/r/YOUR_USERNAME/abc-technologies` (optional) |
| 4 | Application URL | `http://localhost:8080` (Docker) or `http://MINIKUBE_IP:30080` (K8s) |
| 5 | Grafana Dashboard | Screenshot from http://localhost:3000 |
| 6 | Nagios Monitoring | Screenshot from http://localhost:8080/nagios |
| 7 | Graphite Metrics | Screenshot from http://localhost:8081 |

---

## Final Checklist

- [ ] GitHub repository is accessible and all source code pushed
- [ ] Jenkins build completed successfully (all 6 stages green)
- [ ] Docker image `abc-technologies:latest` created successfully
- [ ] Docker container is running (`docker ps | grep abc-website`)
- [ ] Kubernetes pods are in **Running** state (`kubectl get pods`)
- [ ] Kubernetes service is created (`kubectl get svc abc-technologies-service`)
- [ ] Website accessible in browser (http://localhost:8080 or K8s NodePort)
- [ ] All 6 pages render correctly (Home, About, Services, Careers, Contact, Gallery)
- [ ] Nagios displays Host as **UP** and HTTP services as **OK**
- [ ] Graphite is receiving metrics (visible in Web UI)
- [ ] Grafana dashboard displays CPU, Memory, Network, HTTP Availability, Uptime
- [ ] Documentation contains screenshots of every implementation step
- [ ] All required links included in the report

---

## Quick Reference Commands

```bash
# Docker
docker build -t abc-technologies:latest .
docker run -d -p 8080:80 --name abc-website abc-technologies:latest
docker ps
docker stop abc-website && docker rm abc-website

# Kubernetes
kubectl apply -f kubernetes/
kubectl get pods,svc,deploy -l app=abc-technologies
kubectl rollout status deployment/abc-technologies
minikube service abc-technologies-service --url

# Monitoring
cd monitoring && docker-compose up -d
docker-compose ps
docker-compose logs -f

# Send test metric to Graphite
echo "nginx.abc-website.active_connections 10 $(date +%s)" | nc -q1 localhost 2003
```

---

*ABC Technologies DevOps Project — Maintained by the Engineering Team*
