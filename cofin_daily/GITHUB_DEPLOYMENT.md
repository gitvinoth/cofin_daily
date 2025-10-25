# 🚀 CoFin Daily - GitHub Deployment Guide

## Quick Setup for https://github.com/gitvinoth/cofin_daily

---

## 📋 Prerequisites

Before you start, make sure you have:
- ✅ GitHub account (gitvinoth)
- ✅ Git installed on your computer
- ✅ Repository created at: https://github.com/gitvinoth/cofin_daily

---

## 🎯 Option 1: Automated Setup (Recommended)

### Step 1: Run Setup Script

```bash
cd cofin_daily
./setup-git.sh
```

The script will:
- Initialize Git repository
- Configure Git user (optional)
- Add GitHub remote
- Create initial commit
- Show next steps

### Step 2: Push to GitHub

```bash
# If repository is empty on GitHub
git push -u origin main

# If repository already has content (will overwrite)
git push -f origin main
```

---

## 🎯 Option 2: Manual Setup

### Step 1: Initialize Git

```bash
cd cofin_daily
git init
git branch -M main
```

### Step 2: Configure Git User (if needed)

```bash
git config user.name "Vinoth"
git config user.email "your-email@example.com"
```

### Step 3: Add Remote

```bash
git remote add origin https://github.com/gitvinoth/cofin_daily.git
```

### Step 4: Stage and Commit

```bash
git add .
git commit -m "Initial commit - CoFin Daily Platform"
```

### Step 5: Push to GitHub

```bash
# First time push
git push -u origin main

# If repository exists and you want to overwrite
git push -f origin main
```

---

## 🔐 Setup GitHub Authentication

### Option A: Personal Access Token (Recommended)

1. Go to GitHub → Settings → Developer settings → Personal access tokens → Tokens (classic)
2. Click "Generate new token (classic)"
3. Give it a name: "CoFin Daily Deployment"
4. Select scopes:
   - ✅ repo (all)
   - ✅ workflow
   - ✅ write:packages
5. Generate token and copy it
6. When pushing, use token as password:
   ```bash
   Username: gitvinoth
   Password: <paste-your-token>
   ```

### Option B: SSH Key

```bash
# Generate SSH key
ssh-keygen -t ed25519 -C "your-email@example.com"

# Copy public key
cat ~/.ssh/id_ed25519.pub

# Add to GitHub: Settings → SSH and GPG keys → New SSH key

# Change remote to SSH
git remote set-url origin git@github.com:gitvinoth/cofin_daily.git
```

---

## 🔧 Setup CI/CD (GitHub Actions)

### Step 1: Create GitHub Secrets

Go to: https://github.com/gitvinoth/cofin_daily/settings/secrets/actions

Click "New repository secret" and add:

#### 1. DOCKER_USERNAME
```
Name: DOCKER_USERNAME
Value: your_dockerhub_username
```

#### 2. DOCKER_PASSWORD
```
Name: DOCKER_PASSWORD
Value: your_dockerhub_password_or_token
```

#### 3. KUBE_CONFIG (after infrastructure deployment)
```bash
# First deploy infrastructure with Terraform
# Then get kubeconfig
cat ~/.kube/config | base64

# Add as secret
Name: KUBE_CONFIG
Value: <paste base64 output>
```

### Step 2: Verify GitHub Actions

1. Go to: https://github.com/gitvinoth/cofin_daily/actions
2. You should see the CI/CD workflow
3. On every push to `main`, it will:
   - Run tests
   - Build Docker images
   - Push to Docker Hub
   - Deploy to Kubernetes (if KUBE_CONFIG is set)

---

## 📦 Repository Structure

After pushing, your repository will have:

```
cofin_daily/
├── .github/
│   └── workflows/
│       └── ci-cd.yml           # Automated deployment
├── backend/                    # Node.js API
├── frontend/                   # React dashboard
├── data-ingestor/             # Python data collector
├── infrastructure/
│   ├── terraform/             # Oracle Cloud setup
│   └── kubernetes/            # K8s manifests
├── README.md                  # Main documentation
├── DEPLOYMENT.md              # Deployment guide
├── GITHUB_DEPLOYMENT.md       # This file
├── setup-git.sh              # Git setup script
└── docker-compose.yml         # Local development
```

---

## 🌐 Update Domain References

Before deploying, update domain in these files:

### 1. Ingress Configuration
```bash
# File: infrastructure/kubernetes/ingress/ingress.yaml
# Replace: cofindaily.yourdomain.com
# With your actual domain

nano infrastructure/kubernetes/ingress/ingress.yaml
```

### 2. Frontend Environment
```bash
# File: infrastructure/kubernetes/deployments/frontend.yaml
# Update REACT_APP_API_URL and REACT_APP_WS_URL

nano infrastructure/kubernetes/deployments/frontend.yaml
```

