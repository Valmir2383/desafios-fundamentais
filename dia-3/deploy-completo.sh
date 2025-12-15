#!/bin/bash

# Configurações
PROJECT_DIR="/home/valmir/desafios/fundamentais/dia-3/bia"
AWS_PROFILE="valmir"
AWS_REGION="us-east-1"
ECR_REPO="804826263064.dkr.ecr.us-east-1.amazonaws.com/bia"
S3_BUCKET="desa-fundamentais-bia"
ECS_CLUSTER="cluster-bia"
ECS_SERVICE="service-bia"
API_URL="http://3.91.198.125:8080"

echo "=========================================="
echo "  Deploy BIA - Frontend + Backend"
echo "=========================================="

# Função para build do frontend
build_frontend() {
    echo ""
    echo "[1/5] Building Frontend..."
    cd "$PROJECT_DIR/client"
    
    # Criar .env com URL da API
    echo "VITE_API_URL=$API_URL" > .env
    
    # Build
    npm run build
    
    if [ $? -eq 0 ]; then
        echo "✓ Frontend build concluído"
    else
        echo "✗ Erro no build do frontend"
        exit 1
    fi
}

# Função para upload do frontend para S3
upload_frontend() {
    echo ""
    echo "[2/5] Uploading Frontend to S3..."
    aws s3 sync "$PROJECT_DIR/client/build" "s3://$S3_BUCKET/" \
        --profile "$AWS_PROFILE" \
        --delete
    
    if [ $? -eq 0 ]; then
        echo "✓ Frontend enviado para S3"
    else
        echo "✗ Erro no upload para S3"
        exit 1
    fi
}

# Função para build da imagem Docker
build_docker() {
    echo ""
    echo "[3/5] Building Docker Image..."
    cd "$PROJECT_DIR"
    docker build -t bia-app .
    
    if [ $? -eq 0 ]; then
        echo "✓ Imagem Docker criada"
    else
        echo "✗ Erro no build da imagem"
        exit 1
    fi
}

# Função para push da imagem para ECR
push_ecr() {
    echo ""
    echo "[4/5] Pushing to ECR..."
    
    # Login no ECR
    aws ecr get-login-password --region "$AWS_REGION" --profile "$AWS_PROFILE" | \
        docker login --username AWS --password-stdin "$ECR_REPO"
    
    # Tag e push
    docker tag bia-app:latest "$ECR_REPO:latest"
    docker push "$ECR_REPO:latest"
    
    if [ $? -eq 0 ]; then
        echo "✓ Imagem enviada para ECR"
    else
        echo "✗ Erro no push para ECR"
        exit 1
    fi
}

# Função para atualizar service ECS
update_ecs() {
    echo ""
    echo "[5/5] Updating ECS Service..."
    aws ecs update-service \
        --cluster "$ECS_CLUSTER" \
        --service "$ECS_SERVICE" \
        --force-new-deployment \
        --profile "$AWS_PROFILE" \
        --region "$AWS_REGION" \
        --no-cli-pager
    
    if [ $? -eq 0 ]; then
        echo "✓ Service ECS atualizado"
    else
        echo "✗ Erro ao atualizar ECS"
        exit 1
    fi
}

# Executar deploy
echo ""
echo "Iniciando deploy completo..."
echo ""

build_frontend
upload_frontend
build_docker
push_ecr
update_ecs

echo ""
echo "=========================================="
echo "  ✓ Deploy Finalizado com Sucesso!"
echo "=========================================="
echo ""
echo "URLs:"
echo "  Frontend: http://$S3_BUCKET.s3-website-$AWS_REGION.amazonaws.com"
echo "  API: $API_URL/api/versao"
echo ""
