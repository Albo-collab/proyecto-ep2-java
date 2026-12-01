#!/usr/bin/env bash
# Provisiona y configura los servicios cloud: cola SQS, funcion Lambda y su desencadenador.
# Es idempotente: se puede ejecutar muchas veces sin duplicar recursos.
set -euo pipefail

REGION="${AWS_DEFAULT_REGION:-us-east-1}"
QUEUE_NAME="cola-productos"
FUNCTION_NAME="funcion-productos"

ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
ROLE_ARN="arn:aws:iam::${ACCOUNT_ID}:role/LabRole"
echo ">> Cuenta AWS: ${ACCOUNT_ID}"

echo ">> 1/3 Cola SQS"
QUEUE_URL=$(aws sqs create-queue --queue-name "${QUEUE_NAME}" --region "${REGION}" --query QueueUrl --output text)
QUEUE_ARN=$(aws sqs get-queue-attributes --queue-url "${QUEUE_URL}" --attribute-names QueueArn --region "${REGION}" --query Attributes.QueueArn --output text)
echo "   Cola lista: ${QUEUE_URL}"

echo ">> 2/3 Funcion Lambda"
(cd serverless/funcion-productos && zip -q -j ../../function.zip lambda_function.py)
if aws lambda get-function --function-name "${FUNCTION_NAME}" --region "${REGION}" >/dev/null 2>&1; then
  aws lambda update-function-code --function-name "${FUNCTION_NAME}" --zip-file fileb://function.zip --region "${REGION}" >/dev/null
  aws lambda wait function-updated-v2 --function-name "${FUNCTION_NAME}" --region "${REGION}"
  echo "   Funcion actualizada"
else
  aws lambda create-function --function-name "${FUNCTION_NAME}" --runtime python3.12 \
    --handler lambda_function.lambda_handler --role "${ROLE_ARN}" \
    --zip-file fileb://function.zip --region "${REGION}" >/dev/null
  aws lambda wait function-active-v2 --function-name "${FUNCTION_NAME}" --region "${REGION}"
  echo "   Funcion creada"
fi

echo ">> 3/3 Desencadenador SQS -> Lambda"
EXISTE=$(aws lambda list-event-source-mappings --function-name "${FUNCTION_NAME}" \
  --event-source-arn "${QUEUE_ARN}" --region "${REGION}" \
  --query 'length(EventSourceMappings)' --output text)
if [ "${EXISTE}" = "0" ]; then
  aws lambda create-event-source-mapping --function-name "${FUNCTION_NAME}" \
    --event-source-arn "${QUEUE_ARN}" --batch-size 1 --region "${REGION}" >/dev/null
  echo "   Desencadenador creado"
else
  echo "   Desencadenador ya existia"
fi
echo ">> Servicios cloud listos"
