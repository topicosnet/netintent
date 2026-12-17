#!/bin/sh
# Ejecuta TODA la validación previa y muestra un veredicto claro.
inicio=$(date +%s)
fallo=0
python scripts/render.py >/dev/null || { echo "RESULTADO: RECHAZADO (error al generar configuraciones)"; exit 1; }
echo "== 1/3 Pruebas de intención (Batfish + pytest)"
pytest -q tests/ || fallo=1
echo "== 2/3 Pruebas unitarias de las políticas (OPA)"
opa test policies/ || fallo=1
echo "== 3/3 Políticas de cumplimiento (OPA)"
python scripts/extract_facts.py >/dev/null || fallo=1
opa eval --fail-defined -f pretty -d policies/ -i facts.json "data.netintent.compliance.deny[_]" || fallo=1
fin=$(date +%s)
echo "-----------------------------------------"
if [ $fallo -eq 0 ]; then echo "RESULTADO: APROBADO  ($((fin-inicio)) s)"; else echo "RESULTADO: RECHAZADO  ($((fin-inicio)) s)"; fi
exit $fallo
