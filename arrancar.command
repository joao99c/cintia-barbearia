#!/bin/zsh -l
# Arranca o protótipo da barbearia com Docker (OrbStack).
cd "$(dirname "$0")"
echo "A arrancar Cíntia Silva Barbearia… (Ctrl+C para parar)"
docker compose up --build 2>&1 | tee log/arranque.log
