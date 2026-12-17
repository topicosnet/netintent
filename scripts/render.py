"""Genera las configuraciones (Arista EOS) a partir de la intención (YAML)."""
import ipaddress
from pathlib import Path

import yaml
from jinja2 import Environment, FileSystemLoader

intent = yaml.safe_load(Path("intent/services.yml").read_text())
env = Environment(loader=FileSystemLoader("templates"),
                  trim_blocks=True, lstrip_blocks=True)
tpl = env.get_template("device.cfg.j2")

Path("configs").mkdir(exist_ok=True)
for name, dev in intent["devices"].items():
    # El área OSPF se escribe en notación de punto (0 -> 0.0.0.0)
    dev["ospf"]["area_id"] = str(ipaddress.IPv4Address(dev["ospf"]["area"]))
    for i in dev["interfaces"]:
        i["network"] = str(ipaddress.ip_interface(i["ip"]).network)
    Path(f"configs/{name}.cfg").write_text(tpl.render(name=name, dev=dev))
    print(f"Generado configs/{name}.cfg")

# Batfish exige el formato snapshot/configs/<archivos>
import shutil
_snap = Path("snapshot/configs")
shutil.rmtree("snapshot", ignore_errors=True)
_snap.mkdir(parents=True)
for _f in sorted(Path("configs").glob("*.cfg")):
    shutil.copy(_f, _snap / _f.name)
print("Snapshot de Batfish listo en snapshot/configs")
