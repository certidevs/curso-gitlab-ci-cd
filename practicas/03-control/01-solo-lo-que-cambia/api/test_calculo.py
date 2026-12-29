from calculo import aplicar_descuento


def test_descuento():
    assert aplicar_descuento(100.0, 15.0) == 85.0
