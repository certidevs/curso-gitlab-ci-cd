from decimal import Decimal


def precio_final(precio: Decimal, descuento: int) -> Decimal:
    if not 0 <= descuento <= 100:
        raise ValueError("El descuento debe estar entre 0 y 100")
    return (precio * Decimal(100 - descuento) / Decimal(100)).quantize(Decimal("0.01"))
