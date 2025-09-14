# Node.js Docker Bitbucket Pipeline Template

Production-ready Bitbucket Pipelines configuration for Node.js applications with Docker deployment, comprehensive testing, and security scanning.

## 🚀 Features

### ✅ **Quality Assurance**
- **TypeScript** compilation checking with strict mode
- **ESLint** with comprehensive error reporting and JSON output
- **Prettier** code formatting validation
- **Unit & Integration Tests** with Jest and Supertest
- **Code Coverage** with 80% threshold enforcement
- **Performance Testing** with Autocannon load testing

### 🔒 **Security & Compliance**
- **Dependency vulnerability scanning** with npm/yarn/pnpm audit
- **Container security scanning** with Trivy
- **Security pattern detection** (hardcoded secrets, eval usage, HTTP in prod)
- **Docker image security analysis**
- **Production deployment validation**

### 🐳 **Docker & Deployment**
- **Multi-stage Docker builds** optimized for production
- **Security-hardened containers** with non-root user
- **Health checks** built into Docker images
- **Zero-downtime deployments** with container switching
- **Rollback capabilities** for production emergencies

### ⚡ **Performance & Monitoring**
- **Load testing** with configurable concurrent users
- **Performance thresholds** and validation
- **Container resource optimization**
- **Database connection pooling** (MongoDB, PostgreSQL, Redis)

## 📋 Prerequisites

### Package Manager Support
This template automatically detects and supports:
- **npm** (package-lock.json)
- **Yarn** (yarn.lock)
- **pnpm** (pnpm-lock.yaml)

### Required Scripts in package.json
```json
{
  "scripts": {
    "build": "tsc",                    // TypeScript compilation
    "start": "node dist/index.js",     // Production start
    "dev": "tsx watch src/index.ts",   // Development mode
    "test": "jest",                    // Unit tests
    "test:integration": "jest --config jest.integration.config.js",
    "lint": "eslint src --ext .ts,.js",
    "format:check": "prettier --check \"src/**/*.{ts,js,json}\""
  }
}
```

### Database & Services Support
- **MongoDB** with connection pooling and transactions
- **PostgreSQL** with pg library and prepared statements
- **Redis** for caching and session storage
- **Docker services** automatically configured in pipeline

## 🛠️ Quick Setup

### 1. Copy Template Files
```bash
# Copy the main pipeline configuration
cp bitbucket-pipelines.yml /path/to/your/project/

# Copy supporting configuration files
cp package.json /path/to/your/project/         # Example dependencies
cp jest.config.js /path/to/your/project/       # Jest configuration
cp jest.integration.config.js /path/to/your/project/ # Integration tests
cp Dockerfile /path/to/your/project/           # Docker configuration
```

### 2. Configure Repository Variables
In your Bitbucket repository settings, add these variables:

#### **Docker Registry Variables**
```bash
DOCKER_REGISTRY=your-registry.com
DOCKER_USERNAME=your_username
DOCKER_PASSWORD=your_password
```

#### **Deployment Variables**
```bash
# Staging Environment
STAGING_SSH_HOST=staging.yourapp.com
STAGING_SSH_KEY=<base64_encoded_private_key>

# Production Environment
PRODUCTION_SSH_HOST=app.yourapp.com
PRODUCTION_SSH_KEY=<base64_encoded_private_key>
```

#### **Database Variables (for testing)**
```bash
MONGODB_URI=mongodb://admin:password@localhost:27017/test_db
POSTGRES_URL=postgresql://postgres:postgres@localhost:5432/test_db
REDIS_URL=redis://localhost:6379
JWT_SECRET=your-test-jwt-secret
```

### 3. Project Structure Setup
Ensure your project follows this structure:
```
your-project/
├── src/
│   ├── index.ts           # Application entry point
│   ├── app.ts             # Express app setup
│   ├── routes/            # API routes
│   ├── models/            # Database models
│   ├── middleware/        # Express middleware
│   └── utils/             # Utility functions
├── tests/
│   ├── setup.ts           # Jest setup file
│   ├── unit/              # Unit tests
│   └── integration/       # Integration tests
├── scripts/
│   ├── migrate.js         # Database migration
│   └── setup-db.js        # Database setup
├── dist/                  # TypeScript build output
├── coverage/              # Test coverage reports
├── Dockerfile
├── package.json
├── tsconfig.json
├── jest.config.js
└── .eslintrc.js
```

