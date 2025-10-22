# 🍎 CoFin Daily - Complete Mac Setup Guide (Zero to Deployed)

**One page. Everything you need. Copy-paste commands.**

---

## 📋 Overview - What We'll Do

1. ✅ Install required tools (15 minutes)
2. ✅ Get free API keys (5 minutes)  
3. ✅ Download and setup project (2 minutes)
4. ✅ Test locally (5 minutes)
5. ✅ Push to GitHub (5 minutes)
6. ✅ Deploy to Oracle Cloud (30 minutes)

**Total Time: ~1 hour**  
**Total Cost: $0**

---

## 🛠️ PART 1: Install Everything (15 minutes)

Open **Terminal** (Cmd+Space, type "Terminal")

### Step 1: Install Homebrew (Mac Package Manager)

```bash
# Install Homebrew
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Add to PATH (copy the commands Homebrew shows you, usually these):
echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
eval "$(/opt/homebrew/bin/brew shellenv)"

# Verify
brew --version
```

### Step 2: Install Git

```bash
brew install git

# Configure Git
git config --global user.name "Vinoth"
git config --global user.email "your-email@example.com"  # Use your real email

# Verify
git --version
```

### Step 3: Install Docker Desktop

```bash
# Install Docker Desktop for Mac
brew install --cask docker

# Open Docker Desktop (it will appear in Applications)
open -a Docker

# Wait for Docker to start (you'll see whale icon in menu bar)
# Then verify (wait 30 seconds after opening):
docker --version
docker-compose --version
```

**⚠️ IMPORTANT**: Docker Desktop must be running (whale icon in top menu bar)

### Step 4: Install Terraform (for production deployment)

```bash
brew tap hashicorp/tap
brew install hashicorp/tap/terraform

# Verify
terraform --version
```

### Step 5: Install kubectl (for Kubernetes)

```bash
brew install kubectl

# Verify
kubectl version --client
```

**✅ All tools installed!** Take a 2-minute break ☕

---

## 🔑 PART 2: Get Free API Keys (5 minutes)

### API Key 1: Finnhub (Real-time stock/crypto data)

1. Open: https://finnhub.io/register
2. Sign up with email
3. Verify email
4. Go to dashboard: https://finnhub.io/dashboard
5. Copy your API key (it looks like: `abcd1234efgh5678`)
6. **Save it somewhere** - you'll need it soon

### API Key 2: CoinGecko (Crypto market data)

1. Open: https://www.coingecko.com/en/api/pricing
2. Click "Demo API" or "Create Free Account"
3. Verify email
4. Go to: https://www.coingecko.com/en/developers/dashboard
5. Generate API key
6. **Save it somewhere**

**✅ Got your API keys!** Keep them handy.

---

## 📦 PART 3: Download & Setup Project (2 minutes)

```bash
# Create workspace folder
cd ~
mkdir projects
cd projects

# Download the project (you have it in /mnt/user-data/outputs/)
# If you downloaded the zip, unzip it
# Otherwise, we'll create it from scratch

# For now, let's assume you have the cofin_daily folder
# Copy the entire cofin_daily folder to ~/projects/

# Navigate to project
cd ~/projects/cofin_daily
ls -la

# You should see: README.md, docker-compose.yml, backend/, frontend/, etc.
```

### Create Environment File

```bash
# Copy example environment file
cp .env.example .env

# Edit it with your API keys
nano .env

# In nano editor, update these lines:
# FINNHUB_API_KEY=paste_your_finnhub_key_here
# COINGECKO_API_KEY=paste_your_coingecko_key_here

# Press Ctrl+X, then Y, then Enter to save
```

**✅ Project configured!**

---

## 🧪 PART 4: Test Locally (5 minutes)

```bash
# Make sure you're in the project directory
cd ~/projects/cofin_daily

# Make sure Docker Desktop is running (check menu bar for whale icon)

# Start all services
docker-compose up -d

# Wait 1-2 minutes for everything to start
# Check status
docker-compose ps

# You should see these running:
# - cofin_daily-postgres
# - cofin_daily-redis
# - cofin_daily-backend
# - cofin_daily-frontend
# - cofin_daily-data-ingestor
# - cofin_daily-prometheus
# - cofin_daily-grafana

# View logs (optional)
docker-compose logs -f backend

# Press Ctrl+C to stop viewing logs
```

### Test Your Local Application

Open in browser:
- **Frontend**: http://localhost:3000
- **Backend Health**: http://localhost:8000/health
- **Grafana**: http://localhost:3001 (username: admin, password: admin)

**See real-time financial data? Success! 🎉**

