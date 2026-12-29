from iva import sumar_iva


def test_iva_general():
    assert sumar_iva(100.0) == 121.0


def test_iva_reducido():
    assert sumar_iva(100.0, 0.10) == 110.0
