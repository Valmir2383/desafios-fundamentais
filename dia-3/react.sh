#!/bin/bash
function build() {
  cd bia
  npm install
  echo "Iniciando build"
  cd client && VITE_API_URL=http://44.213.103.237:3001 npm run build
  echo "Build finalizado"

  cd ..
}

