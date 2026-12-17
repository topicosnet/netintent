#!/bin/sh
# Uso: sh scripts/demo.sh N    (1 = cambio válido; 2, 3, 4, 5 = escenarios de falla)
# Aplica el cambio, valida y RESTABLECE la intención al terminar.
cp intent/services.yml /tmp/services.yml.orig
trap 'cp /tmp/services.yml.orig intent/services.yml; python scripts/render.py >/dev/null; echo ">> Intención restablecida"' EXIT
case "$1" in
  1) sed -i 's/desc: "Loopback R1"/desc: "Loopback principal R1"/' intent/services.yml ;;
  2|3|4|5) sh scripts/escenario.sh "$1" >/dev/null ;;
  *) echo "Uso: sh scripts/demo.sh N   (1 a 5)"; exit 1 ;;
esac
echo ">> Cambio aplicado a intent/services.yml:"
diff /tmp/services.yml.orig intent/services.yml
sh scripts/validar.sh
