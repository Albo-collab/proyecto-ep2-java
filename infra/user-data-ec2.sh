#!/bin/bash
# Script de inicio de la instancia EC2: instala Docker e inicia Docker Swarm (nodo manager)
dnf update -y
dnf install -y docker git
systemctl enable --now docker
usermod -aG docker ec2-user
docker swarm init || true
