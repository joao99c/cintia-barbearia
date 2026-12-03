#!/bin/bash
# Remove o agente do controlo à distância (a app não é parada).
ROTULO=win.joao99c.cintia-controlo
launchctl bootout "gui/$(id -u)/$ROTULO" 2> /dev/null
rm -f "$HOME/Library/LaunchAgents/$ROTULO.plist"
echo "Controlo removido."
