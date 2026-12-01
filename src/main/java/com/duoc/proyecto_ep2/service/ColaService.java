package com.duoc.proyecto_ep2.service;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import software.amazon.awssdk.regions.Region;
import software.amazon.awssdk.services.sqs.SqsClient;
import software.amazon.awssdk.services.sqs.model.SendMessageRequest;

/**
 * Productor de mensajes: envia eventos a la cola SQS de AWS.
 * Si la cola no esta configurada o falla, la API sigue funcionando.
 */
@Service
public class ColaService {

    private static final Logger log = LoggerFactory.getLogger(ColaService.class);

    private final String queueUrl;
    private final String region;
    private SqsClient cliente;

    public ColaService(@Value("${aws.sqs.queue-url:}") String queueUrl,
                       @Value("${aws.region:us-east-1}") String region) {
        this.queueUrl = queueUrl;
        this.region = region;
    }

    public void enviarMensaje(String cuerpo) {
        if (queueUrl == null || queueUrl.isBlank()) {
            log.info("Cola SQS no configurada, no se envia mensaje");
            return;
        }
        try {
            if (cliente == null) {
                cliente = SqsClient.builder().region(Region.of(region)).build();
            }
            cliente.sendMessage(SendMessageRequest.builder()
                    .queueUrl(queueUrl)
                    .messageBody(cuerpo)
                    .build());
            log.info("Mensaje enviado a SQS: {}", cuerpo);
        } catch (Exception e) {
            log.warn("No se pudo enviar el mensaje a SQS: {}", e.getMessage());
        }
    }
}
