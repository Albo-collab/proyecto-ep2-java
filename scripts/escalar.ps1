# Cambia el numero de replicas del microservicio. Ejemplo: .\scripts\escalar.ps1 -Replicas 4
param([int]$Replicas = 4)
docker service scale ep3_app=$Replicas
docker service ls