### 3. Backend Configuration
```bash
# File: infrastructure/kubernetes/deployments/backend.yaml
# Update CORS_ORIGIN

nano infrastructure/kubernetes/deployments/backend.yaml
```

---

## 🚀 Deployment Workflow

### 1. Local Development
```bash
# Test locally first
docker-compose up -d
# Access: http://localhost:3000
```

### 2. Push to GitHub
```bash
git add .
git commit -m "Your commit message"
git push origin main
```

### 3. GitHub Actions automatically:
- ✅ Runs tests
- ✅ Builds Docker images
- ✅ Pushes to Docker Hub
- ✅ Deploys to Kubernetes

### 4. Monitor deployment
```bash
# Check GitHub Actions
https://github.com/gitvinoth/cofin_daily/actions

# Check Kubernetes
kubectl get pods -n cofin_daily

# Check application
https://cofindaily.yourdomain.com
```

---

## 🔄 Daily Workflow

### Making Changes

```bash
# 1. Create a branch for new feature
git checkout -b feature/new-feature

# 2. Make changes
# ... edit files ...

# 3. Test locally
docker-compose up -d

# 4. Commit and push
git add .
git commit -m "Add new feature"
git push origin feature/new-feature

# 5. Create Pull Request on GitHub
# 6. Merge to main → Auto-deploys!
```

### Hotfix

```bash
# For urgent fixes, push directly to main
git checkout main
git pull origin main
# ... make fix ...
git add .
git commit -m "Hotfix: description"
git push origin main
# Auto-deploys in ~5 minutes
```

---

## 📊 Monitoring Your Repository

### GitHub Insights
- **Traffic**: See who's viewing your repo
- **Stars**: Track stars and forks
- **Issues**: Track bugs and features
- **Pull Requests**: Manage contributions

### GitHub Actions
- **Workflows**: View all runs
- **Logs**: Debug failed deployments
- **Artifacts**: Download build outputs

---

## 🛠️ Troubleshooting

### Push Failed: Authentication
```bash
# Use personal access token
git remote set-url origin https://gitvinoth:<token>@github.com/gitvinoth/cofin_daily.git
```

### Push Failed: Repository Not Found
```bash
# Create repository on GitHub first
https://github.com/new

# Or check if URL is correct
git remote -v
```

### GitHub Actions Failed
```bash
# Check logs
https://github.com/gitvinoth/cofin_daily/actions

# Common issues:
# 1. Missing secrets → Add in Settings
# 2. Docker Hub auth → Check credentials
# 3. Kubernetes access → Update KUBE_CONFIG
```

### Update Remote URL
```bash
# Check current remote
git remote -v

# Update if needed
git remote set-url origin https://github.com/gitvinoth/cofin_daily.git
```

---

## 📝 Useful Git Commands

```bash
# Check status
git status

# View commit history
git log --oneline

# Create new branch
git checkout -b feature-name

# Switch branches
git checkout main

# Pull latest changes
git pull origin main

# Discard local changes
git reset --hard HEAD

# View remotes
git remote -v

# Remove remote
git remote remove origin

# Add remote
git remote add origin https://github.com/gitvinoth/cofin_daily.git
```

---

## 🎉 Next Steps

After pushing to GitHub:

1. ✅ **Star your repo** (top right on GitHub)
2. ✅ **Add description**: "CoFin Daily - Real-Time Financial Analytics Platform 💹"
3. ✅ **Add topics**: `kubernetes`, `docker`, `terraform`, `financial`, `real-time`, `websocket`
4. ✅ **Setup GitHub Pages** (optional) for documentation
5. ✅ **Enable Discussions** for community
6. ✅ **Add LICENSE file** (MIT recommended)
7. ✅ **Create issues** for future features
8. ✅ **Setup branch protection** for main

---

## 📞 Support

- **Repository**: https://github.com/gitvinoth/cofin_daily
- **Issues**: https://github.com/gitvinoth/cofin_daily/issues
- **Documentation**: See README.md and DEPLOYMENT.md

---

## 🌟 Repository Settings Recommendations

### General Settings
```
✅ Description: CoFin Daily - Real-Time Financial Analytics Platform
✅ Website: https://cofindaily.yourdomain.com (after deployment)
✅ Topics: kubernetes, docker, terraform, financial, websocket
✅ Issues: Enabled
✅ Projects: Enabled
✅ Wiki: Disabled (use docs folder)
```

### Branch Protection (main)
```
✅ Require pull request reviews (for team projects)
✅ Require status checks to pass
✅ Include administrators
```

### Actions Settings
```
✅ Allow all actions
✅ Require approval for first-time contributors
```

---

**Your repository is ready! 🚀**

**Repository URL**: https://github.com/gitvinoth/cofin_daily

Push your code and start building amazing financial analytics!
