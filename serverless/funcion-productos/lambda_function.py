import json


def lambda_handler(event, context):
    """Consumidor de la cola SQS: se ejecuta cada vez que llega un mensaje."""
    for registro in event["Records"]:
        cuerpo = registro["body"]
        print("Mensaje recibido de la cola: " + cuerpo)
        try:
            datos = json.loads(cuerpo)
            print("Evento: " + str(datos.get("evento")) + " | Producto: " + str(datos.get("nombre")))
        except ValueError:
            print("El mensaje no es JSON, se registra como texto")
    return {"statusCode": 200, "body": json.dumps("Mensajes procesados")}
