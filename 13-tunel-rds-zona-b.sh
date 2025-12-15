#!/bin/bash

set -e

AWS_PROFILE="valmir"
AWS_REGION="us-east-1"
NOME_PORTEIRO="bia-porteiro-zona-b"
NOME_RDS="bia"
PORTA_LOCAL="5435"

echo "Criando túnel RDS via porteiro zona B..."

# Buscar Instance ID do porteiro zona B
INSTANCE_ID=$(aws ec2 describe-instances \
    --filters "Name=tag:Name,Values=$NOME_PORTEIRO" "Name=instance-state-name,Values=running" \
    --query 'Reservations[].Instances[].InstanceId' \
    --output text \
    --profile $AWS_PROFILE \
    --region $AWS_REGION)

if [ -z "$INSTANCE_ID" ] || [ "$INSTANCE_ID" = "None" ]; then
    echo "Erro: Porteiro $NOME_PORTEIRO não encontrado ou não está rodando"
    exit 1
fi

echo "Porteiro encontrado: $INSTANCE_ID"

# Buscar endpoint do RDS
DNS_PRIVADO_DO_RDS=$(aws rds describe-db-instances \
    --db-instance-identifier $NOME_RDS \
    --query 'DBInstances[0].Endpoint.Address' \
    --output text \
    --profile $AWS_PROFILE \
    --region $AWS_REGION)

if [ -z "$DNS_PRIVADO_DO_RDS" ]; then
    echo "Erro: RDS $NOME_RDS não encontrado"
    exit 1
fi

echo "RDS endpoint: $DNS_PRIVADO_DO_RDS"
echo "Porta local: $PORTA_LOCAL"
echo ""
echo "Iniciando túnel SSM..."
echo "Para conectar no DBeaver use:"
echo "  Host: localhost"
echo "  Port: $PORTA_LOCAL"
echo "  Database: bia"
echo "  Username: postgres"
echo "  Password: Formacaoaws83"
echo ""
echo "Pressione Ctrl+C para encerrar o túnel"
echo ""

# Criar túnel SSM
aws ssm start-session \
    --target $INSTANCE_ID \
    --document-name AWS-StartPortForwardingSessionToRemoteHost \
    --parameters "{\"host\":[\"$DNS_PRIVADO_DO_RDS\"],\"portNumber\":[\"5432\"],\"localPortNumber\":[\"$PORTA_LOCAL\"]}" \
    --profile $AWS_PROFILE \
    --region $AWS_REGION
