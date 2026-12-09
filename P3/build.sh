#!/bin/bash
# Build the Part 3 auto-configured router Docker image (and missing Part 1 base images)
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
P1_DIR="$SCRIPT_DIR/../P1"

# Ensure Part 1 base router image exists locally
if ! docker image inspect router-mlamrani:latest >/dev/null 2>&1; then
    echo "Base image router-mlamrani:latest not found — building from P1..."
    docker build -f "$P1_DIR/router.Dockerfile" -t router-mlamrani:latest "$P1_DIR"
fi

# Ensure Part 1 base host image exists locally
if ! docker image inspect host-mlamrani:latest >/dev/null 2>&1; then
    echo "Base image host-mlamrani:latest not found — building from P1..."
    sed 's/\\ *$/\\/' "$P1_DIR/host.Dockerfile" | docker build -t host-mlamrani:latest -f - "$P1_DIR"
fi

echo "Building Part 3 router image (router-mlamrani3:P3)..."
docker build -f "$SCRIPT_DIR/Dockerfile.router" -t router-mlamrani3:P3 "$SCRIPT_DIR"

echo "Part 3 images are ready!"
