#!/bin/sh
# Genera las configuraciones y levanta el laboratorio (requiere containerlab y la imagen ceos).
set -e
python scripts/render.py
sudo containerlab deploy -t lab/topology.clab.yml --reconfigure
