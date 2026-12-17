#!/bin/sh
# Importa la imagen cEOS en Docker y ajusta la etiqueta en lab/topology.clab.yml
# Uso: sh scripts/importar_ceos.sh ~/cEOS64-lab-4.32.0F.tar.xz
set -e
f="$1"
[ -f "$f" ] || { echo "Uso: sh scripts/importar_ceos.sh <archivo cEOS64-lab-X.tar.xz>"; exit 1; }
ver=$(basename "$f" | sed -E 's/^cEOS(64)?-lab-(.*)\.tar(\.xz)?$/\2/')
docker import "$f" "ceos:$ver"
sed -i -E "s#image: ceos:[^ ]+#image: ceos:$ver#" lab/topology.clab.yml
echo "Imagen ceos:$ver importada y topologia actualizada"
