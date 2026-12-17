package netintent.compliance

import rego.v1

# P-01: todo dispositivo debe tener al menos un servidor NTP
deny contains msg if {
	some name, dev in input.devices
	count(dev.ntp_servers) == 0
	msg := sprintf("P-01 %s: sin servidores NTP", [name])
}

# P-02: todo dispositivo debe enviar registros a un servidor syslog
deny contains msg if {
	some name, dev in input.devices
	count(dev.logging_servers) == 0
	msg := sprintf("P-02 %s: sin servidor syslog", [name])
}

# P-03: toda interfaz activa debe tener descripcion
deny contains msg if {
	some name, dev in input.devices
	some ifname, iface in dev.interfaces
	iface.active
	iface.description == ""
	msg := sprintf("P-03 %s/%s: interfaz activa sin descripcion", [name, ifname])
}
