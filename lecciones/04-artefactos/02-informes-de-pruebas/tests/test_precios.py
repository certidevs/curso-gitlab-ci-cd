from decimal import Decimal

import pytest

from catalogo.precios import precio_final


def test_sin_descuento():
    assert precio_final(Decimal("89.00"), 0) == Decimal("89.00")


def test_redondea_a_centimos():
    assert precio_final(Decimal("149.90"), 10) == Decimal("134.91")


def test_descuento_fuera_de_rango():
    with pytest.raises(ValueError):
        precio_final(Decimal("10.00"), 120)


def test_descuento_total_deja_el_precio_a_cero():
    assert precio_final(Decimal("149.90"), 100) == Decimal("0.00")
