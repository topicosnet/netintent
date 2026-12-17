#!/bin/sh
# Aplica un escenario de falla sobre la intención. Uso: scripts/escenario.sh N
set -e
case "$1" in
  2) sed -i '/^  r2:/,/^  r3:/ s/ntp_servers: \[192.168.100.200\]/ntp_servers: []/' intent/services.yml ;;
  3) sed -i 's/desc: "Enlace a R2"/desc: ""/' intent/services.yml ;;
  4) sed -i '/^  r3:/,$ s/ospf: {process: 1, area: 0}/ospf: {process: 1, area: 1}/' intent/services.yml ;;
  5) sed -i '/Loopback R2/ s/ospf: true/ospf: false/' intent/services.yml ;;
  *) echo "Escenarios disponibles: 2, 3, 4, 5"; exit 1 ;;
esac
python scripts/render.py