### 4. Commit and Push
```bash
git add bitbucket-pipelines.yml Dockerfile jest.config.js
git commit -m "Add Bitbucket Pipelines configuration with Docker"
git push origin main
```

## 📊 Pipeline Overview

### **Default Branch (main/develop)**
```mermaid
graph LR
    A[📦 Install] --> B{Parallel}
    B --> C[🔍 Code Quality]
    B --> D[🔒 Security Audit]
    C --> E[🧪 Unit Tests]
    D --> E
    E --> F[🐳 Docker Build]
    F --> G[⚡ Performance Test]
    G --> H[🌟 Deploy Production]
```

### **Pull Requests**
```mermaid
graph LR
    A[📦 Install] --> B{Parallel}
    B --> C[🔍 Code Quality]
    B --> D[🔒 Security Audit]
    C --> E[🧪 Unit Tests]
    D --> E
    E --> F[🏗️ Build Verification]
```

## 🔧 Customization Options

### **Testing Configuration**
Adjust test thresholds in `jest.config.js`:
```javascript
coverageThreshold: {
  global: {
    lines: 80,        // Adjust as needed
    functions: 80,
    branches: 75,
    statements: 80
  }
}
```

### **Performance Thresholds**
Modify load test parameters in the pipeline:
```yaml
- autocannon -c 10 -d 30 -j http://localhost:3000  # 10 connections, 30 seconds
```

### **Security Scanning**
Add additional security tools:
```yaml
- step:
    name: 🔒 Enhanced Security Scan  
    script:
      - npm install -g snyk
      - snyk test --severity-threshold=high
```

### **Database Migrations**
Customize database setup in the pipeline:
```yaml
script:
  - npm run migrate        # Run database migrations
  - npm run seed:test      # Seed test data if needed
```

## 🚨 Troubleshooting

### **Common Issues**

**❌ Docker build failures**
```yaml
# Increase build context and memory
- step:
    name: Docker Build
    size: 4x  # Use larger build environment
    script:
      - docker build --no-cache -t app .
```

**❌ Database connection timeouts**
```yaml
# Increase service startup wait time
script:
  - sleep 30  # Wait longer for services to start
  - timeout=60  # Increase timeout values
```

**❌ Integration test failures**
```yaml
# Run integration tests serially
- step:
    name: Integration Tests
    script:
      - npm run test:integration -- --runInBand
```

**❌ Memory issues during tests**
```javascript
// In jest.config.js
module.exports = {
  maxWorkers: 1,           // Reduce parallel workers
  workerIdleMemoryLimit: '512MB'
}
```

### **Performance Optimization**

**🚀 Faster Builds**
- Use `npm ci` instead of `npm install`
- Enable all relevant caches
- Use smaller Docker base images
- Optimize Docker layer caching

**💾 Cache Optimization**
```yaml
caches:
  - node              # npm/yarn packages
  - docker            # Docker layers
  - pnpm              # pnpm store
```

## 📈 Monitoring & Metrics

The pipeline generates several artifacts for monitoring:
- **`eslint-report.json`** - Code quality metrics
- **`junit.xml`** - Test results (unit tests)
- **`junit-integration.xml`** - Integration test results  
- **`coverage/lcov.info`** - Coverage reports
- **`trivy-report.json`** - Container security scan
- **`audit-results.json`** - Dependency vulnerability scan
- **`load-test-results.json`** - Performance test results

## 🔗 Advanced Features

### **Custom Pipeline Triggers**
```yaml
custom:
  performance-benchmark:
    - step: # Extended performance testing
  security-audit:
    - step: # Comprehensive security scan
  database-migration:
    - step: # Database migration testing
```

### **Multi-Environment Deployment**
```yaml
branches:
  main:      # Production deployment
  staging:   # Staging deployment  
  develop:   # Development deployment
```

### **Container Registry Integration**
```yaml
script:
  - docker build -t $DOCKER_REGISTRY/app:$BITBUCKET_BUILD_NUMBER .
  - docker push $DOCKER_REGISTRY/app:$BITBUCKET_BUILD_NUMBER
```

## 🔗 Related Templates

- **[React/Next.js Template](../react-nextjs/)** - Frontend applications
- **[WordPress VIP Template](../wordpress-vip/)** - WordPress development
- **[Python FastAPI Template](../python-fastapi/)** - Python web services

## 📄 License

MIT License - Use freely in your projects.

---

**Maintained by Project Assistant** • Last Updated: September 2025