### Stop Services (when done testing)

```bash
docker-compose down
```

**✅ Local testing complete!**

---

## 🚀 PART 5: Push to GitHub (5 minutes)

### Step 1: Create GitHub Repository

1. Open: https://github.com/new
2. Repository name: `cofin_daily`
3. Description: "CoFin Daily - Real-Time Financial Analytics Platform"
4. **Keep it Public** (or Private if you prefer)
5. **DO NOT** initialize with README (we already have one)
6. Click "Create repository"

### Step 2: Generate Personal Access Token

1. Go to: https://github.com/settings/tokens/new
2. Note: "CoFin Daily Deployment"
3. Expiration: 90 days (or longer)
4. Select scopes:
   - ✅ repo (all)
   - ✅ workflow
   - ✅ write:packages
5. Click "Generate token"
6. **COPY THE TOKEN** - you can't see it again!
7. Save it somewhere safe

### Step 3: Push to GitHub

```bash
cd ~/projects/cofin_daily

# Initialize Git
git init
git branch -M main

# Add all files
git add .

# Create first commit
git commit -m "Initial commit - CoFin Daily Real-Time Financial Platform"

# Add GitHub remote
git remote add origin https://github.com/gitvinoth/cofin_daily.git

# Push to GitHub
git push -u origin main

# When prompted:
# Username: gitvinoth
# Password: <paste-your-personal-access-token>
```

**✅ Code is on GitHub!** Check: https://github.com/gitvinoth/cofin_daily

---

## 🌐 PART 6: Deploy to Production (30 minutes)

### Option A: Quick Deploy (Using Oracle Cloud Free Tier)

#### Step 1: Create Oracle Cloud Account

