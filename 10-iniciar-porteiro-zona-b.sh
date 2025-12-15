#!/bin/bash

set -e

AWS_PROFILE="valmir"
AWS_REGION="us-east-1"
NOME_PORTEIRO="bia-porteiro-zona-b"

echo "Iniciando porteiro zona B..."

# Buscar Instance ID do porteiro zona B
INSTANCE_ID=$(aws ec2 describe-instances \
    --filters "Name=tag:Name,Values=$NOME_PORTEIRO" \
    --query 'Reservations[].Instances[].InstanceId' \
    --output text \
    --profile $AWS_PROFILE \
    --region $AWS_REGION)

if [ -z "$INSTANCE_ID" ] || [ "$INSTANCE_ID" = "None" ]; then
    echo "❌ Porteiro $NOME_PORTEIRO não encontrado"
    exit 1
fi

# Verificar estado atual
CURRENT_STATE=$(aws ec2 describe-instances \
    --instance-ids $INSTANCE_ID \
    --query 'Reservations[0].Instances[0].State.Name' \
    --output text \
    --profile $AWS_PROFILE \
    --region $AWS_REGION)

echo "Porteiro encontrado: $INSTANCE_ID"
echo "Estado atual: $CURRENT_STATE"

if [ "$CURRENT_STATE" = "running" ]; then
    echo "✅ Porteiro já está rodando!"
    exit 0
fi

if [ "$CURRENT_STATE" = "pending" ]; then
    echo "⏳ Porteiro já está iniciando..."
else
    echo "Iniciando instância..."
    
    # Iniciar instância
    aws ec2 start-instances \
        --instance-ids $INSTANCE_ID \
        --profile $AWS_PROFILE \
        --region $AWS_REGION \
        --query 'StartingInstances[0].CurrentState.Name' \
        --output text
fi

echo ""
echo "⏳ Aguardando instância ficar online..."

# Aguardar instância ficar running
aws ec2 wait instance-running \
    --instance-ids $INSTANCE_ID \
    --profile $AWS_PROFILE \
    --region $AWS_REGION

# Obter novo IP público
PUBLIC_IP=$(aws ec2 describe-instances \
    --instance-ids $INSTANCE_ID \
    --query 'Reservations[0].Instances[0].PublicIpAddress' \
    --output text \
    --profile $AWS_PROFILE \
    --region $AWS_REGION)

echo ""
echo "✅ Porteiro zona B iniciado com sucesso!"
echo "Instance ID: $INSTANCE_ID"
echo "IP Público: $PUBLIC_IP"
echo "Status: Running"
echo ""
echo "⏳ Aguarde 2-3 minutos para SSM agent ficar online"
echo "Depois execute: ./tunel-api-ecs-zona-b.sh"
