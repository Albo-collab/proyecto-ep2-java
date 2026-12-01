# Funcion serverless: funcion-productos (AWS Lambda)

Consumidor de la cola SQS `cola-productos`. Cada vez que el microservicio crea
un producto, envia un mensaje JSON a la cola y esta funcion lo procesa.

- Runtime: Python 3.12
- Handler: `lambda_function.lambda_handler`
- Rol: `LabRole` (AWS Academy Learner Lab)
- Origen del evento: SQS `cola-productos`, tamano de lote 1

## Despliegue
Lo hace el pipeline (`infra/provision.sh`). Para hacerlo a mano:
1. Consola de AWS -> Lambda -> Crear funcion `funcion-productos` (Python 3.12, rol LabRole).
2. Pegar el contenido de `lambda_function.py` y presionar Deploy.
3. Agregar desencadenador: SQS -> `cola-productos` -> lote 1.

## Prueba
1. SQS -> `cola-productos` -> Enviar y recibir mensajes -> enviar `{"evento":"prueba","nombre":"Pan"}`.
2. Lambda -> Monitorear -> Ver registros de CloudWatch.
3. Debe verse la linea `Mensaje recibido de la cola: ...`.
