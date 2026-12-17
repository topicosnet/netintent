"""Extrae hechos de la red desde Batfish y los guarda en facts.json para OPA."""
import json
from pybatfish.client.session import Session

bf = Session(host="localhost")
bf.set_network("netintent")
bf.init_snapshot("snapshot", name="candidate", overwrite=True)

facts = {"devices": {}}

props = bf.q.nodeProperties().answer().frame()
for _, r in props.iterrows():
    facts["devices"][r["Node"]] = {
        "ntp_servers": list(r["NTP_Servers"]),
        "logging_servers": list(r["Logging_Servers"]),
        "interfaces": {},
    }

ifs = bf.q.interfaceProperties().answer().frame()
for _, r in ifs.iterrows():
    host, name = r["Interface"].hostname, r["Interface"].interface
    facts["devices"][host]["interfaces"][name] = {
        "active": bool(r["Active"]),
        "description": r["Description"] or "",
    }

with open("facts.json", "w") as f:
    json.dump(facts, f, indent=2)
print("facts.json generado")
