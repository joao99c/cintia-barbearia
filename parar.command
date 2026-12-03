#!/bin/bash
# Pára o protótipo da barbearia (os dados da base de dados ficam guardados).
cd "$(dirname "$0")" || exit 1
bin/controlo parar
echo "App parada."
