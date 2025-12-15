#!/bin/bash
AMBIENTE=$1

echo "Vou iniciar deploy no ambiente:"$AMBIENTE

# check if my var AMBIENTE is equal to hom ou prd
if [ "$AMBIENTE" != "hom" ] && [ "$AMBIENTE" != "prd" ]; then
    echo "Ambiente não reconhecido"
    exit 1
fi

# Verificar se os arquivos existem
if [ ! -f "react.sh" ]; then
    echo "Erro: react.sh não encontrado"
    exit 1
fi

if [ ! -f "s3.sh" ]; then
    echo "Erro: s3.sh não encontrado"
    exit 1
fi

. react.sh
. s3.sh
  
echo "Fazendo Deploy..."

build
envio_s3 

echo "Deploy Finalizado"
