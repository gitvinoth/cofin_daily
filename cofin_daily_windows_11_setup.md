# 💻 CoFin Daily - Complete Windows 11 Setup Guide (Zero to Deployed)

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

Open **PowerShell as Administrator** (Right-click Start → Windows Terminal (Admin))  

---

### Step 1: Install Chocolatey (Windows Package Manager)

```powershell
# Install Chocolatey
Set-ExecutionPolicy Bypass -Scope Process -Force; `
[System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072; `
iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))

# Verify
choco --version
```

---

### Step 2: Install Git

```powershell
choco install git -y

# Configure Git
git config --global user.name "Vinoth"
git config --global user.email "your-email@example.com"  # Use your real email

# Verify
git --version
```

---

### Step 3: Install Docker Desktop

```powershell
choco install docker-desktop -y

# Open Docker Desktop
Start-Process "C:\Program Files\Docker\Docker\Docker Desktop.exe"

# Wait for Docker to start (check whale icon in system tray)
docker --version
docker-compose --version
```

**⚠️ IMPORTANT**: Docker Desktop must be running (whale icon in system tray)  

---

### Step 4: Install Terraform

```powershell
choco install terraform -y

# Verify
terraform --version
```

---

### Step 5: Install kubectl

```powershell
choco install kubernetes-cli -y

# Verify
kubectl version --client
```

**✅ All tools installed!** Take a 2-minute break ☕  

---

## 🔑 PART 2: Get Free API Keys (5 minutes)

### API Key 1: Finnhub

1. Open: https://finnhub.io/register  
2. Sign up and verify email  
3. Copy your API key from dashboard  

### API Key 2: CoinGecko

1. Open: https://www.coingecko.com/en/api/pricing  
2. Create free account, verify email  
3. Generate API key and save  

**✅ Got your API keys!** Keep them handy.  

---

## 📦 PART 3: Download & Setup Project (2 minutes)

```powershell
# Create workspace folder
cd $HOME
mkdir projects
cd projects

# Copy cofin_daily folder here
# (Assuming you have it downloaded or unzipped)

cd cofin_daily
dir

# You should see: README.md, docker-compose.yml, backend/, frontend/, etc.
```

### Create Environment File

```powershell
copy .env.example .env

# Edit .env
notepad .env

# Update:
# FINNHUB_API_KEY=paste_your_finnhub_key_here
# COINGECKO_API_KEY=paste_your_coingecko_key_here
```

**✅ Project configured!**  

---

## 🧪 PART 4: Test Locally (5 minutes)

```powershell
cd $HOME\projects\cofin_daily

# Make sure Docker Desktop is running
docker-compose up -d

# Wait 1-2 minutes, then check status
docker-compose ps

# Optional: view backend logs
docker-compose logs -f backend

# Stop logs: Ctrl+C
docker-compose down
```

Open in browser:  
- Frontend: http://localhost:3000  
- Backend health: http://localhost:8000/health  
- Grafana: http://localhost:3001 (admin/admin)  

**✅ Local testing complete!**  

---

## 🚀 PART 5: Push to GitHub (5 minutes)

### Step 1: Create Repository

1. Go to https://github.com/new  
2. Name: `cofin_daily`  
3. Description: "CoFin Daily - Real-Time Financial Analytics Platform"  
4. Public or Private  
5. **DO NOT** initialize with README  

### Step 2: Generate Personal Access Token

1. Go to https://github.com/settings/tokens/new  
2. Select scopes: `repo`, `workflow`, `write:packages`  
3. Copy token  

### Step 3: Push Project

```powershell
cd $HOME\projects\cofin_daily
git init
git branch -M main
git add .
git commit -m "Initial commit - CoFin Daily"
git remote add origin https://github.com/gitvinoth/cofin_daily.git
git push -u origin main
# Username: gitvinoth
# Password: <paste token>
```

**✅ Code is on GitHub!**  

---

## 🌐 PART 6: Deploy to Production (30 minutes)

Windows commands for Oracle Cloud are mostly same as Mac, except using **PowerShell syntax** for folders and SCP:  

1. Create Oracle Cloud account (https://www.oracle.com/cloud/free/)  
2. Setup OCI API keys (`C:\Users\<USER>\.oci`)  
3. Generate SSH key with PowerShell:

```powershell
ssh-keygen -t rsa -b 4096 -f $HOME\.ssh\id_rsa -N ""
```

4. Configure Terraform (`terraform.tfvars`)  
5. Deploy:

```powershell
cd $HOME\projects\cofin_daily\infrastructure\terraform
terraform init
terraform plan
terraform apply
```

6. Copy kubeconfig from server:

```powershell
mkdir $HOME\.kube
scp ubuntu@<SERVER_IP>:/home/ubuntu/.kube/config $HOME\.kube\config
kubectl get nodes
```

7. Update ingress and secrets (kubectl commands same as Mac)  
8. Build and push Docker images (PowerShell same commands)  
9. Deploy Kubernetes resources and check pods  

Open in browser:  
- App: https://cofindaily.duckdns.org  
- Grafana: https://cofindaily.duckdns.org/grafana  
- Prometheus: https://cofindaily.duckdns.org/prometheus  

**🎉 CoFin Daily is LIVE!**  

---

## ✅ Verification Checklist

- [ ] Local Docker test: http://localhost:3000 ✅  
- [ ] Code on GitHub ✅  
- [ ] Oracle Cloud VM running ✅  
- [ ] kubectl can connect ✅  
- [ ] All pods running ✅  
- [ ] DNS resolves ✅  
- [ ] HTTPS works ✅  
- [ ] Real-time data flowing ✅  
- [ ] Grafana accessible ✅  

---

## 🐛 Troubleshooting

- Docker not starting: Restart Docker Desktop or reinstall with Chocolatey  
- Terraform permission issues: Check `$HOME\.oci\oci_api_key.pem` permissions  
- kubectl connection refused: Verify `$HOME\.kube\config`  
- Pods not starting: `kubectl logs` & `kubectl describe pod`  
- No real-time data: Check secrets & data-ingestor logs  
- SSL certificate not working: Wait 5 minutes for Let's Encrypt  

---

## 📝 Quick Command Reference (Windows 11)

```powershell
# Local Docker
docker-compose up -d
docker-compose ps
docker-compose logs -f backend
docker-compose down

# Kubernetes
kubectl get pods -n cofin-daily
kubectl logs -f deployment/backend -n cofin-daily
kubectl describe pod <pod-name> -n cofin-daily
kubectl get ingress -n cofin-daily

# Git
git status
git add .
git commit -m "message"
git push origin main

# Terraform
terraform init
terraform plan
terraform apply
terraform destroy
terraform output
```

---

## 💰 Total Cost Breakdown

| Item | Cost |
|------|------|
| Oracle Cloud Free Tier | $0 |
| Finnhub API | $0 |
| CoinGecko API | $0 |
| Let's Encrypt SSL | $0 |
| Duck DNS | $0 |
| GitHub | $0 |
| Docker Hub | $0 |
| **TOTAL** | **$0/month** |

---

## 🎉 You Did It!

✅ Financial analytics platform running on Windows 11  
✅ Production deployment on Oracle Cloud  
✅ Real-time data & monitoring  
✅ All for $0/month  

**Share your success!**  
- Tweet about it  
- Add to portfolio  
- Star repo: https://github.com/gitvinoth/cofin_daily  

---

**Built by: Vinoth**  
**Repository: https://github.com/gitvinoth/cofin_daily**  
**Status: DEPLOYED** 🚀

