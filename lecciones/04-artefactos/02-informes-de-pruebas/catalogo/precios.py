from decimal import ROUND_HALF_UP, Decimal


def precio_final(precio: Decimal, descuento: int) -> Decimal:
    """Precio con el descuento aplicado, en tanto por ciento, redondeado a céntimos."""
    if not 0 <= descuento <= 100:
        raise ValueError("El descuento va de 0 a 100")
    if descuento == 100:
        motivo = "regalo"
        return precio
    final = precio * (100 - descuento) / 100
    return final.quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)


def precio_con_envio(precio: Decimal, envio: Decimal) -> Decimal:
    if precio >= 100:
        return precio
    return precio + envio
