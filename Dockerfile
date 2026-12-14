# syntax=docker/dockerfile:1

FROM python:3.15-slim

# Set working directory
WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    git \
    && rm -rf /var/lib/apt/lists/*

# Copy project files
COPY pyproject.toml ./
COPY src/ ./src/
COPY tests/ ./tests/

# Install Python dependencies
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -e ".[dev]"

# Set environment variables
ENV PYTHONUNBUFFERED=1
ENV PYTHONDONTWRITEBYTECODE=1

# Run the tests as an unprivileged user. It owns /app because pytest writes
# its cache and the coverage report there.
RUN useradd --create-home --uid 10001 tester && chown -R tester /app
USER tester

# Default command runs tests, once, and exits: there is no long-running
# process for a HEALTHCHECK to probe.
#checkov:skip=CKV_DOCKER_2:one-shot test image, nothing long-running to health-check
CMD ["pytest"]
