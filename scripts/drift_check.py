"""Detección de deriva: compara la configuración en ejecución con la esperada.

Si se define RUNNING_DIR, lee los archivos <dir>/<router>.cfg en lugar de conectarse por SSH."""
import os
import sys
from pathlib import Path

import yaml

intent = yaml.safe_load(Path("intent/services.yml").read_text())
PREFIJOS = ("ntp", "logging", "router-id", "network", "description",
            "ip address", "ip routing", "no switchport", "shutdown",
            "ip route")


def normalizar(texto):
    """Líneas sin sangría, sin vacías ni comentarios, limitadas a las relevantes."""
    lineas = [l.strip() for l in texto.splitlines()]
    return {l for l in lineas if l and not l.startswith("!") and l.startswith(PREFIJOS)}


drift = 0
for name, dev in intent["devices"].items():
    if os.environ.get("RUNNING_DIR"):      # modo sin routers: archivos que simulan el estado real
        real = normalizar(Path(os.environ["RUNNING_DIR"], f"{name}.cfg").read_text())
    else:
        from netmiko import ConnectHandler
        conn = ConnectHandler(device_type="arista_eos", host=dev["mgmt_ip"],
                              username=os.environ["NET_USER"],
                              password=os.environ["NET_PASS"])
        real = normalizar(conn.send_command("show running-config"))
        conn.disconnect()
    esperado = normalizar(Path(f"configs/{name}.cfg").read_text())
    extra, faltan = sorted(real - esperado), sorted(esperado - real)
    if extra or faltan:
        drift += 1
        print(f"DERIVA en {name}:")
        for l in extra:
            print("  +", l)
        for l in faltan:
            print("  -", l)
    else:
        print(f"{name}: sin deriva")

sys.exit(1 if drift else 0)
