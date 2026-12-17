"""Verificación operativa: vecinos OSPF en estado FULL en cada router."""
import os
import sys
from pathlib import Path

import yaml
from netmiko import ConnectHandler

intent = yaml.safe_load(Path("intent/services.yml").read_text())
EXPECTED_NEIGHBORS = 2
errors = 0

for name, dev in intent["devices"].items():
    conn = ConnectHandler(device_type="arista_eos", host=dev["mgmt_ip"],
                          username=os.environ["NET_USER"],
                          password=os.environ["NET_PASS"])
    out = conn.send_command("show ip ospf neighbor")
    conn.disconnect()
    full = sum(1 for line in out.splitlines() if "FULL" in line)
    status = "OK" if full == EXPECTED_NEIGHBORS else "FALLA"
    print(f"{name}: {full} vecinos FULL -> {status}")
    errors += status == "FALLA"

sys.exit(1 if errors else 0)
