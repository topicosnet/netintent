# netintent — Validación continua de intención y cumplimiento de red

Proyecto final de Tópicos Especiales II (UTP). Todo el proyecto se opera como código y desde la terminal.

## Flujo
1. `intent/services.yml` declara la intención.
2. `scripts/render.py` genera `configs/*.cfg` (Arista EOS) con la plantilla Jinja2. //no se ejecuta(opcional)
3. `lab/topology.clab.yml` (Containerlab) levanta tres routers cEOS y el nodo `srv` (NTP y syslog). // no se ejecuta (opcional)
4. `tests/test_intent.py` valida alcanzabilidad y OSPF con Batfish.
5. `scripts/extract_facts.py` + `policies/*.rego` evalúan las políticas con OPA.
6. `.github/workflows/validate.yml` ejecuta la validación en cada cambio y cada noche.
7. `scripts/post_check.py` y `scripts/drift_check.py` verifican el estado real.

## Requisitos
Ubuntu 22.04/24.04, Docker, Python 3.11, OPA, Containerlab y la imagen cEOS importada
(`docker import cEOS64-lab-<versión>.tar.xz ceos:<versión>`; ajustar la etiqueta en el YAML).

## Uso
```bash
python3.11 -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
docker run -d --name batfish -p 9997:9997 -p 9996:9996 batfish/allinone
sh scripts/lab_up.sh
pytest -v tests/
opa test policies/ -v
python scripts/extract_facts.py
opa eval --fail-defined -f pretty -d policies/ -i facts.json "data.netintent.compliance.deny[_]"
export NET_USER=admin NET_PASS=admin
python scripts/post_check.py && python scripts/drift_check.py
sh scripts/lab_down.sh
```

## Atajos para pruebas y demostraciones
```bash
sh scripts/check_env.sh          # revisa el entorno sin modificar nada
sh scripts/validar.sh            # toda la validación previa, con veredicto APROBADO/RECHAZADO
sh scripts/demo.sh 1             # cambio válido; demo.sh 2..5 = escenarios de falla (restablece solo)
# Deriva sin routers: simular el estado real con archivos
mkdir running && cp configs/*.cfg running/ && printf '\nntp server 1.1.1.1\n' >> running/r2.cfg
RUNNING_DIR=running python scripts/drift_check.py
```

## Escenarios de falla
`sh scripts/escenario.sh N` (N = 2, 3, 4, 5). Restablecer con `git checkout -- intent/services.yml`.
