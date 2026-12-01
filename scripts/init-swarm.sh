#!/usr/bin/env bash
# Inicializa Docker Swarm (Linux). Este nodo queda como manager.
docker swarm init || true
docker node ls
echo
echo "Token para agregar un WORKER:"
docker swarm join-token worker
echo "Token para agregar un MANAGER:"
docker swarm join-token manager
