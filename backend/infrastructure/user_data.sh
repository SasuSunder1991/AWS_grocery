#!/bin/bash
set -e

# Docker und AWS CLIinstallieren
dnf install -y docker awscli-2

# Docker starten
systemctl enable --now docker

# ECR-Konfiguration
AWS_REGION="eu-central-1"
ECR_REGISTRY="614099836812.dkr.ecr.eu-central-1.amazonaws.com"
IMAGE_URI="$ECR_REGISTRY/grocerymate-backend:${app_image_tag}"

# Bei Amazon ECR anmelden
aws ecr get-login-password --region "$AWS_REGION" \
  | docker login --username AWS --password-stdin "$ECR_REGISTRY"

# Docker-Image aus ECR herunterladen
docker pull "$IMAGE_URI"


# GroceryMate-Container starten
docker run -d --restart always \
  -e PUBLIC_BASE_URL="${public_base_url}" \
  --name grocerymate \
  -e DEPLOYMENT_ENV=aws \
  -e AWS_DEFAULT_REGION=eu-central-1 \
  -p 5000:5000 \
  "$IMAGE_URI"