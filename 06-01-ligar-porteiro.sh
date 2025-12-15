#!/bin/bash

NOME=$1

# 1. Busca o ID (Sem filtrar status, pois ela deve estar parada)
INSTANCE_ID=$(aws ec2 describe-instances \
                --filters "Name=tag:Name,Values=$NOME" \
                --query 'Reservations[].Instances[].InstanceId[]' \
                --output text --profile valmir --region us-east-1)

# 2. Verifica se encontrou a instância
if [ -z "$INSTANCE_ID" ]; then
    echo "Instancia com nome '$NOME' não encontrada"
    exit 1
fi
echo "Instancia encontrada": $INSTANCE_ID

# 3. Busca o status atual
STATUS_PORTEIRO=$(aws ec2 describe-instances --instance-ids $INSTANCE_ID --query "Reservations[].Instances[].State.Name" --output text --profile valmir --region us-east-1)

# 4. A Lógica Inversa: Se já estiver rodando, sai. Se não, liga.
if [ "$STATUS_PORTEIRO" != "running" ]; then
    echo "Status atual: $STATUS_PORTEIRO (Desligado). Iniciando a máquina..."
   
    aws ec2 start-instances --instance-ids $INSTANCE_ID --profile valmir --region us-east-1 --no-cli-pager > /dev/null
    
    echo "Comando de LIGAR enviado com sucesso!"
    echo "Aguardando verificações do status (pode levar 1 ou 2 minutos)..."
    
    # Espera a AWS confirmar que ligou
    aws ec2 wait instance-status-ok --instance-ids $INSTANCE_ID --profile valmir --region us-east-1 --no-cli-pager
    
    # Sleep para garantir que o agente SSM subiu
    echo "Máquina OK. Aguardando estabilização do agente SSM (15s)..."
    sleep 15
    
else
    echo "O Porteiro já está ligado: $STATUS_PORTEIRO. Prosseguindo..."

fi

# ---------------------------------------------------------
# 5. Ligando os Containers (Docker) Remotamente
# ---------------------------------------------------------
echo "Verificando/Iniciando containers Docker..."

# Usamos o send-command para "mandar" o servidor rodar o comando lá dentro
aws ssm send-command \
    --instance-ids $INSTANCE_ID \
    --document-name "AWS-RunShellScript" \
    --parameters commands='["docker start database bia"]' \
    --profile valmir --region us-east-1 --no-cli-pager > /dev/null

echo "Comando Docker enviado. Aguardando 5s para aplicação subir..."
sleep 5

# ---------------------------------------------------------
# 6. Conexão SSM (Túnel) - Isso fica por último pois trava o terminal
# ---------------------------------------------------------
echo "---------------------------------------------------"
echo "Abrindo túnel na porta 3002..."
echo "Acesse em: http://localhost:3002"
echo "Use Ctrl+C para encerrar."
echo "---------------------------------------------------"

aws ssm start-session --target $INSTANCE_ID \
                        --document-name AWS-StartPortForwardingSession \
                        --parameters '{"portNumber":["3001"],"localPortNumber":["3002"]}' \
                        --profile valmir --region us-east-1
    
exit 0