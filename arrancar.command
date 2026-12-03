#!/bin/bash
# Arranca o protótipo da barbearia com Docker (OrbStack), em segundo plano.
# Fechar esta janela não pára a app; para parar: parar.command
cd "$(dirname "$0")" || exit 1
bin/controlo arrancar
echo "Cíntia Silva Barbearia em http://localhost:${APP_PORT:-6001} (a mostrar o registo; Ctrl+C fecha só o registo)"
tail -n 50 -f log/arranque.log
