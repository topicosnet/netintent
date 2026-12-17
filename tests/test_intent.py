"""Pruebas de intención con Batfish: alcanzabilidad, OSPF y consistencia."""
import pytest
import yaml
from pathlib import Path
from pybatfish.client.session import Session
from pybatfish.datamodel.flow import HeaderConstraints

INTENT = yaml.safe_load(Path("intent/services.yml").read_text())


@pytest.fixture(scope="module")
def bf():
    s = Session(host="localhost")
    s.set_network("netintent")
    s.init_snapshot("snapshot", name="candidate", overwrite=True)
    return s


def test_sin_referencias_indefinidas(bf):
    assert bf.q.undefinedReferences().answer().frame().empty


def test_sin_problemas_de_inicializacion(bf):
    assert bf.q.initIssues().answer().frame().empty


def test_sesiones_ospf_compatibles(bf):
    df = bf.q.ospfSessionCompatibility().answer().frame()
    assert not df.empty
    assert (df["Session_Status"] == "ESTABLISHED").all()


@pytest.mark.parametrize("svc", INTENT["services"], ids=lambda s: s["name"])
def test_servicio_alcanzable(bf, svc):
    res = bf.q.traceroute(
        startLocation=svc["src"],
        headers=HeaderConstraints(dstIps=svc["dst_ip"]),
    ).answer().frame()
    assert not res.empty
    for traces in res["Traces"]:
        assert all(t.disposition == "ACCEPTED" for t in traces)
