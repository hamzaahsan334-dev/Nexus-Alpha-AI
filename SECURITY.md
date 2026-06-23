# Security & Environment Setup Guide - NexusAlpha AI

This guide covers secure setup and best practices for running NexusAlpha AI in development and production environments.

## 🔐 Security Best Practices

### API Key Management

**NEVER commit API keys to version control!**

1. Always use `.env` files for local development
2. Add `.env` to `.gitignore` (already done)
3. Use secret management in production:
   - GitHub Secrets for CI/CD
   - AWS Secrets Manager / Azure Key Vault for cloud
   - Docker secrets for containerized deployments

### Required API Keys

| Service | Purpose | Get Key |
|---------|---------|---------|
| OpenAI | GPT-4o for sentiment & alpha generation in NexusAlpha AI | [platform.openai.com](https://platform.openai.com) |
| Anthropic | Claude 3.5 Sonnet for fundamental analysis in NexusAlpha AI | [console.anthropic.com](https://console.anthropic.com) |
| NewsAPI | Financial news data | [newsapi.org](https://newsapi.org) |
| SEC API | SEC filing access | [sec-api.io](https://sec-api.io) |
| Pinecone | Vector database for RAG | [pinecone.io](https://pinecone.io) |
| Alpaca (Optional) | Market data & trading | [alpaca.markets](https://alpaca.markets) |

### API Key Security Tips

```bash
# ✅ DO
- Use environment variables
- Rotate keys regularly
- Use separate keys for dev/prod
- Monitor usage and set alerts

# ❌ DON'T
- Hardcode keys in source code
- Share keys in public repositories
- Use the same key across all environments
- Ignore API usage alerts
```

## 🛡️ Environment Configuration

### Development Setup

```bash
# 1. Create and activate virtual environment
python -m venv venv
source venv/bin/activate  # Linux/Mac
# or
venv\Scripts\activate     # Windows

# 2. Install dependencies
pip install -r requirements.txt

# 3. Create environment file
cp .env.example .env

# 4. Edit .env with your keys (use a text editor)
# nano .env  # Linux/Mac
# notepad .env  # Windows
```

### Environment Variables Reference

```env
# ==========================================
# LLM PROVIDERS (Required)
# ==========================================

# OpenAI (GPT-4o for sentiment & alpha in NexusAlpha AI)
# Get key: https://platform.openai.com/api-keys
OPENAI_API_KEY=sk-proj-...

# Anthropic (Claude 3.5 for fundamentals in NexusAlpha AI)
# Get key: https://console.anthropic.com/account/keys
ANTHROPIC_API_KEY=sk-ant-...

# ==========================================
# DATA SOURCES (Required for full functionality)
# ==========================================

# NewsAPI (Financial news sentiment)
# Get key: https://newsapi.org/register
NEWSAPI_KEY=your_newsapi_key_here

# SEC API (EDGAR filing access)
# Get key: https://sec-api.io/register
SEC_API_KEY=your_sec_api_key_here

# Pinecone (Vector database for RAG)
# Get key: https://app.pinecone.io
PINECONE_API_KEY=your_pinecone_key_here
PINECONE_ENVIRONMENT=us-east-1-aws  # Your Pinecone environment

# ==========================================
# OPTIONAL: Trading & Market Data
# ==========================================

# Alpaca (Market data & paper trading)
# Get key: https://app.alpaca.markets
ALPACA_API_KEY=your_alpaca_key_here
ALPACA_SECRET_KEY=your_alpaca_secret_here

# Reddit API (Social sentiment)
# Get key: https://www.reddit.com/prefs/apps
REDDIT_CLIENT_ID=your_reddit_client_id
REDDIT_CLIENT_SECRET=your_reddit_client_secret

# Twitter/X API (Social sentiment)
# Get key: https://developer.twitter.com
TWITTER_API_KEY=your_twitter_api_key
TWITTER_API_SECRET=your_twitter_api_secret
TWITTER_ACCESS_TOKEN=your_twitter_access_token
TWITTER_ACCESS_SECRET=your_twitter_access_secret

# ==========================================
# OPTIONAL: Application Settings
# ==========================================

# Server configuration
HOST=0.0.0.0
PORT=8000
WORKERS=4

# Logging level (DEBUG, INFO, WARNING, ERROR, CRITICAL)
LOG_LEVEL=INFO

# Enable/disable telemetry (disabled by default)
CREWAI_DISABLE_TELEMETRY=true

# CORS origins (comma-separated for production)
# CORS_ORIGINS=["http://localhost:3000","https://yourdomain.com"]
```

### Production Environment Setup

For production deployment, use environment-specific configuration:

#### Option 1: Docker with Environment File

```bash
# Create production .env
cat > .env.production << EOF
OPENAI_API_KEY=${OPENAI_API_KEY}
ANTHROPIC_API_KEY=${ANTHROPIC_API_KEY}
NEWSAPI_KEY=${NEWSAPI_KEY}
SEC_API_KEY=${SEC_API_KEY}
PINECONE_API_KEY=${PINECONE_API_KEY}
EOF

# Run with docker-compose
docker-compose --env-file .env.production up -d
```

#### Option 2: Cloud Environment Variables

**AWS ECS:**
```bash
# Set environment variables in ECS task definition
aws ecs register-task-definition \
  --cli-input-json file://task-definition.json
```

**Heroku:**
```bash
# Set config vars
heroku config:set OPENAI_API_KEY=sk-proj-...
heroku config:set ANTHROPIC_API_KEY=sk-ant-...
```

**Railway/Render:**
```bash
# Add environment variables in dashboard
# Or use CLI
railway variables set OPENAI_API_KEY=sk-proj-...
```

## 🔒 Security Hardening

### 1. Network Security

```bash
# Use firewall rules to restrict access
# Only allow necessary ports
sudo ufw allow 8000/tcp
sudo ufw enable

# For production, use HTTPS only
# Configure SSL/TLS certificates
# Use Let's Encrypt for free certificates
```

### 2. Rate Limiting

Implement rate limiting in production to prevent abuse:

```python
# Add to main.py
from slowapi import Limiter
from slowapi.util import get_remote_address

limiter = Limiter(key_func=get_remote_address)
app.state.limiter = limiter

@app.post("/api/v1/research")
@limiter.limit("10/minute")  # Limit to 10 requests per minute
async def start_research(request: Request, request_data: ResearchRequest):
    ...
```

### 3. Input Validation

All inputs are validated using Pydantic models:

```python
# Ticker validation
class ResearchRequest(BaseModel):
    ticker: str  # Must be valid ticker symbol
    workflow_mode: str = "full_research"  # Must be one of allowed values
    portfolio_profile: Optional[Dict[str, Any]] = None
```

### 4. Logging and Monitoring

```bash
# Enable detailed logging
export LOG_LEVEL=INFO

# Log files location
/var/log/alphaos/

# Monitor for:
# - API key errors
# - Rate limit exceeded
# - Unusual request patterns
# - Failed authentication attempts
```

## 🐳 Docker Security

### Running as Non-Root User

The Dockerfile already creates a non-root user. Verify with:

```bash
docker exec -it alphaos-api whoami
# Should output: appuser
```

### Docker Secrets (Advanced)

For production Docker deployments:

```yaml
# docker-compose.yml
version: '3.8'

services:
  alphaos:
    build: .
    secrets:
      - openai_key
      - anthropic_key
    
secrets:
  openai_key:
    file: ./secrets/openai_key.txt
  anthropic_key:
    file: ./secrets/anthropic_key.txt
```

### Container Security Scan

```bash
# Scan for vulnerabilities
docker scan alphaos:latest

# Or use Trivy
trivy image alphaos:latest
```

## 🚨 Incident Response

### If API Keys Are Compromised

1. **Immediately rotate the compromised key**
   - OpenAI: https://platform.openai.com/api-keys
   - Anthropic: https://console.anthropic.com/account/keys
   - Update your `.env` file with new keys
   - Restart the application

2. **Check for unauthorized usage**
   - Review API provider usage logs
   - Check for unexpected charges
   - Review application logs for suspicious activity

3. **Update secrets in all environments**
   - Development `.env` files
   - Production environment variables
   - CI/CD pipeline secrets
   - Docker secrets

### Monitoring Checklist

- [ ] API usage alerts set up with providers
- [ ] Application logging enabled
- [ ] Error tracking service configured (e.g., Sentry)
- [ ] Rate limiting active in production
- [ ] Regular security audits scheduled
- [ ] Backup and recovery procedures tested

## 🧪 Testing Your Setup

### Verify Environment Configuration

```bash
# Check if .env file is properly formatted
cat .env | grep -E "^[A-Z_]+=.+$"

# Test environment loading
python -c "from dotenv import load_dotenv; load_dotenv(); import os; print('OPENAI_API_KEY loaded:', 'OPENAI_API_KEY' in os.environ)"
```

### Run Security Scan

```bash
# Install bandit
pip install bandit

# Run security scan
bandit -r . -ll

# Check for hardcoded secrets
grep -r "sk-" . --include="*.py" --exclude-dir=.git
grep -r "key" . --include="*.py" | grep -i "api"
```

### Test API Connections

```python
# test_api_connections.py
import os
from dotenv import load_dotenv

load_dotenv()

def test_openai():
    from langchain_openai import ChatOpenAI
    llm = ChatOpenAI(model_name="gpt-4o")
    response = llm.invoke("Test")
    print("✓ OpenAI API working")

def test_anthropic():
    from langchain_anthropic import ChatAnthropic
    llm = ChatAnthropic(model_name="claude-3-5-sonnet-20240620")
    response = llm.invoke("Test")
    print("✓ Anthropic API working")

if __name__ == "__main__":
    test_openai()
    test_anthropic()
```

## 📚 Additional Resources

- [OWASP API Security Top 10](https://owasp.org/www-project-api-security/)
- [GitHub Security Best Practices](https://docs.github.com/en/code-security/getting-started/github-security-best-practices)
- [Docker Security](https://docs.docker.com/engine/security/)
- [12-Factor App Configuration](https://12factor.net/config)

## 🆘 Troubleshooting

### Common Issues

**Issue: "API key not found" error**
```bash
# Solution: Verify .env file exists and is loaded
ls -la .env
cat .env | grep OPENAI_API_KEY
```

**Issue: "Rate limit exceeded"**
```bash
# Solution: Check API usage and upgrade plan if needed
# Implement exponential backoff in code
```

**Issue: "Module not found"**
```bash
# Solution: Reinstall dependencies
pip install -r requirements.txt --upgrade
```

---

**Remember**: Security is an ongoing process. Regularly review and update your security practices.

For security concerns or vulnerabilities, please email: ismail@example.com
