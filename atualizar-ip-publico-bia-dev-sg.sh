# Remover IP antigo
aws ec2 revoke-security-group-ingress \
  --group-id sg-0945c260d9df22820 \
  --protocol tcp \
  --port 5432 \
  --cidr 179.105.131.55/32 \
  --region us-east-1 \
  --profile valmir --no-cli-pager > /dev/null

# Adicionar IP novo
aws ec2 authorize-security-group-ingress \
  --group-id sg-0945c260d9df22820 \
  --protocol tcp \
  --port 5432 \
  --cidr 3.234.216.164/32 \
  --region us-east-1 \
  --profile valmir --no-cli-pager > /dev/null
