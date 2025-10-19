# Deployment Guide

## Table of Contents
1. [Prerequisites](#prerequisites)
2. [Environment Setup](#environment-setup)
3. [Local Development](#local-development)
4. [Docker Deployment](#docker-deployment)
5. [Cloud Deployment (AWS)](#cloud-deployment-aws)
6. [Cloud Deployment (Azure)](#cloud-deployment-azure)
7. [CI/CD Pipeline](#cicd-pipeline)
8. [Database Migrations](#database-migrations)
9. [Monitoring & Logging](#monitoring--logging)
10. [Troubleshooting](#troubleshooting)

---

## Prerequisites

### Required Software
- **Node.js:** v20.x or higher
- **npm:** v10.x or higher
- **PostgreSQL:** v15.x or higher
- **Redis:** v7.x or higher
- **Docker:** v24.x or higher (optional)
- **Docker Compose:** v2.x or higher (optional)
- **Git:** Latest version

### Required Accounts
- **GitHub:** For version control and CI/CD
- **AWS/Azure:** For cloud deployment
- **Sentry:** For error tracking (optional)
- **DataDog:** For monitoring (optional)

---

## Environment Setup

### 1. Clone Repository
```bash
git clone https://github.com/yourusername/connectteam-clone.git
cd connectteam-clone
```

### 2. Install Dependencies

#### Backend
```bash
cd backend
npm install
```

#### Frontend Web
```bash
cd frontend-web
npm install
```

#### Frontend Mobile
```bash
cd frontend-mobile
npm install
```

### 3. Configure Environment Variables

Copy `.env.example` to `.env` and update values:

```bash
cp .env.example .env
```

**Important Environment Variables:**
```bash
# Application
NODE_ENV=development
APP_PORT=3000
APP_URL=http://localhost:3000

# Database
DATABASE_URL=postgresql://postgres:password@localhost:5432/employee_mgmt_db

# JWT Secrets (CHANGE THESE IN PRODUCTION!)
JWT_SECRET=your-super-secret-jwt-key-min-32-characters
JWT_REFRESH_SECRET=your-super-secret-refresh-key-min-32-characters

# Email (use real credentials)
SMTP_HOST=smtp.gmail.com
SMTP_USER=your-email@gmail.com
SMTP_PASSWORD=your-app-password
```

---

## Local Development

### Option 1: Manual Setup

#### 1. Start PostgreSQL
```bash
# On Windows (if installed locally)
pg_ctl start -D "C:\Program Files\PostgreSQL\15\data"

# On Linux/Mac
sudo service postgresql start

# Create database
createdb employee_mgmt_db
```

#### 2. Start Redis
```bash
# On Windows (if installed)
redis-server

# On Linux/Mac
redis-server
```

#### 3. Run Database Migrations
```bash
cd backend
npx prisma migrate dev
npx prisma generate
```

#### 4. Seed Database (Optional)
```bash
npm run seed
```

#### 5. Start Backend
```bash
cd backend
npm run start:dev
```

Backend will run on http://localhost:3000

#### 6. Start Frontend (New Terminal)
```bash
cd frontend-web
npm run dev
```

Frontend will run on http://localhost:5173

### Option 2: Using Docker Compose (Recommended)

```bash
# Start all services
docker-compose up -d

# View logs
docker-compose logs -f

# Stop services
docker-compose down

# Stop and remove volumes (clean slate)
docker-compose down -v
```

**Services Running:**
- Backend API: http://localhost:3000
- Frontend Web: http://localhost:5173
- PostgreSQL: localhost:5432
- Redis: localhost:6379
- pgAdmin: http://localhost:5050 (optional)

---

## Docker Deployment

### Build Docker Images

#### Backend
```bash
cd backend
docker build -t employee-mgmt-backend:latest .
```

#### Frontend
```bash
cd frontend-web
docker build -t employee-mgmt-frontend:latest .
```

### Run with Docker Compose
```bash
# Production mode
docker-compose -f docker-compose.yml -f docker-compose.prod.yml up -d
```

---

## Cloud Deployment (AWS)

### Architecture Overview
```
CloudFront → ALB → ECS (Fargate) → RDS PostgreSQL
                                  → ElastiCache Redis
                                  → S3
```

### Step 1: Set Up AWS Resources

#### 1.1 Create VPC and Subnets
```bash
# Use AWS Console or Terraform scripts
cd infrastructure/terraform
terraform init
terraform plan
terraform apply
```

#### 1.2 Create RDS PostgreSQL Instance
```bash
# Database Configuration
Engine: PostgreSQL 15
Instance: db.t3.medium (or larger)
Storage: 50GB (auto-scaling enabled)
Multi-AZ: Yes (for production)
Backup: Automated daily backups
```

#### 1.3 Create ElastiCache Redis Cluster
```bash
Engine: Redis 7.x
Node: cache.t3.medium
Cluster mode: Enabled
Replicas: 1-2
```

#### 1.4 Create S3 Bucket
```bash
aws s3 mb s3://employee-mgmt-files-prod
aws s3api put-bucket-versioning --bucket employee-mgmt-files-prod --versioning-configuration Status=Enabled
```

### Step 2: Deploy Application to ECS

#### 2.1 Push Images to ECR
```bash
# Authenticate with ECR
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com

# Tag and push backend
docker tag employee-mgmt-backend:latest YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/employee-mgmt-backend:latest
docker push YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/employee-mgmt-backend:latest

# Tag and push frontend
docker tag employee-mgmt-frontend:latest YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/employee-mgmt-frontend:latest
docker push YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/employee-mgmt-frontend:latest
```

#### 2.2 Create ECS Task Definition
```json
{
  "family": "employee-mgmt-backend",
  "networkMode": "awsvpc",
  "requiresCompatibilities": ["FARGATE"],
  "cpu": "512",
  "memory": "1024",
  "containerDefinitions": [
    {
      "name": "backend",
      "image": "YOUR_ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/employee-mgmt-backend:latest",
      "portMappings": [
        {
          "containerPort": 3000,
          "protocol": "tcp"
        }
      ],
      "environment": [
        {"name": "NODE_ENV", "value": "production"}
      ],
      "secrets": [
        {"name": "DATABASE_URL", "valueFrom": "arn:aws:secretsmanager:..."},
        {"name": "JWT_SECRET", "valueFrom": "arn:aws:secretsmanager:..."}
      ]
    }
  ]
}
```

#### 2.3 Create ECS Service
```bash
aws ecs create-service \
  --cluster employee-mgmt-cluster \
  --service-name backend-service \
  --task-definition employee-mgmt-backend \
  --desired-count 2 \
  --launch-type FARGATE \
  --network-configuration "awsvpcConfiguration={subnets=[subnet-xxx],securityGroups=[sg-xxx],assignPublicIp=ENABLED}"
```

### Step 3: Configure Load Balancer

```bash
# Create Application Load Balancer
aws elbv2 create-load-balancer \
  --name employee-mgmt-alb \
  --subnets subnet-xxx subnet-yyy \
  --security-groups sg-xxx

# Create target group
aws elbv2 create-target-group \
  --name backend-targets \
  --protocol HTTP \
  --port 3000 \
  --vpc-id vpc-xxx \
  --health-check-path /health
```

### Step 4: Set Up CloudFront (CDN)

```bash
# Create CloudFront distribution
aws cloudfront create-distribution \
  --origin-domain-name your-alb-dns.amazonaws.com \
  --default-root-object index.html
```

### Step 5: Configure SSL/TLS

```bash
# Request certificate from ACM
aws acm request-certificate \
  --domain-name yourdomain.com \
  --subject-alternative-names www.yourdomain.com \
  --validation-method DNS

# Add certificate to ALB listener
aws elbv2 modify-listener \
  --listener-arn arn:aws:elasticloadbalancing:... \
  --certificates CertificateArn=arn:aws:acm:...
```

---

## Cloud Deployment (Azure)

### Architecture Overview
```
Azure Front Door → App Gateway → App Service → Azure Database for PostgreSQL
                                               → Azure Cache for Redis
                                               → Azure Blob Storage
```

### Step 1: Create Azure Resources

```bash
# Login to Azure
az login

# Create resource group
az group create --name employee-mgmt-rg --location eastus

# Create Azure Database for PostgreSQL
az postgres flexible-server create \
  --resource-group employee-mgmt-rg \
  --name employee-mgmt-db \
  --location eastus \
  --admin-user dbadmin \
  --admin-password YourStrongPassword123! \
  --sku-name Standard_B2s \
  --version 15

# Create Azure Cache for Redis
az redis create \
  --resource-group employee-mgmt-rg \
  --name employee-mgmt-redis \
  --location eastus \
  --sku Basic \
  --vm-size c0

# Create Storage Account
az storage account create \
  --name employeemgmtstorage \
  --resource-group employee-mgmt-rg \
  --location eastus \
  --sku Standard_LRS
```

### Step 2: Deploy to Azure App Service

```bash
# Create App Service Plan
az appservice plan create \
  --name employee-mgmt-plan \
  --resource-group employee-mgmt-rg \
  --is-linux \
  --sku B2

# Create Web App
az webapp create \
  --resource-group employee-mgmt-rg \
  --plan employee-mgmt-plan \
  --name employee-mgmt-backend \
  --deployment-container-image-name YOUR_ACR.azurecr.io/backend:latest

# Configure environment variables
az webapp config appsettings set \
  --resource-group employee-mgmt-rg \
  --name employee-mgmt-backend \
  --settings DATABASE_URL="postgresql://..." JWT_SECRET="..."
```

---

## CI/CD Pipeline

### GitHub Actions Workflow

File: `.github/workflows/deploy.yml`

```yaml
name: Deploy to Production

on:
  push:
    branches: [main]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: actions/setup-node@v3
        with:
          node-version: '20'
      
      - name: Install dependencies
        run: |
          cd backend && npm ci
          cd ../frontend-web && npm ci
      
      - name: Run tests
        run: |
          cd backend && npm test
          cd ../frontend-web && npm test
      
      - name: Run linter
        run: |
          cd backend && npm run lint
          cd ../frontend-web && npm run lint

  build-and-deploy:
    needs: test
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Configure AWS credentials
        uses: aws-actions/configure-aws-credentials@v2
        with:
          aws-access-key-id: ${{ secrets.AWS_ACCESS_KEY_ID }}
          aws-secret-access-key: ${{ secrets.AWS_SECRET_ACCESS_KEY }}
          aws-region: us-east-1
      
      - name: Login to Amazon ECR
        id: login-ecr
        uses: aws-actions/amazon-ecr-login@v1
      
      - name: Build and push backend
        run: |
          cd backend
          docker build -t employee-mgmt-backend .
          docker tag employee-mgmt-backend:latest ${{ steps.login-ecr.outputs.registry }}/employee-mgmt-backend:latest
          docker push ${{ steps.login-ecr.outputs.registry }}/employee-mgmt-backend:latest
      
      - name: Deploy to ECS
        run: |
          aws ecs update-service --cluster employee-mgmt-cluster --service backend-service --force-new-deployment
```

---

## Database Migrations

### Running Migrations

```bash
# Development
cd backend
npx prisma migrate dev --name add_new_feature

# Production
npx prisma migrate deploy
```

### Rollback Migration

```bash
# Rollback last migration
npx prisma migrate resolve --rolled-back migration_name
```

### Generate Prisma Client

```bash
npx prisma generate
```

---

## Monitoring & Logging

### Application Monitoring (Sentry)

```typescript
// backend/src/main.ts
import * as Sentry from '@sentry/node';

Sentry.init({
  dsn: process.env.SENTRY_DSN,
  environment: process.env.NODE_ENV,
});
```

### Performance Monitoring (DataDog)

```typescript
// backend/src/main.ts
import tracer from 'dd-trace';

tracer.init({
  service: 'employee-mgmt-backend',
  env: process.env.NODE_ENV,
});
```

### Log Aggregation

```bash
# Use CloudWatch Logs or Azure Monitor
# Logs automatically collected from ECS/App Service
```

---

## Troubleshooting

### Common Issues

#### Database Connection Issues
```bash
# Check database connectivity
psql -h your-db-host -U postgres -d employee_mgmt_db

# Check environment variables
echo $DATABASE_URL
```

#### Redis Connection Issues
```bash
# Test Redis connection
redis-cli -h your-redis-host ping
```

#### Docker Issues
```bash
# Remove all containers and volumes
docker-compose down -v

# Rebuild images
docker-compose build --no-cache

# View container logs
docker-compose logs -f backend
```

#### Port Already in Use
```bash
# Find process using port 3000
lsof -i :3000  # Mac/Linux
netstat -ano | findstr :3000  # Windows

# Kill process
kill -9 <PID>  # Mac/Linux
taskkill /PID <PID> /F  # Windows
```

---

## Health Checks

### Backend Health Check
```
GET http://localhost:3000/health

Response:
{
  "status": "ok",
  "database": "connected",
  "redis": "connected",
  "uptime": 12345
}
```

### Database Health Check
```bash
# Check if PostgreSQL is accepting connections
pg_isready -h localhost -p 5432
```

### Redis Health Check
```bash
redis-cli ping
# Should return: PONG
```

---

## Security Checklist

- [ ] Environment variables stored securely (AWS Secrets Manager/Azure Key Vault)
- [ ] Database credentials rotated regularly
- [ ] JWT secrets are strong and unique
- [ ] SSL/TLS certificates configured
- [ ] Security headers enabled (Helmet.js)
- [ ] Rate limiting configured
- [ ] CORS properly configured
- [ ] SQL injection prevention (parameterized queries)
- [ ] XSS protection enabled
- [ ] Database backups automated
- [ ] Application logs do not contain sensitive data

---

*Last Updated: October 19, 2025*
