#!/bin/sh
# Corrige el error de Batfish "Unexpected packaging of snapshot".
# Batfish exige: <carpeta>/configs/<archivos .cfg>. Este script hace que render.py
# genere tambien snapshot/configs/ y que las pruebas lean "snapshot".
# Uso (dentro de ~/netintent):  sh scripts/arreglar_snapshot.sh
set -e
[ -f intent/services.yml ] || { echo "ERROR: ejecute dentro de ~/netintent"; exit 1; }

if ! grep -q "snapshot/configs" scripts/render.py; then
cat >> scripts/render.py <<'PYEOF'

# Batfish exige el formato snapshot/configs/<archivos>
import shutil
_snap = Path("snapshot/configs")
shutil.rmtree("snapshot", ignore_errors=True)
_snap.mkdir(parents=True)
for _f in sorted(Path("configs").glob("*.cfg")):
    shutil.copy(_f, _snap / _f.name)
print("Snapshot de Batfish listo en snapshot/configs")
PYEOF
fi


grep -rl --include=*.py 'init_snapshot("configs"' tests scripts 2>/dev/null | xargs -r sed -i 's/init_snapshot("configs"/init_snapshot("snapshot"/'
grep -rl --include=*.py "init_snapshot('configs'" tests scripts 2>/dev/null | xargs -r sed -i "s/init_snapshot('configs'/init_snapshot('snapshot'/"

python scripts/render.py
echo "--- comprobacion ---"
ls snapshot/configs
grep -rn --include=*.py "init_snapshot" tests scripts
