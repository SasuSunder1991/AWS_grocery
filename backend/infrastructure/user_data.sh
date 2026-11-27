#!/bin/bash
set -e

# Docker und Git installieren
dnf install -y docker git

# Docker starten
systemctl enable --now docker

# GroceryMate herunterladen
git clone --branch version2 https://github.com/SasuSunder1991/AWS_grocery.git /opt/grocerymate

# Backend-Verzeichnis öffnen
cd /opt/grocerymate/backend

# Docker-Image erstellen
docker build -t grocerymate-app .

# GroceryMate-Container starten
docker run -d --restart always \
  --name grocerymate \
  -p 5000:5000 \
  grocerymate-app