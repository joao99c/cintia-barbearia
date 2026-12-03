#!/bin/bash
# Instala (ou reinstala) o agente que executa os pedidos de bin/controlo.
# Basta correr uma vez. Para remover: desinstalar-controlo.command
cd "$(dirname "$0")" || exit 1
PROJETO=$(pwd)
ROTULO=win.joao99c.cintia-controlo
PLIST="$HOME/Library/LaunchAgents/$ROTULO.plist"

mkdir -p "$HOME/Library/LaunchAgents" tmp/controlo log
chmod +x bin/controlo

cat > "$PLIST" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>$ROTULO</string>
  <key>ProgramArguments</key>
  <array>
    <string>$PROJETO/bin/controlo</string>
    <string>processar</string>
  </array>
  <key>QueueDirectories</key>
  <array><string>$PROJETO/tmp/controlo</string></array>
  <key>WorkingDirectory</key><string>$PROJETO</string>
  <!-- o seguidor dos registos (docker compose logs -f) continua depois do pedido -->
  <key>AbandonProcessGroup</key><true/>
  <key>StandardOutPath</key><string>$PROJETO/log/controlo.log</string>
  <key>StandardErrorPath</key><string>$PROJETO/log/controlo.log</string>
</dict>
</plist>
PLIST

launchctl bootout "gui/$(id -u)/$ROTULO" 2> /dev/null
launchctl bootstrap "gui/$(id -u)" "$PLIST" && echo "Controlo instalado ✔" || { echo "Falhou a instalação"; exit 1; }

# A app passa a correr em segundo plano: pára a sessão antiga e arranca de novo.
echo "A reiniciar a app em segundo plano…"
bin/controlo parar
bin/controlo arrancar
echo
echo "Pronto. A app corre em segundo plano em http://localhost:${APP_PORT:-6001}"
echo "Pode fechar esta janela (e a do arrancar.command, se estiver aberta)."
