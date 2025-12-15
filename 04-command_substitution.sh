NOME=$1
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