# Proyecto EP - Microservicio de Productos y Categorias

Microservicio REST (Java, Spring Boot, MySQL) para la asignatura JVY0101 (Duoc UC).
Incluye contenedores Docker, Docker Swarm, pipeline CI/CD, cola SQS, funcion serverless (Lambda) y API Gateway.

## Integrantes
- Ivo Arias

## Arquitectura

```
Postman -> API Gateway (clave de API) -> Microservicio en Docker Swarm (2+ replicas)
                                              |-> MySQL (contenedor)
                                              |-> Cola SQS (productor)
                                                      |-> Lambda (consumidor) -> CloudWatch
```

## Requisitos
- Java 17+ (para ejecutar sin Docker), Git, Docker Desktop, MySQL (solo sin Docker)
- Cuenta AWS Academy Learner Lab (SQS, Lambda, API Gateway, EC2)

## 1. Ejecutar sin Docker
1. `git clone https://github.com/Albo-collab/proyecto-ep2-java.git` y `cd proyecto-ep2-java`
2. Ajustar la contrasena de MySQL en `src/main/resources/application.properties`
3. `.\mvnw.cmd clean package`
4. `java -jar target/proyecto-ep2-0.0.1-SNAPSHOT.jar`
5. API en `http://localhost:8081/api/productos`

## 2. Docker (imagen del microservicio)
```
docker build -t proyecto-ep2:latest .
```
El `Dockerfile` usa dos etapas (compilacion con JDK y ejecucion con JRE), usuario sin privilegios y limita la memoria de la JVM.

## 3. Docker Swarm (cluster)
Archivos: `docker-compose.yml`, `scripts/init-swarm.ps1`, `scripts/init-swarm.sh`, `scripts/desplegar-local.ps1`, `scripts/escalar.ps1`.

**Inicializar el cluster (nodo manager):**
```
docker swarm init
```
**Agregar un nodo worker:**
1. En el manager: `docker swarm join-token worker` (muestra un comando con token).
2. Ejecutar ese comando en la maquina que sera worker, por ejemplo:
   `docker swarm join --token <TOKEN> <IP_MANAGER>:2377`

**Agregar otro nodo manager:**
1. En el manager: `docker swarm join-token manager`
2. Ejecutar el comando que muestra en la nueva maquina.

Se pueden ver los nodos con `docker node ls`. Puertos a permitir entre nodos: 2377/tcp, 7946/tcp y udp, 4789/udp.

**Desplegar los servicios:**
```
docker build -t proyecto-ep2:latest .
docker stack deploy --resolve-image never -c docker-compose.yml ep3
docker stack services ep3
```
**Escalar (subir o bajar replicas):**
```
docker service scale ep3_app=4
docker service ls
```
Decisiones tecnicas: 2 replicas del servicio para disponibilidad, `restart_policy` y `update_config` (actualizacion gradual) para mantenibilidad, MySQL fijado al nodo manager con volumen persistente, red overlay propia para escalar a varios nodos.

## 4. CI/CD (GitHub Actions)
Archivo: `.github/workflows/ci-cd.yml`. Se ejecuta con cada push a `main` o `develop`.

| Etapa | Que hace |
|---|---|
| Build y Test | Compila con Maven y ejecuta pruebas con MySQL temporal |
| Construir imagen Docker | Genera la imagen del microservicio |
| Provisionar servicios cloud | Ejecuta `infra/provision.sh`: crea la cola SQS, la Lambda y su desencadenador |
| Desplegar en Docker Swarm | Copia la imagen a la instancia EC2 y ejecuta `docker stack deploy` |

Secretos requeridos (GitHub -> Settings -> Secrets and variables -> Actions):
`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_SESSION_TOKEN` (cambian en cada sesion del Learner Lab), `EC2_HOST` (IP elastica) y `EC2_SSH_KEY` (contenido del archivo .pem).

## 5. Servicios cloud
- Cola: SQS `cola-productos`. El microservicio publica un mensaje al crear un producto.
- Funcion: `serverless/funcion-productos` (Lambda Python) consume la cola. Ver su README.
- Servidor: instancia EC2 iniciada con `infra/user-data-ec2.sh` (instala Docker e inicia Swarm).
- API Gateway: API REST `api-ep2`, recurso `{proxy+}` con integracion HTTP hacia `http://<IP_EC2>:8081/api/{proxy}`, clave de API obligatoria y plan de uso con limite de peticiones.

## Endpoints
| Metodo | URL | Descripcion |
|---|---|---|
| GET | /api/categorias | Listar categorias |
| POST | /api/categorias | Crear categoria |
| PUT | /api/categorias/{id} | Actualizar categoria |
| DELETE | /api/categorias/{id} | Eliminar categoria |
| GET | /api/productos | Listar productos |
| GET | /api/productos/{id} | Obtener producto |
| POST | /api/productos | Crear producto (envia mensaje a la cola) |
| PUT | /api/productos/{id} | Actualizar producto |
| DELETE | /api/productos/{id} | Eliminar producto |

Ejemplos:
```json
{ "nombre": "Bebidas", "descripcion": "Bebidas frias" }
{ "nombre": "Jugo", "precio": 1500, "descripcion": "Jugo natural", "categoria": { "id": 1 } }
```

## Estructura
```
src/main/java/.../model, repository, service, controller, exception
Dockerfile, docker-compose.yml, scripts/, infra/, serverless/, .github/workflows/
```

## Ramas
`main` (estable), `develop` (integracion), `feature/*` (funcionalidades)
