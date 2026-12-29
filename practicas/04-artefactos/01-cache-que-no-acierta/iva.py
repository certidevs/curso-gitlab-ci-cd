def sumar_iva(base: float, tipo: float = 0.21) -> float:
    return round(base * (1 + tipo), 2)
