#!/bin/sh
# Revisa el entorno SIN modificar nada: recursos, herramientas y conflicto de red.
echo "Usuario: $(whoami)   Arquitectura: $(uname -m)"
if sudo -n true 2>/dev/null; then echo "sudo: disponible sin clave"; else echo "sudo: requiere clave o no disponible"; fi
echo "CPU: $(nproc)   RAM libre: $(free -m | awk '/Mem:/{print $7}') MB   Disco libre en /: $(df -h / | awk 'NR==2{print $4}')"
echo "Python: $(python3 --version 2>&1)"
for c in git docker opa containerlab; do
  if command -v $c >/dev/null 2>&1; then echo "$c: instalado"; else echo "$c: FALTA"; fi
done
if ip -br a 2>/dev/null | grep -q "192\.168\.100\."; then
  echo "AVISO: la red 192.168.100.0/24 ya está en uso; cambie el rango (ver guía)"
else
  echo "Rango 192.168.100.0/24: libre"
fi
if curl -sI https://pypi.org >/dev/null 2>&1; then echo "Internet: OK"; else echo "Internet: SIN ACCESO"; fi
