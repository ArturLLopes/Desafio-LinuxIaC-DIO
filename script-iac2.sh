#!/bin/bash

# =========================================================
# IaC - Provisionamento de Servidor Web Apache
# Compatível com Ubuntu / Debian
# =========================================================

set -e

LOG_FILE="/var/log/iac-apache.log"
export DEBIAN_FRONTEND=noninteractive

echo "🚀 Iniciando provisionamento do servidor web..." | tee -a "$LOG_FILE"

# Verifica se está rodando como root
if [ "$EUID" -ne 0 ]; then
  echo "❌ Execute este script como root ou usando sudo." | tee -a "$LOG_FILE"
  exit 1
fi

# Atualiza o sistema
echo "🔄 Atualizando pacotes..." | tee -a "$LOG_FILE"
apt update -y && apt upgrade -y

# Instala dependências
echo "📦 Instalando dependências..." | tee -a "$LOG_FILE"
apt install -y unzip wget git apache2

# Habilita e inicia Apache
echo "🚦 Iniciando Apache..." | tee -a "$LOG_FILE"
systemctl enable apache2
systemctl start apache2

# Baixa o site
echo "⬇️ Baixando site do GitHub..." | tee -a "$LOG_FILE"
cd /tmp
rm -rf ArturLLopes.github.io-main main.zip || true
wget -q https://github.com/ArturLLopes/ArturLLopes.github.io/archive/refs/heads/main.zip
unzip -q main.zip

# Copia arquivos para o Apache
echo "📂 Publicando site..." | tee -a "$LOG_FILE"
rm -rf /var/www/html/*
cp -R ArturLLopes.github.io-main/* /var/www/html/

# Ajusta permissões
chown -R www-data:www-data /var/www/html
chmod -R 755 /var/www/html

# Testa configuração
echo "🧪 Testando configuração do Apache..." | tee -a "$LOG_FILE"
apachectl configtest

# Reinicia Apache
systemctl restart apache2

# Limpeza
echo "🧹 Limpando arquivos temporários..." | tee -a "$LOG_FILE"
rm -rf /tmp/ArturLLopes.github.io-main /tmp/main.zip

# Finalização
echo "🎉 Provisionamento concluído com sucesso!" | tee -a "$LOG_FILE"
echo "🌐 Acesse pelo navegador: http://<IP_DO_SERVIDOR>" | tee -a "$LOG_FILE"
