#!/bin/bash

AWS_PROFILE="valmir"
AWS_REGION="us-east-1"
NOME="bia-dev"

echo "Executando migrations no RDS via instância $NOME..."

# Buscar instance ID
INSTANCE_ID=$(aws ec2 describe-instances \
    --filters "Name=tag:Name,Values=$NOME" "Name=instance-state-name,Values=running" \
    --query 'Reservations[0].Instances[0].InstanceId' \
    --output text \
    --profile $AWS_PROFILE \
    --region $AWS_REGION)

if [ -z "$INSTANCE_ID" ] || [ "$INSTANCE_ID" = "None" ]; then
    echo "Erro: Instância $NOME não encontrada ou não está rodando"
    exit 1
fi

echo "Instância encontrada: $INSTANCE_ID"
echo "Executando migrate..."

# Executar comando via SSM
COMMAND_ID=$(aws ssm send-command \
    --instance-ids $INSTANCE_ID \
    --document-name "AWS-RunShellScript" \
    --parameters 'commands=["docker compose exec -T server npx sequelize db:migrate"]' \
    --output text \
    --query 'Command.CommandId' \
    --profile $AWS_PROFILE \
    --region $AWS_REGION)

echo "Comando enviado: $COMMAND_ID"
echo "Aguardando execução..."

# Aguardar conclusão
aws ssm wait command-executed \
    --command-id $COMMAND_ID \
    --instance-id $INSTANCE_ID \
    --profile $AWS_PROFILE \
    --region $AWS_REGION

# Buscar resultado
OUTPUT=$(aws ssm get-command-invocation \
    --command-id $COMMAND_ID \
    --instance-id $INSTANCE_ID \
    --query 'StandardOutputContent' \
    --output text \
    --profile $AWS_PROFILE \
    --region $AWS_REGION)

echo ""
echo "Resultado:"
echo "$OUTPUT"
echo ""
echo "✓ Migration executada!"


Para usar:
bash
chmod +x 09-executar-migrate.sh
./09-executar-migrate.sh


