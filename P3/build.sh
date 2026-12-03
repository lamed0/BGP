#!/bin/bash
# Build the Part 3 auto-configured router Docker image (uses Part 1 base image)
set -e

echo "Building Part 3 router image (router-mlamrani3:P3)..."
docker build -f Dockerfile.router -t router-mlamrani3:P3 .

echo "Part 3 router image built successfully!"
