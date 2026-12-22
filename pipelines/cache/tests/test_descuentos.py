from decimal import Decimal

from catalogo.descuentos import precio_final


def test_descuento_del_diez_por_ciento():
    assert precio_final(Decimal("10.00"), 10) == Decimal("9.00")


def test_descuento_cero_conserva_el_precio():
    assert precio_final(Decimal("9.90"), 0) == Decimal("9.90")
