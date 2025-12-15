#!/bin/bash
function envio_s3() {
  echo "Fazendo Envio para o S3..."
  echo "Iniciando envio ..."
  
  aws s3 sync ./client/build/ s3://desa-fundamentais-bia --profile valmir
  
  echo "Envio Finalizado"
}