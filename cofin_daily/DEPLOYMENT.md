# 🚀 CoFin Daily Deployment Guide

Complete step-by-step guide to deploy CoFin Daily on Oracle Cloud with **$0 cost**.

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [Get API Keys](#get-api-keys)
3. [Oracle Cloud Setup](#oracle-cloud-setup)
4. [Configure DNS](#configure-dns)
5. [Deploy Infrastructure with Terraform](#deploy-infrastructure-with-terraform)
6. [Deploy Application to Kubernetes](#deploy-application-to-kubernetes)
7. [Configure SSL Certificates](#configure-ssl-certificates)
8. [Verify Deployment](#verify-deployment)
9. [Setup CI/CD](#setup-cicd)
10. [Troubleshooting](#troubleshooting)

---

## Prerequisites

### Required Accounts (All FREE!)
- ✅ Oracle Cloud account
- ✅ GitHub account
- ✅ Docker Hub account
- ✅ Domain (use Duck DNS for free subdomain)

### Required Software
```bash
# Install Terraform
brew install terraform  # macOS
# or
sudo apt-get install terraform  # Ubuntu

# Install kubectl
brew install kubectl  # macOS
# or
sudo apt-get install kubectl  # Ubuntu

# Install Git
brew install git  # macOS
# or
sudo apt-get install git  # Ubuntu
```

---

## Get API Keys

### 1. Finnhub API (FREE)
1. Visit https://finnhub.io/register
2. Sign up with your email
3. Copy your API key from dashboard
4. Free tier: Real-time WebSocket access for stocks, forex, crypto

### 2. CoinGecko API (FREE)
1. Visit https://www.coingecko.com/en/api/pricing
2. Click "Create Free Account"
3. Verify email
4. Go to Developer Dashboard
5. Generate API key
6. Free tier: 30 calls/minute

### 3. Alpha Vantage (OPTIONAL - FREE)
1. Visit https://www.alphavantage.co/support/#api-key
2. Enter email
3. Copy API key
4. Free tier: 25 requests/day

---

## Oracle Cloud Setup

### Step 1: Create Account
1. Visit https://oracle.com/cloud/free
2. Sign up for Always Free account
3. Verify email and phone
4. Complete profile

### Step 2: Generate API Key
```bash
# Create OCI directory
mkdir -p ~/.oci

# Generate key pair
openssl genrsa -out ~/.oci/oci_api_key.pem 2048
openssl rsa -pubout -in ~/.oci/oci_api_key.pem -out ~/.oci/oci_api_key_public.pem

# Set permissions
chmod 600 ~/.oci/oci_api_key.pem
```

### Step 3: Add Public Key to Oracle Cloud
1. Login to Oracle Cloud Console
2. Click profile icon → User Settings
3. Click "API Keys" → "Add API Key"
4. Upload `~/.oci/oci_api_key_public.pem`
5. Copy the configuration file preview (contains OCID values)

### Step 4: Get Required OCIDs
```bash
# From Oracle Cloud Console:
# 1. Tenancy OCID: Profile → Tenancy → Copy OCID
# 2. User OCID: Profile → User Settings → Copy OCID
# 3. Fingerprint: From API Key section after upload
# 4. Compartment OCID: Identity → Compartments → Copy OCID
```

---

## Configure DNS

### Option 1: Duck DNS (FREE)
1. Visit https://www.duckdns.org
2. Login with any method
3. Create subdomain: `cofin_daily.duckdns.org`
4. Get your IP after Terraform deployment
5. Update Duck DNS with IP

### Option 2: Custom Domain
1. Buy domain from Namecheap, Google Domains, etc.
2. Add A record pointing to your server IP
3. Example:
   ```
   Type: A
   Name: cofin_daily
   Value: <your-server-ip>
   TTL: 300
   ```

---

## Deploy Infrastructure with Terraform

### Step 1: Clone Repository
```bash
git clone https://github.com/gitvinoth/cofin_daily.git
cd cofin_daily
```

### Step 2: Configure Terraform Variables
```bash
cd infrastructure/terraform

# Copy example file
cp terraform.tfvars.example terraform.tfvars

# Edit with your values
nano terraform.tfvars
```

Example `terraform.tfvars`:
```hcl
tenancy_ocid     = "ocid1.tenancy.oc1..aaa..."
user_ocid        = "ocid1.user.oc1..aaa..."
fingerprint      = "aa:bb:cc:dd:ee:ff:00:11:22:33:44:55:66:77:88:99"
private_key_path = "~/.oci/oci_api_key.pem"
region           = "us-ashburn-1"
compartment_id   = "ocid1.compartment.oc1..aaa..."
ssh_public_key_path = "~/.ssh/id_rsa.pub"
```

### Step 3: Deploy Infrastructure
```bash
# Initialize Terraform
terraform init

# Preview changes
terraform plan

# Deploy (takes ~10 minutes)
terraform apply

# Save outputs
terraform output > ~/cofin_daily-infrastructure.txt

# Get public IP
export SERVER_IP=$(terraform output -raw instance_public_ip)
echo "Your server IP: $SERVER_IP"
```

### Step 4: Update DNS
```bash
# Update Duck DNS or your DNS provider with $SERVER_IP
# Wait 5-10 minutes for DNS propagation
```

### Step 5: Verify Infrastructure
```bash
# SSH to server
ssh ubuntu@$SERVER_IP

# Check k3s is running
sudo k3s kubectl get nodes

# Exit SSH
exit
```

---

## Deploy Application to Kubernetes

### Step 1: Get Kubeconfig
```bash
# Copy kubeconfig from server
scp ubuntu@$SERVER_IP:/home/ubuntu/.kube/config ~/.kube/config

# Verify connection
kubectl get nodes
```

### Step 2: Configure Secrets
```bash
# Create API keys secret
kubectl create secret generic api-keys \
  --from-literal=FINNHUB_API_KEY=your_finnhub_key \
  --from-literal=COINGECKO_API_KEY=your_coingecko_key \
  --from-literal=ALPHA_VANTAGE_API_KEY=your_alphavantage_key \
  --from-literal=JWT_SECRET=$(openssl rand -base64 32) \
  --from-literal=POSTGRES_PASSWORD=$(openssl rand -base64 24) \
  -n cofin_daily
```

### Step 3: Update Image Names
```bash
# Edit deployment files to use your Docker Hub username
cd infrastructure/kubernetes/deployments

# Replace 'yourdockerhubusername' with your actual username
sed -i 's/yourdockerhubusername/YOUR_DOCKERHUB_USERNAME/g' *.yaml
```

### Step 4: Update Domain in Ingress
```bash
cd ../ingress

# Edit ingress.yaml
nano ingress.yaml

# Replace 'cofindaily.yourdomain.com' with your actual domain
# Also update email in ClusterIssuer for Let's Encrypt
```

### Step 5: Deploy All Components
```bash
# From project root
cd infrastructure/kubernetes

# Deploy namespace
kubectl apply -f namespaces/

# Deploy databases
kubectl apply -f deployments/postgres.yaml
kubectl apply -f deployments/redis.yaml

# Wait for databases to be ready
kubectl wait --for=condition=ready pod -l app=postgres -n cofin_daily --timeout=300s
kubectl wait --for=condition=ready pod -l app=redis -n cofin_daily --timeout=300s

# Deploy application
kubectl apply -f deployments/backend.yaml
kubectl apply -f deployments/frontend.yaml
kubectl apply -f deployments/data-ingestor.yaml

# Deploy monitoring
kubectl apply -f monitoring/

# Deploy ingress
kubectl apply -f ingress/

# Check deployment status
kubectl get pods -n cofin_daily
```

---

## Configure SSL Certificates

### Step 1: Verify Cert-Manager
```bash
kubectl get pods -n cert-manager
```

### Step 2: SSL Certificate Auto-Issue
```bash
# Cert-manager will automatically request certificate from Let's Encrypt
# This takes 2-5 minutes

# Check certificate status
kubectl get certificate -n cofin_daily
kubectl describe certificate cofin_daily-tls -n cofin_daily

# Wait for "Certificate is up to date and has not expired"
```

### Step 3: Verify HTTPS
```bash
# Test HTTPS connection
curl -I https://cofindaily.yourdomain.com

# Should return: HTTP/2 200
```

---

## Verify Deployment

### Check All Pods Running
```bash
kubectl get pods -n cofin_daily

# All pods should show STATUS: Running
```

### Check Services
```bash
kubectl get services -n cofin_daily

# Backend, Frontend, Postgres, Redis should all be listed
```

### Check Ingress
```bash
kubectl get ingress -n cofin_daily

# Should show your domain with external IP
```

### Test Endpoints
```bash
# Frontend
curl https://cofindaily.yourdomain.com

# Backend health
curl https://cofindaily.yourdomain.com/api/health

# Grafana (login: admin/admin)
open https://cofindaily.yourdomain.com/grafana

# Prometheus
open https://cofindaily.yourdomain.com/prometheus
```

### Check Logs
```bash
# Backend logs
kubectl logs -f deployment/backend -n cofin_daily

# Data ingestor logs
kubectl logs -f deployment/data-ingestor -n cofin_daily

# Frontend logs
kubectl logs -f deployment/frontend -n cofin_daily
```

---

## Setup CI/CD

### Step 1: Build and Push Docker Images
```bash
# Login to Docker Hub
docker login

# Build and push backend
cd backend
docker build -t YOUR_DOCKERHUB_USERNAME/cofin_daily-backend:latest .
docker push YOUR_DOCKERHUB_USERNAME/cofin_daily-backend:latest

# Build and push frontend
cd ../frontend
docker build -t YOUR_DOCKERHUB_USERNAME/cofin_daily-frontend:latest .
docker push YOUR_DOCKERHUB_USERNAME/cofin_daily-frontend:latest

# Build and push data-ingestor
cd ../data-ingestor
docker build -t YOUR_DOCKERHUB_USERNAME/cofin_daily-data-ingestor:latest .
docker push YOUR_DOCKERHUB_USERNAME/cofin_daily-data-ingestor:latest
```

### Step 2: Configure GitHub Secrets
1. Go to GitHub repository → Settings → Secrets and variables → Actions
2. Add the following secrets:

```
DOCKER_USERNAME: your_dockerhub_username
DOCKER_PASSWORD: your_dockerhub_password
KUBE_CONFIG: (base64 encoded kubeconfig)
```

To get base64 encoded kubeconfig:
```bash
cat ~/.kube/config | base64
```

### Step 3: Push to GitHub
```bash
git add .
git commit -m "Initial deployment"
git push origin main

# GitHub Actions will automatically:
# 1. Run tests
# 2. Build Docker images
# 3. Push to Docker Hub
# 4. Deploy to Kubernetes
```

---

## Troubleshooting

### Pods Not Starting
```bash
# Check pod details
kubectl describe pod <pod-name> -n cofin_daily

# Check logs
kubectl logs <pod-name> -n cofin_daily

# Common issues:
# 1. Image pull errors → Check Docker Hub credentials
# 2. CrashLoopBackOff → Check environment variables
# 3. Pending → Check resources available
```

### Database Connection Issues
```bash
# Test PostgreSQL connection
kubectl exec -it deployment/postgres -n cofin_daily -- psql -U cofin_daily -d cofin_daily

# Test Redis connection
kubectl exec -it deployment/redis -n cofin_daily -- redis-cli ping
```

### SSL Certificate Issues
```bash
# Check cert-manager logs
kubectl logs -n cert-manager deployment/cert-manager

# Check certificate challenges
kubectl get challenges -n cofin_daily
kubectl describe challenges -n cofin_daily

# Common issues:
# 1. DNS not propagated → Wait longer
# 2. Port 80/443 blocked → Check firewall
# 3. Rate limit → Let's Encrypt has rate limits
```

### Ingress Not Working
```bash
# Check ingress controller
kubectl get pods -n ingress-nginx

# Check ingress logs
kubectl logs -n ingress-nginx deployment/ingress-nginx-controller

# Test without SSL
curl http://$SERVER_IP
```

### Application Errors
```bash
# Check backend logs for errors
kubectl logs -f deployment/backend -n cofin_daily --tail=100

# Check if API keys are set
kubectl get secret api-keys -n cofin_daily -o yaml

# Restart deployment
kubectl rollout restart deployment/backend -n cofin_daily
```

---

## Maintenance

### Update Application
```bash
# Update Docker images
docker build -t YOUR_DOCKERHUB_USERNAME/cofin_daily-backend:v2 .
docker push YOUR_DOCKERHUB_USERNAME/cofin_daily-backend:v2

# Update Kubernetes
kubectl set image deployment/backend backend=YOUR_DOCKERHUB_USERNAME/cofin_daily-backend:v2 -n cofin_daily

# Or use rolling update
kubectl rollout restart deployment/backend -n cofin_daily
```

### Backup Database
```bash
# Backup PostgreSQL
kubectl exec deployment/postgres -n cofin_daily -- pg_dump -U cofin_daily cofin_daily > backup.sql

# Restore
cat backup.sql | kubectl exec -i deployment/postgres -n cofin_daily -- psql -U cofin_daily cofin_daily
```

### Monitor Resources
```bash
# Check resource usage
kubectl top nodes
kubectl top pods -n cofin_daily

# View Grafana dashboards
open https://cofindaily.yourdomain.com/grafana
```

---

## 🎉 Congratulations!

Your CoFin Daily Real-Time Financial Analytics Platform is now live!

**Access your application at: https://cofindaily.yourdomain.com**

**Monitoring**: https://cofindaily.yourdomain.com/grafana

**Total Cost: $0/month** ✅

---

## Need Help?

- 📖 Check main README.md
- 🐛 Open GitHub Issue
- 💬 Join Discord community
- 📧 Email: support@cofin_daily.com
