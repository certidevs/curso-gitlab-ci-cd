def aplicar_descuento(precio: float, porcentaje: float) -> float:
    return round(precio * (1 - porcentaje / 100), 2)
