package netintent.compliance_test

import data.netintent.compliance
import rego.v1

conforme := {"ntp_servers": ["10.0.0.1"], "logging_servers": ["10.0.0.1"], "interfaces": {}}

test_dispositivo_conforme if {
	r := compliance.deny with input as {"devices": {"r1": conforme}}
	count(r) == 0
}

test_deny_sin_ntp if {
	dev := object.union(conforme, {"ntp_servers": []})
	r := compliance.deny with input as {"devices": {"r1": dev}}
	count(r) == 1
}

test_deny_sin_syslog if {
	dev := object.union(conforme, {"logging_servers": []})
	r := compliance.deny with input as {"devices": {"r1": dev}}
	count(r) == 1
}

test_deny_interfaz_sin_descripcion if {
	dev := object.union(conforme, {"interfaces": {"Ethernet1": {"active": true, "description": ""}}})
	r := compliance.deny with input as {"devices": {"r1": dev}}
	count(r) == 1
}

test_interfaz_inactiva_sin_descripcion_permitida if {
	dev := object.union(conforme, {"interfaces": {"Ethernet9": {"active": false, "description": ""}}})
	r := compliance.deny with input as {"devices": {"r1": dev}}
	count(r) == 0
}
