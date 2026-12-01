# Inicializa Docker Swarm en este computador (este nodo queda como manager)
docker swarm init
docker node ls
Write-Host ""
Write-Host "Para agregar un nodo WORKER, ejecute en el manager:  docker swarm join-token worker"
Write-Host "Para agregar un nodo MANAGER, ejecute en el manager: docker swarm join-token manager"
