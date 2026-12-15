FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04
# Ubuntu 24.04 supplies PostgreSQL 16 client utilities.
RUN apt-get update \
 && apt-get install -y --no-install-recommends postgresql-client python3 \
 && rm -rf /var/lib/apt/lists/*
