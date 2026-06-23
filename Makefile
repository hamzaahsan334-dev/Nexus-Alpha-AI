.PHONY: help install run test lint format clean docker docker-up docker-down security-check setup-dev

# Default target
help:
	@echo "NexusAlpha AI - AI Hedge Fund Research Agent"
	@echo ""
	@echo "Available commands:"
	@echo "  install        Install project dependencies"
	@echo "  install-dev    Install dependencies with dev tools"
	@echo "  run            Start the FastAPI server"
	@echo "  run-prod       Start server with production settings"
	@echo "  test           Run test suite"
	@echo "  test-cov       Run tests with coverage report"
	@echo "  lint           Run code quality checks"
	@echo "  lint-fix       Auto-fix linting issues"
	@echo "  format         Format code with Black"
	@echo "  security       Run security scan"
	@echo "  docker         Build Docker image"
	@echo "  docker-up      Start Docker containers"
	@echo "  docker-down    Stop Docker containers"
	@echo "  docker-clean   Remove all Docker artifacts"
	@echo "  setup-dev      Complete development setup"
	@echo "  clean          Remove generated files"
	@echo ""

# Installation
install:
	@echo "Installing dependencies..."
	pip install --upgrade pip
	pip install -r requirements.txt
	@echo "✓ Dependencies installed"

install-dev: install
	@echo "Installing dev dependencies..."
	pip install pytest pytest-cov pytest-asyncio ruff black bandit mypy
	@echo "✓ Dev dependencies installed"

# Server
run:
	@echo "Starting NexusAlpha server..."
	python main.py

run-prod:
	@echo "Starting in production mode..."
	uvicorn main:app --host 0.0.0.0 --port 8000 --workers 4 --log-level info

# Testing
test:
	@echo "Running tests..."
	pytest -v

test-cov:
	@echo "Running tests with coverage..."
	pytest --cov=. --cov-report=term-missing --cov-report=html
	@echo "Coverage report generated in htmlcov/"

# Code Quality
lint:
	@echo "Running linter..."
	ruff check .
	@echo "Checking formatting..."
	black --check .

lint-fix:
	@echo "Fixing lint issues..."
	ruff check . --fix
	black .
	@echo "✓ Code formatted"

format:
	@echo "Formatting code..."
	black .
	ruff check . --select I --fix
	@echo "✓ Code formatted"

# Security
security-check:
	@echo "Running security scan..."
	bandit -r . -ll
	@echo "✓ Security scan complete"

# Docker
docker:
	@echo "Building Docker image..."
	docker build -t nexus-alpha-ai:latest .
	@echo "✓ Docker image built"

docker-up:
	@echo "Starting Docker containers..."
	docker-compose up -d
	@echo "✓ Containers started"
	@echo "API available at http://localhost:8000"
	@echo "API docs at http://localhost:8000/docs"

docker-down:
	@echo "Stopping Docker containers..."
	docker-compose down
	@echo "✓ Containers stopped"

docker-clean: docker-down
	@echo "Cleaning Docker artifacts..."
	docker-compose rm -f
	docker image prune -f
	@echo "✓ Docker cleaned"

# Setup
setup-dev: install-dev
	@echo "Setting up pre-commit hooks..."
	@if [ -d ".git" ]; then \
		echo "Git repository detected, setting up hooks..."; \
		git config core.hooksPath .githooks 2>/dev/null || true; \
		echo "✓ Git hooks configured"; \
	else \
		echo "No Git repository detected, skipping hooks"; \
	fi
	@echo "✓ Development setup complete"

# Clean
clean:
	@echo "Cleaning generated files..."
	find . -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name "*.pyc" -delete 2>/dev/null || true
	find . -type f -name "*.pyo" -delete 2>/dev/null || true
	find . -type d -name "*.egg-info" -exec rm -rf {} + 2>/dev/null || true
	find . -type d -name ".pytest_cache" -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name ".coverage" -delete 2>/dev/null || true
	rm -rf build/ dist/ .coverage htmlcov/ .pytest_cache/ .ruff_cache/ .mypy_cache/
	@echo "✓ Cleaned"
