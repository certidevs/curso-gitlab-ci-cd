from portada import titular


def test_sin_descuento_solo_el_nombre():
    assert titular("Mochila Ordesa 30 L", 0) == "Mochila Ordesa 30 L"


def test_con_descuento_lo_anuncia():
    assert titular("Botas Aneto", 10) == "Botas Aneto con un 10 % de descuento"
