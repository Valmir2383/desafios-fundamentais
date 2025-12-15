NOME=$1
INSTANCE_ID=$(aws ec2 describe-instances  \
                --filters "Name=tag:Name,Values=$NOME" \
                --query 'Reservations[].Instances[].InstanceId[]' \
                --output text --profile valmir --region us-east-1)

#check if my instance_id is empty
if 
    [ -z "$INSTANCE_ID" ]; then
    echo "Instancia com nome '$NOME' não encontrada"
    exit 1
fi
echo "Instancia encontrada": $INSTANCE_ID


STATUS_PORTEIRO=$(aws ec2 describe-instances --instance-ids $INSTANCE_ID --query "Reservations[].Instances[].State.Name" --output text --profile valmir --region us-east-1 --no-cli-pager)
if
    [ "$STATUS_PORTEIRO" == "stopped" ]; then
    echo "Porteiro já está parado Nenhuma ação necessária."
    exit 0

else
    echo "Status atual: $STATUS_PORTEIRO. Enviando comando de Parada. "
    aws ec2 stop-instances --instance-ids $INSTANCE_ID --profile valmir --region us-east-1 --no-cli-pager > /dev/null
    echo "Porteiro já está sendo parado"
fi

    exit 0

