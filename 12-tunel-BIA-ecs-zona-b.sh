#!/bin/bash

set -e

AWS_PROFILE="valmir"
AWS_REGION="us-east-1"
PORTEIRO_INSTANCE_ID="i-0c0b2c5b599dc37fd"
ECS_PRIVATE_IP="172.31.13.204"
PORTA_LOCAL="3002"

echo "Criando túnel para API ECS via porteiro zona B..."
echo "Porteiro: $PORTEIRO_INSTANCE_ID"
echo "API ECS: $ECS_PRIVATE_IP:8080"
echo "Porta local: $PORTA_LOCAL"
echo ""
echo "Após conectar, acesse:"
echo "  API: http://localhost:3002/api/versao"
echo "  Tarefas: http://localhost:3002/api/tarefas"
echo ""
echo "Pressione Ctrl+C para encerrar o túnel"
echo ""

# Criar túnel SSM para API ECS
aws ssm start-session \
    --target $PORTEIRO_INSTANCE_ID \
    --document-name AWS-StartPortForwardingSessionToRemoteHost \
    --parameters "{\"host\":[\"$ECS_PRIVATE_IP\"],\"portNumber\":[\"8080\"],\"localPortNumber\":[\"$PORTA_LOCAL\"]}" \
    --profile $AWS_PROFILE \
    --region $AWS_REGION
