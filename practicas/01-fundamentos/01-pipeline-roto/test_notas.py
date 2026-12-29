from notas import formatear_nota, total_notas


def test_formatear_nota():
    assert formatear_nota("  envio mochila ", 12.5) == "Envio Mochila: 12.50 EUR"


def test_total_notas():
    assert total_notas([10.0, 2.35, 0.15]) == 12.5
