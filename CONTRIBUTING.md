# Contributing to NexusAlpha AI

Thank you for your interest in contributing to NexusAlpha AI! This document provides guidelines and instructions for contributing to this project.

## 🎯 Ways to Contribute

There are many ways you can contribute to NexusAlpha AI:

1. **Report Bugs** - Found something that's not working? Open an issue
2. **Suggest Features** - Have an idea for improvement? We'd love to hear it
3. **Fix Bugs** - Help us squash bugs in the codebase
4. **Add Features** - Implement new capabilities
5. **Improve Documentation** - Help others understand and use the system
6. **Add Data Sources** - Integrate new financial data APIs
7. **Create Agents** - Build new specialist analysis agents
8. **Write Tests** - Improve our test coverage

## 🚀 Getting Started

### 1. Fork and Clone

```bash
# Fork the repository on GitHub, then clone your fork
git clone https://github.com/YOUR-USERNAME/NexusAlpha-AI.git
cd NexusAlpha-AI
```

### 2. Set Up Development Environment

```bash
# Create virtual environment
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate

# Install dependencies
pip install -r requirements.txt

# Install development tools
pip install pytest pytest-cov ruff black bandit mypy
```

### 3. Configure Environment Variables

```bash
# Copy and configure environment file
cp .env.example .env

# Edit .env with your API keys
# OPENAI_API_KEY=sk-...
# ANTHROPIC_API_KEY=claude-...
# NEWSAPI_KEY=...
```

### 4. Create a Feature Branch

```bash
# Create a descriptive branch name
git checkout -b feature/your-feature-name
# or
git checkout -b fix/bug-description
```

## 📝 Development Workflow

### Code Style

We follow PEP 8 standards with these specific conventions:

- **Line length**: 120 characters maximum
- **Indentation**: 4 spaces (no tabs)
- **Imports**: Organized with isort, grouped by standard library → third-party → local
- **Type hints**: Encouraged but not required for all new code
- **Docstrings**: Required for all public functions and classes

### Before You Code

1. **Check existing issues/PRs** - Avoid duplicate work
2. **Discuss your approach** - Open an issue or comment on existing one
3. **Write tests** - All new features should have tests
4. **Update documentation** - Keep README and docs current

### Code Quality Checks

Before committing, run these checks:

```bash
# Format code with Black
black .

# Sort imports with isort (via ruff)
ruff check . --select I --fix

# Run linter
ruff check .

# Run tests
pytest

# Security scan
bandit -r .
```

### Commit Messages

