#!/bin/bash
echo "Olá Rumo ao Proximo nível"

# --- Variáveis de Estilo ---
VERMELHO='\033[0;31m'
VERDE='\033[0;32m'
AZUL='\033[0;34m'
ROXO='\033[0;35m'
NORMAL='\033[0m'
SEPARADOR="==================================================="

# --- Mensagem de Boas-Vindas ---
echo -e "${VERDE}${SEPARADOR}${NORMAL}"
echo -e "${VERDE}         BEM-VINDO(A), ${USER} ! ${NORMAL}"
echo -e "${VERDE}${SEPARADOR}${NORMAL}"
echo ""

# --- Informações Essenciais ---
echo -e "${AZUL}📅 Data e Hora Atual:${NORMAL} $(date +"%Y-%m-%d %H:%M:%S")"
echo -e "${AZUL}💻 Nome do Host (Máquina):${NORMAL} ${HOSTNAME}"
echo -e "${AZUL}📁 Diretório Atual (PWD):${NORMAL} ${PWD}"
echo -e "${AZUL}🌍 Endereço IP Externo:${NORMAL} (Buscando...)"

# Tenta buscar o IP público usando um serviço externo
PUBLIC_IP=$(curl -s ifconfig.me)
if [ -n "$PUBLIC_IP" ]; then
    echo -e "${VERMELHO}🌐 IP Público (Internet):${NORMAL} $PUBLIC_IP"
else
    echo -e "${VERMELHO}🌐 IP Público (Internet):${NORMAL} Não foi possível obter (verifique a conexão)."
fi

# --- Informações do Sistema Operacional ---
echo ""
echo -e "${ROXO}--- Informações do Sistema ---${NORMAL}"
echo -e "${AZUL}Sistema Operacional:${NORMAL} $(cat /etc/os-release | grep PRETTY_NAME | cut -d '=' -f 2 | tr -d '"')"
echo -e "${AZUL}Kernel:${NORMAL} $(uname -r)"

echo -e "${VERDE}${SEPARADOR}${NORMAL}"
echo ""