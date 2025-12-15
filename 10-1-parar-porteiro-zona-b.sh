#!/bin/bash

set -e

AWS_PROFILE="valmir"
AWS_REGION="us-east-1"
NOME_PORTEIRO="bia-porteiro-zona-b"

echo "Parando porteiro zona B..."

# Buscar Instance ID do porteiro zona B
INSTANCE_ID=$(aws ec2 describe-instances \
    --filters "Name=tag:Name,Values=$NOME_PORTEIRO" "Name=instance-state-name,Values=running" \
    --query 'Reservations[].Instances[].InstanceId' \
    --output text \
    --profile $AWS_PROFILE \
    --region $AWS_REGION)

if [ -z "$INSTANCE_ID" ] || [ "$INSTANCE_ID" = "None" ]; then
    echo "❌ Porteiro $NOME_PORTEIRO não encontrado ou já está parado"
    exit 1
fi

echo "Porteiro encontrado: $INSTANCE_ID"
echo "Parando instância..."

# Parar instância
aws ec2 stop-instances \
    --instance-ids $INSTANCE_ID \
    --profile $AWS_PROFILE \
    --region $AWS_REGION \
    --query 'StoppingInstances[0].CurrentState.Name' \
    --output text

echo ""
echo "✅ Comando de parada enviado!"
echo "Instance ID: $INSTANCE_ID"
echo "Status: Parando..."
echo ""
echo "Aguarde alguns minutos para a instância parar completamente."
echo "Túneis SSM serão desconectados automaticamente."
