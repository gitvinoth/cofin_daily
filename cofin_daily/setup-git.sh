#!/bin/bash
# CoFin Daily - Git Setup Script
# This script helps you initialize and push to GitHub

set -e

echo "╔════════════════════════════════════════════════════════════╗"
echo "║         CoFin Daily - Git Repository Setup                ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""

# Check if git is installed
if ! command -v git &> /dev/null; then
    echo "❌ Git is not installed. Please install Git first."
    exit 1
fi

echo "✅ Git is installed"
echo ""

# Check if already a git repository
if [ -d .git ]; then
    echo "⚠️  This directory is already a Git repository."
    read -p "Do you want to reinitialize? (y/n): " -n 1 -r
    echo ""
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        rm -rf .git
        echo "✅ Removed existing Git repository"
    else
        echo "Keeping existing repository. Exiting."
        exit 0
    fi
fi

# Initialize Git repository
echo "📦 Initializing Git repository..."
git init
git branch -M main
echo "✅ Git repository initialized"
echo ""

# Configure Git user (optional)
read -p "Configure Git user? (y/n): " -n 1 -r
echo ""
if [[ $REPLY =~ ^[Yy]$ ]]; then
    read -p "Enter your name: " git_name
    read -p "Enter your email: " git_email
    git config user.name "$git_name"
    git config user.email "$git_email"
    echo "✅ Git user configured"
fi
echo ""

# Add remote
echo "🔗 Adding GitHub remote..."
git remote add origin https://github.com/gitvinoth/cofin_daily.git
echo "✅ Remote added: https://github.com/gitvinoth/cofin_daily.git"
echo ""

# Stage all files
echo "📝 Staging all files..."
git add .
echo "✅ All files staged"
echo ""

# Create initial commit
echo "💾 Creating initial commit..."
git commit -m "Initial commit - CoFin Daily Real-Time Financial Platform

- Complete Kubernetes infrastructure
- Terraform configuration for Oracle Cloud
- Backend API with WebSocket support
- Frontend React dashboard
- Data ingestor for real-time financial data
- Monitoring with Prometheus and Grafana
- CI/CD pipeline with GitHub Actions
- Complete documentation

100% FREE to run. Costs $0/month."

echo "✅ Initial commit created"
echo ""

# Display next steps
echo "╔════════════════════════════════════════════════════════════╗"
echo "║                    ✅ Setup Complete!                      ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""
echo "Next steps:"
echo ""
echo "1. Make sure you've created the repository on GitHub:"
echo "   👉 https://github.com/gitvinoth/cofin_daily"
echo ""
echo "2. Push to GitHub:"
echo "   git push -u origin main"
echo ""
echo "3. If the repository already exists on GitHub, use:"
echo "   git push -f origin main  (⚠️  This will overwrite remote)"
echo ""
echo "4. Setup GitHub Secrets for CI/CD:"
echo "   - Go to: https://github.com/gitvinoth/cofin_daily/settings/secrets/actions"
echo "   - Add these secrets:"
echo "     • DOCKER_USERNAME"
echo "     • DOCKER_PASSWORD"
echo "     • KUBE_CONFIG (base64 encoded)"
echo ""
echo "5. Start deploying! See DEPLOYMENT.md for detailed guide."
echo ""
echo "═══════════════════════════════════════════════════════════"
echo "Repository: https://github.com/gitvinoth/cofin_daily"
echo "═══════════════════════════════════════════════════════════"