We follow [Conventional Commits](https://www.conventionalcommits.org/) specification:

```
<type>(<scope>): <description>

[optional body]

[optional footer(s)]
```

**Types:**
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation changes
- `style`: Code style changes (formatting, no logic changes)
- `refactor`: Code refactoring
- `test`: Adding or updating tests
- `chore`: Maintenance tasks

**Examples:**
```
feat(sentiment): add Reddit sentiment analysis
fix(agent_graph): fix state management in risk node
docs(readme): update API documentation
test(tools): add unit tests for fundamental tools
```

## 🧪 Testing

### Running Tests

```bash
# Run all tests
pytest

# Run with coverage
pytest --cov=. --cov-report=html

# Run specific test file
pytest tests/test_sentiment_tools.py

# Run tests matching keyword
pytest -k sentiment

# Run slow tests
pytest -m slow
```

### Writing Tests

Create test files in `tests/` directory following this pattern:

```python
import pytest
from tools.sentiment_tools import get_news_sentiment_tool

def test_news_sentiment_tool():
    result = get_news_sentiment_tool.invoke({"ticker": "AAPL"})
    assert result is not None
    assert "sentiment_score" in result

@pytest.mark.asyncio
async def test_async_sentiment():
    # Test async functionality
    pass
```

**Test Guidelines:**
- Name test files: `test_<module>.py`
- Name test functions: `test_<functionality>()`
- Use descriptive test names that explain what's being tested
- One assertion per test when possible
- Use fixtures for common setup
- Mock external API calls to avoid rate limits and costs

## 📚 Adding New Features

### New Data Source Tools

1. Create file in `tools/` directory (e.g., `tools/crypto_tools.py`)
2. Implement tool functions with proper error handling
3. Add exports to `tools/__init__.py`
4. Write tests in `tests/test_crypto_tools.py`
5. Update README with new capabilities

### New Analysis Agent

1. Define agent prompt in `hedge_fund_prompts.py`
2. Create agent function in `crew_agents.py`
3. Add node function in `agent_graph.py`
4. Update workflow graph in `build_graph()`
5. Add output model in `models.py`
6. Write integration tests

### New API Endpoint

1. Add endpoint in `main.py`
2. Create request/response models using Pydantic
3. Add endpoint documentation with docstrings
4. Update API section in README
5. Add endpoint tests in `tests/test_api.py`

## 🔍 Pull Request Process

### Before Submitting

1. **Update documentation** - README, code comments, etc.
2. **Add tests** - All new features should have test coverage
3. **Run quality checks** - Black, ruff, pytest
4. **Update CHANGELOG.md** - Add entry under "Unreleased" section
5. **Squash commits** - Clean up commit history if needed

### PR Checklist

- [ ] Code follows style guidelines (black + ruff)
- [ ] Tests pass locally
- [ ] New tests added for new features
- [ ] Documentation updated (README, docstrings)
- [ ] CHANGELOG.md updated
- [ ] PR description explains changes clearly
- [ ] Linked related issues if applicable

### PR Description Template

```markdown
## Description
Brief description of what this PR does

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Breaking change
- [ ] Documentation update

## Testing
- [ ] Tests pass locally
- [ ] New tests added for new features
- [ ] Manual testing completed

## Screenshots (if applicable)
Add screenshots of new UI/features

## Checklist
- [ ] My code follows the project's style guidelines
- [ ] I have performed a self-review of my code
- [ ] I have commented my code, particularly in hard-to-understand areas
- [ ] I have made corresponding changes to the documentation
- [ ] My changes generate no new warnings
- [ ] I have added tests that prove my fix is effective or that my feature works
- [ ] New and existing unit tests pass locally with my changes
```

## 🐛 Reporting Bugs

### Bug Report Template

```markdown
**Describe the bug**
Clear and concise description of what the bug is.

**To Reproduce**
Steps to reproduce the behavior:
1. Run command '...'
2. Call endpoint '....'
3. See error

**Expected behavior**
What you expected to happen.

**Actual behavior**
What actually happened.

**Environment:**
- OS: [e.g. Ubuntu 22.04, Windows 11]
- Python version: [e.g. 3.11.5]
- Package versions: [run `pip freeze`]

**Additional context**
Add logs, screenshots, or other context.

**Logs:**
```
Paste relevant error logs here
```
```

## 💡 Suggesting Features

### Feature Request Template

```markdown
**Is your feature request related to a problem?**
Clear description of the problem.

**Describe the solution you'd like**
What you want to happen.

**Describe alternatives you've considered**
Any alternative solutions you've considered.

**Additional context**
Mockups, examples, or references.
```

## 📊 Project Architecture

### Key Components

```
NexusAlpha AI/
├── main.py                 # FastAPI server and routes
├── agent_graph.py          # LangGraph workflow orchestration
├── crew_agents.py          # Agent definitions and tools
├── hedge_fund_prompts.py   # System prompts for agents
├── models.py               # Pydantic output models
├── tools/                  # Data source and utility tools
│   ├── sentiment_tools.py
│   ├── fundamental_tools.py
│   ├── technical_tools.py
│   └── report_tools.py
├── tests/                  # Test suite
├── .github/workflows/      # CI/CD pipelines
└── docs/                   # Documentation
```

### Design Principles

1. **Separation of Concerns** - Each agent has one responsibility
2. **Testable** - All functions should be independently testable
3. **Extensible** - Easy to add new data sources and agents
4. **Fault-tolerant** - Graceful degradation on API failures
5. **Documented** - Clear docstrings and README updates

## 🎓 Learning Resources

- [LangGraph Documentation](https://langchain-ai.github.io/langgraph/)
- [LangChain Agents](https://python.langchain.com/docs/modules/agents/)
- [FastAPI Documentation](https://fastapi.tiangolo.com/)
- [Pydantic Models](https://docs.pydantic.dev/)
- [Financial Data APIs](https://github.com/ranaroussi/yfinance)

## 💬 Community

- **GitHub Issues**: Bug reports and feature requests
- **GitHub Discussions**: Questions and general discussion
- **Pull Requests**: Code contributions

## 📜 License

By contributing, you agree that your contributions will be licensed under the MIT License.

## 🙏 Recognition

Contributors will be recognized in:
- README.md contributors section
- Release notes for significant contributions
- GitHub contributors page

---

**Thank you for contributing to NexusAlpha AI!** 🚀

Your contributions make institutional-grade investment research more accessible. Every PR, issue, and discussion helps the entire community grow.