1. Go to: https://www.oracle.com/cloud/free/
2. Click "Start for free"
3. Fill out form (use real info)
4. Verify email and phone
5. Add payment method (won't be charged on free tier)
6. Complete verification

**⏰ Wait for account approval (usually instant, max 1 hour)**

#### Step 2: Setup Oracle Cloud CLI Keys

```bash
# Create OCI directory
mkdir -p ~/.oci

# Generate API key pair
openssl genrsa -out ~/.oci/oci_api_key.pem 2048
openssl rsa -pubout -in ~/.oci/oci_api_key.pem -out ~/.oci/oci_api_key_public.pem

# Set permissions
chmod 600 ~/.oci/oci_api_key.pem

# View public key (you'll need this)
cat ~/.oci/oci_api_key_public.pem
```

#### Step 3: Add API Key to Oracle Cloud

1. Login to: https://cloud.oracle.com/
2. Click your profile icon (top right)
3. Click "User Settings"
4. Click "API Keys" (left menu)
5. Click "Add API Key"
6. Select "Paste Public Key"
7. Paste the content from `cat ~/.oci/oci_api_key_public.pem`
8. Click "Add"
9. **COPY the Configuration File Preview** - save it!

It looks like:
```
[DEFAULT]
user=ocid1.user.oc1..aaa...
fingerprint=aa:bb:cc:...
tenancy=ocid1.tenancy.oc1..aaa...
region=us-ashburn-1
key_file=~/.oci/oci_api_key.pem
```

#### Step 4: Get Your Compartment OCID

1. In Oracle Cloud Console
2. Menu → Identity & Security → Compartments
3. Click your compartment (usually named same as your account)
4. Copy the OCID (starts with `ocid1.compartment.oc1..`)

#### Step 5: Generate SSH Key (for VM access)

```bash
# Generate SSH key
ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa -N ""

# This creates:
# ~/.ssh/id_rsa (private key)
# ~/.ssh/id_rsa.pub (public key)
```

#### Step 6: Configure Terraform

```bash
cd ~/projects/cofin_daily/infrastructure/terraform

# Copy example config
cp terraform.tfvars.example terraform.tfvars

# Edit with your values
nano terraform.tfvars

# Update these values (from your Oracle Cloud config):
# tenancy_ocid     = "ocid1.tenancy.oc1..xxx"     # From config file
# user_ocid        = "ocid1.user.oc1..xxx"        # From config file
# fingerprint      = "aa:bb:cc:dd:..."            # From config file
# region           = "us-ashburn-1"                # From config file or choose
# compartment_id   = "ocid1.compartment.oc1..xxx" # From step 4

# Save: Ctrl+X, Y, Enter
```

#### Step 7: Deploy Infrastructure

```bash
cd ~/projects/cofin_daily/infrastructure/terraform

# Initialize Terraform
terraform init

# Preview what will be created
terraform plan

# Deploy! (takes ~10 minutes)
terraform apply

# Type 'yes' when prompted

# ⏰ Wait for completion...
# Save the output - it has your server IP!
```

**✅ Infrastructure deployed!** Copy the server IP address.

#### Step 8: Setup DNS (Free Option)

**Option: Duck DNS (Free subdomain)**

1. Go to: https://www.duckdns.org/
2. Login with any method (Google, GitHub, etc)
3. Enter a subdomain: `cofindaily` (or any name you want)
4. In the "current ip" field, paste your server IP from Terraform output
5. Click "Add domain"
6. Your domain is now: `cofindaily.duckdns.org`

**⏰ Wait 5 minutes for DNS propagation**

#### Step 9: Get Kubeconfig

```bash
# Get server IP from Terraform output
cd ~/projects/cofin_daily/infrastructure/terraform
export SERVER_IP=$(terraform output -raw instance_public_ip)
echo $SERVER_IP

# Copy kubeconfig from server
scp ubuntu@$SERVER_IP:/home/ubuntu/.kube/config ~/.kube/config

# If ~/.kube doesn't exist:
mkdir -p ~/.kube

# Try again:
scp ubuntu@$SERVER_IP:/home/ubuntu/.kube/config ~/.kube/config

# Verify connection
kubectl get nodes

# Should show: STATUS = Ready
```

#### Step 10: Update Domain in Kubernetes

```bash
cd ~/projects/cofin_daily

# Update ingress with your domain
nano infrastructure/kubernetes/ingress/ingress.yaml

# Find all instances of: cofindaily.yourdomain.com
# Replace with: cofindaily.duckdns.org (or your domain)
# Also update email for Let's Encrypt

# Save: Ctrl+X, Y, Enter
```

#### Step 11: Create Secrets

```bash
# Create namespace first
kubectl create namespace cofin-daily

# Create API keys secret
kubectl create secret generic api-keys \
  --from-literal=FINNHUB_API_KEY=your_finnhub_key_here \
  --from-literal=COINGECKO_API_KEY=your_coingecko_key_here \
  --from-literal=JWT_SECRET=$(openssl rand -base64 32) \
  --from-literal=POSTGRES_PASSWORD=$(openssl rand -base64 24) \
  -n cofin-daily
```

#### Step 12: Update Docker Images

```bash
cd ~/projects/cofin_daily/infrastructure/kubernetes/deployments

# You need to build and push Docker images first
# Or use placeholder for now

# For quick setup, we'll build locally and push

# Install Docker Hub account first (if you don't have):
# https://hub.docker.com/signup

# Login to Docker Hub
docker login
# Enter your Docker Hub username and password

# Build and push images
cd ~/projects/cofin_daily

# Backend
cd backend
docker build -t YOUR_DOCKERHUB_USERNAME/cofin_daily-backend:latest .
docker push YOUR_DOCKERHUB_USERNAME/cofin_daily-backend:latest

# Frontend  
cd ../frontend
docker build -t YOUR_DOCKERHUB_USERNAME/cofin_daily-frontend:latest .
docker push YOUR_DOCKERHUB_USERNAME/cofin_daily-frontend:latest

# Data Ingestor
cd ../data-ingestor
docker build -t YOUR_DOCKERHUB_USERNAME/cofin_daily-data-ingestor:latest .
docker push YOUR_DOCKERHUB_USERNAME/cofin_daily-data-ingestor:latest

# Update deployment files
cd ~/projects/cofin_daily/infrastructure/kubernetes/deployments
sed -i '' 's/yourdockerhubusername/YOUR_DOCKERHUB_USERNAME/g' *.yaml
```

#### Step 13: Deploy Application

```bash
cd ~/projects/cofin_daily/infrastructure/kubernetes

# Deploy in order
kubectl apply -f namespaces/
kubectl apply -f deployments/postgres.yaml
kubectl apply -f deployments/redis.yaml

# Wait for databases (2 minutes)
kubectl wait --for=condition=ready pod -l app=postgres -n cofin-daily --timeout=300s
kubectl wait --for=condition=ready pod -l app=redis -n cofin-daily --timeout=300s

# Deploy application
kubectl apply -f deployments/backend.yaml
kubectl apply -f deployments/frontend.yaml
kubectl apply -f deployments/data-ingestor.yaml

# Deploy monitoring
kubectl apply -f monitoring/

# Deploy ingress
kubectl apply -f ingress/

# Check everything
kubectl get pods -n cofin-daily

# All pods should show STATUS: Running (may take 3-5 minutes)
```

#### Step 14: Wait for SSL Certificate

```bash
# Check certificate status
kubectl get certificate -n cofin-daily

# Wait until: READY = True (takes 2-5 minutes)

# Check ingress
kubectl get ingress -n cofin-daily

# You should see your domain with an external IP
```

#### Step 15: Access Your Application!

```bash
# Open in browser:
https://cofindaily.duckdns.org  # (or your domain)

# Also access:
# Grafana: https://cofindaily.duckdns.org/grafana (admin/admin)
# Prometheus: https://cofindaily.duckdns.org/prometheus
```

**🎉 CONGRATULATIONS! Your CoFin Daily is LIVE!**

---

## ✅ Verification Checklist

Check these to confirm everything is working:

- [ ] Local Docker test: http://localhost:3000 ✅
- [ ] Code on GitHub: https://github.com/gitvinoth/cofin_daily ✅
- [ ] Oracle Cloud VM running ✅
- [ ] kubectl can connect to cluster ✅
- [ ] All pods running: `kubectl get pods -n cofin-daily` ✅
- [ ] DNS resolves: `ping cofindaily.duckdns.org` ✅
- [ ] HTTPS works: https://cofindaily.duckdns.org ✅
- [ ] Real-time data flowing ✅
- [ ] Grafana accessible ✅

---

## 🐛 Troubleshooting

### Docker Desktop not starting
```bash
# Quit and restart Docker Desktop
# Or reinstall:
brew reinstall --cask docker
```

### Terraform "permission denied"
```bash
# Check OCI config
cat ~/.oci/oci_api_key.pem
# Make sure it exists and has correct permissions
chmod 600 ~/.oci/oci_api_key.pem
```

### kubectl "connection refused"
```bash
# Check kubeconfig
cat ~/.kube/config
# Make sure server IP is correct
# Try copying kubeconfig again
```

### Pods not starting
```bash
# Check pod details
kubectl describe pod <pod-name> -n cofin-daily

# Check logs
kubectl logs <pod-name> -n cofin-daily

# Delete and recreate
kubectl delete pod <pod-name> -n cofin-daily
```

### No real-time data
```bash
# Check data-ingestor logs
kubectl logs -f deployment/data-ingestor -n cofin-daily

# Verify API keys are correct
kubectl get secret api-keys -n cofin-daily -o yaml
```

### SSL certificate not working
```bash
# Check cert-manager
kubectl get pods -n cert-manager

# Check certificate challenges
kubectl describe certificate cofin_daily-tls -n cofin-daily

# Wait up to 5 minutes for Let's Encrypt
```

---

## 📝 Quick Command Reference

```bash
# Local Development
docker-compose up -d              # Start
docker-compose ps                 # Status
docker-compose logs -f backend    # View logs
docker-compose down              # Stop

# Kubernetes
kubectl get pods -n cofin-daily              # Check pods
kubectl logs -f deployment/backend -n cofin-daily  # View logs
kubectl describe pod <name> -n cofin-daily   # Pod details
kubectl get ingress -n cofin-daily           # Check ingress
kubectl get certificate -n cofin-daily       # Check SSL

# Git
git status                        # Check status
git add .                         # Stage changes
git commit -m "message"          # Commit
git push origin main             # Push to GitHub

# Terraform
terraform init                    # Initialize
terraform plan                    # Preview changes
terraform apply                   # Deploy
terraform destroy                # Tear down (careful!)
terraform output                 # Show outputs
```

---

## 💰 Total Cost Breakdown

| Item | Cost |
|------|------|
| Oracle Cloud (Free Tier) | $0 |
| Finnhub API | $0 |
| CoinGecko API | $0 |
| Let's Encrypt SSL | $0 |
| Duck DNS | $0 |
| GitHub | $0 |
| Docker Hub | $0 |
| **TOTAL** | **$0/month** |

---

## 🎉 You Did It!

You now have:
✅ Complete financial analytics platform  
✅ Running on production infrastructure  
✅ Real-time data from multiple sources  
✅ Beautiful dashboards  
✅ Monitoring and alerting  
✅ All for $0/month  

**Share your success!**
- Tweet about it
- Add to your portfolio
- Star the repo: https://github.com/gitvinoth/cofin_daily

---

## 📞 Need Help?

- **Stuck?** Check the troubleshooting section above
- **Questions?** Create issue: https://github.com/gitvinoth/cofin_daily/issues
- **Want more details?** See DEPLOYMENT.md in the project

---

**Built by: Vinoth**  
**Repository: https://github.com/gitvinoth/cofin_daily**  
**Status: DEPLOYED** 🚀
