# Construye la imagen y despliega el stack en Docker Swarm (local)
docker build -t proyecto-ep2:latest .
docker stack deploy --resolve-image never -c docker-compose.yml ep3
docker stack services ep3
