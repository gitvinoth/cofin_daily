# 📈 CoFin Daily - Your Daily Financial Intelligence

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Kubernetes](https://img.shields.io/badge/Kubernetes-326CE5?logo=kubernetes&logoColor=white)](https://kubernetes.io/)
[![Docker](https://img.shields.io/badge/Docker-2496ED?logo=docker&logoColor=white)](https://www.docker.com/)
[![Terraform](https://img.shields.io/badge/Terraform-7B42BC?logo=terraform&logoColor=white)](https://www.terraform.io/)

**CoFin Daily** - A production-ready, **100% FREE** real-time financial analytics platform that delivers daily insights on stocks, cryptocurrencies, and forex markets. Built with modern cloud-native technologies featuring live updates, beautiful visualizations, and powerful analytics.

## 🌟 Key Features

- ⚡ **Real-Time Data Streaming** - Live price updates via WebSocket
- 📊 **Interactive Dashboards** - Beautiful charts and visualizations
- 💰 **Multi-Asset Support** - Stocks, Crypto, Forex
- 🔔 **Smart Alerts** - Price target notifications
- 📈 **Technical Analysis** - 20+ indicators (RSI, MACD, Bollinger Bands)
- 📱 **Responsive Design** - Works on desktop, tablet, and mobile
- 🔒 **Secure & Scalable** - Production-grade architecture
- 📉 **Portfolio Tracking** - Monitor your investments in real-time
- 🌍 **Global Markets** - Data from worldwide exchanges

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────┐
│                  Users (HTTPS)                      │
└──────────────────────┬──────────────────────────────┘
                       │
┌──────────────────────▼──────────────────────────────┐
│          Kubernetes Cluster (k3s)                    │
│  ┌────────────────────────────────────────────┐    │
│  │ Ingress (Nginx) + Let's Encrypt SSL       │    │
│  └─────────────┬──────────────────────────────┘    │
│                │                                     │
│  ┌─────────────▼──────────┐  ┌─────────────────┐  │
│  │ Frontend (React)       │  │ Grafana         │  │
│  │ - WebSocket Client     │  │ - Monitoring    │  │
│  │ - Real-time Charts     │  └─────────────────┘  │
│  └─────────────┬──────────┘                        │
│                │                                     │
│  ┌─────────────▼──────────────────────────────┐   │
│  │ Backend API (Node.js)                      │   │
│  │ - REST API                                 │   │
│  │ - WebSocket Server                         │   │
│  │ - Business Logic                           │   │
│  └────┬──────────────┬──────────────┬─────────┘   │
│       │              │              │              │
│  ┌────▼────┐   ┌────▼────┐   ┌────▼──────────┐  │
│  │ Redis   │   │Postgres │   │ Data Ingestor │  │
│  │ Pub/Sub │   │TimescaleDB   │ - Finnhub WS │  │
│  │ Cache   │   │Historical│   │ - CoinGecko  │  │
│  └─────────┘   └─────────┘   └───────────────┘  │
│                                                    │
│  ┌────────────────────────────────────────────┐  │
│  │ Monitoring: Prometheus + Grafana           │  │
│  └────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────┘
```

## 💰 Cost: **$0 Per Month!**

This project uses **100% FREE** services:

- ✅ **Oracle Cloud Free Tier** - 4 ARM CPUs, 24GB RAM (Always Free)
- ✅ **Finnhub API** - Free WebSocket access for stocks, forex, crypto
- ✅ **CoinGecko API** - Free crypto market data (30 calls/min)
- ✅ **Let's Encrypt** - Free SSL certificates
- ✅ **GitHub** - Free repository & Actions CI/CD
- ✅ **Duck DNS** - Free subdomain
- ✅ **Docker Hub** - Free container registry
- ✅ **Kubernetes (k3s)** - Open-source orchestration
- ✅ **All monitoring tools** - Prometheus, Grafana (Open-source)

**Only cost: Your internet connection!**

## 🛠️ Tech Stack

### **Frontend**
- React 18 + TypeScript
- Socket.io-client (WebSocket)
- Recharts / Chart.js (Visualizations)
- TailwindCSS (Styling)
- React Query (Data fetching)
- Zustand (State management)

### **Backend**
- Node.js 20 LTS
- Express.js (REST API)
- Socket.io (WebSocket server)
- Bull (Job queue)
- Winston (Logging)
- Helmet (Security)

### **Database**
- PostgreSQL 16 + TimescaleDB
- Redis 7 (Pub/Sub, Cache, Sessions)

### **Infrastructure**
- Kubernetes (k3s)
- Docker
- Terraform (IaC)
- Nginx Ingress
- Cert-Manager

### **CI/CD**
- GitHub Actions
- Docker Hub
- ArgoCD (GitOps)

### **Monitoring**
- Prometheus
- Grafana
- Node Exporter
- Custom exporters

### **Data Sources**
- Finnhub API (Real-time WebSocket)
- CoinGecko API (REST)
- Alpha Vantage (Optional)

## 📋 Prerequisites

Before you begin, ensure you have:

- Oracle Cloud account (free tier)
- Domain or subdomain (Duck DNS is free)
- GitHub account
- Docker Hub account
- Basic knowledge of:
  - Docker & Kubernetes
  - Node.js or Python
  - Git

## 🚀 Quick Start

### 1. Clone Repository

```bash
git clone https://github.com/gitvinoth/cofin_daily.git
cd cofin_daily
```

### 2. Get API Keys (All FREE!)

#### Finnhub API
1. Visit https://finnhub.io/register
2. Sign up for free account
3. Copy your API key

#### CoinGecko API
1. Visit https://www.coingecko.com/en/api/pricing
2. Click "Create Free Account"
3. Generate API key in dashboard

### 3. Setup Oracle Cloud Infrastructure

```bash
# Navigate to terraform directory
cd infrastructure/terraform

# Copy example variables
cp terraform.tfvars.example terraform.tfvars

# Edit with your values
nano terraform.tfvars

# Initialize Terraform
terraform init

# Plan deployment
terraform plan

# Apply (creates VM and installs k3s)
terraform apply
```

### 4. Configure Kubernetes

```bash
# Get kubeconfig from Oracle Cloud VM
scp ubuntu@<your-vm-ip>:~/.kube/config ~/.kube/config

# Verify connection
kubectl get nodes

# Create namespace
kubectl create namespace cofin_daily

# Create secrets
kubectl create secret generic api-keys \
  --from-literal=finnhub-api-key=YOUR_FINNHUB_KEY \
  --from-literal=coingecko-api-key=YOUR_COINGECKO_KEY \
  -n cofin_daily

# Deploy PostgreSQL
kubectl apply -f infrastructure/kubernetes/deployments/postgres.yaml

# Deploy Redis
kubectl apply -f infrastructure/kubernetes/deployments/redis.yaml

# Deploy Backend
kubectl apply -f infrastructure/kubernetes/deployments/backend.yaml

# Deploy Frontend
kubectl apply -f infrastructure/kubernetes/deployments/frontend.yaml

# Deploy Data Ingestor
kubectl apply -f infrastructure/kubernetes/deployments/data-ingestor.yaml

# Deploy Monitoring
kubectl apply -f infrastructure/kubernetes/monitoring/

# Deploy Ingress
kubectl apply -f infrastructure/kubernetes/ingress/ingress.yaml
```

### 5. Access Application

```bash
# Get external IP
kubectl get ingress -n cofin_daily

# Configure DNS to point to this IP
# Access: https://cofindaily.yourdomain.com
```

## 🏃 Local Development

### Run with Docker Compose

```bash
# Copy environment variables
cp .env.example .env

# Edit with your API keys
nano .env

# Start all services
docker-compose up -d

# View logs
docker-compose logs -f

# Access:
# - Frontend: http://localhost:3000
# - Backend API: http://localhost:8000
# - Grafana: http://localhost:3001
# - Prometheus: http://localhost:9090
```

### Run Individual Services

#### Backend
```bash
cd backend
npm install
npm run dev
```

#### Frontend
```bash
cd frontend
npm install
npm start
```

#### Data Ingestor
```bash
cd data-ingestor
pip install -r requirements.txt
python src/main.py
```

## 📊 Monitoring

### Access Grafana
```
URL: https://cofindaily.yourdomain.com/grafana
Default credentials: admin / admin
```

### Pre-configured Dashboards
1. **System Overview** - CPU, Memory, Disk, Network
2. **Application Metrics** - API response times, error rates
3. **Financial Data Quality** - Data freshness, API success rates
4. **WebSocket Connections** - Active connections, message rates
5. **Database Performance** - Query times, connection pool

### Access Prometheus
```
URL: https://cofindaily.yourdomain.com/prometheus
```

## 🔒 Security

- All API keys stored in Kubernetes secrets
- HTTPS enforced via Let's Encrypt
- Rate limiting on all endpoints
- Input validation and sanitization
- CORS properly configured
- Helmet.js security headers
- Regular security updates via Dependabot

## 🧪 Testing

```bash
# Run all tests
npm test

# Run backend tests
cd backend && npm test

# Run frontend tests
cd frontend && npm test

# Run integration tests
npm run test:integration

# Run e2e tests
npm run test:e2e
```

## 📈 Performance

- **WebSocket latency**: < 100ms
- **API response time**: < 200ms (p95)
- **Chart update rate**: 60 FPS
- **Data freshness**: < 2 seconds
- **Supports**: 1000+ concurrent users (on Oracle Free Tier)

## 🤝 Contributing

Contributions are welcome! Please read our [Contributing Guide](CONTRIBUTING.md).

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- **Finnhub** - Real-time financial data
- **CoinGecko** - Cryptocurrency market data
- **Oracle Cloud** - Free infrastructure hosting
- **Kubernetes Community** - Amazing orchestration platform
- **Open Source Community** - All the amazing tools used

## 📞 Support

- 📧 Email: support@cofin_daily.com
- 💬 Discord: [Join our server](https://discord.gg/cofin_daily)
- 🐛 Issues: [GitHub Issues](https://github.com/gitvinoth/cofin_daily/issues)
- 📖 Docs: [Full Documentation](https://docs.cofin_daily.com)

## 🗺️ Roadmap

- [ ] Mobile app (React Native)
- [ ] AI-powered price predictions
- [ ] Social trading features
- [ ] Advanced backtesting
- [ ] Paper trading mode
- [ ] Multi-language support
- [ ] Dark/Light theme toggle
- [ ] Custom indicator builder
- [ ] Export to CSV/PDF
- [ ] Webhook integrations

## ⭐ Star History

If you find this project useful, please consider giving it a star! ⭐

---

**Built with ❤️ by the CoFin Daily Team**

**100% Free. 100% Open Source. 100% Awesome.**

---

## 📦 Repository

**GitHub**: https://github.com/gitvinoth/cofin_daily

**Quick Start**: 
```bash
git clone https://github.com/gitvinoth/cofin_daily.git
cd cofin_daily
./setup-git.sh
```

**Deployment Guide**: See [DEPLOYMENT.md](./DEPLOYMENT.md) for complete setup instructions.
