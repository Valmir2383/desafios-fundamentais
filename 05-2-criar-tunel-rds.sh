NOME=$1
NOME_rds=$2
INSTANCE_ID=$(aws ec2 describe-instances  \
                --filters "Name=tag:Name,Values=$NOME" \
                --query 'Reservations[].Instances[?State.Name == `running`].InstanceId[]' \
                --output text --profile valmir --region us-east-1)

#check if my instance_id is empty
if [ -z "$INSTANCE_ID" ]; then
    echo "Instance not found"
    exit 1
fi
echo $INSTANCE_ID

DNS_PRIVADO_DO_RDS=$(aws rds describe-db-instances \
                        --db-instance-identifier $NOME_rds \
                        --query 'DBInstances[0].Endpoint.Address' \
                        --output text --profile valmir --region us-east-1)


if [ -z "$DNS_PRIVADO_DO_RDS" ]; then
    echo "RDS instance not found"
    exit 1
fi
echo "$DNS PRIVADO DO RDS:$DNS_PRIVADO_DO_RDS"

#create the port forwarding tunnel
aws ssm start-session --target $INSTANCE_ID \
                        --document-name AWS-StartPortForwardingSessionToRemoteHost \
                        --parameters '{"host":["'$DNS_PRIVADO_DO_RDS'"],"portNumber":["5432"],"localPortNumber":["5434"]}' \
                        --profile valmir --region us-east-1