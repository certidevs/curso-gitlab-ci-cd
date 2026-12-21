def titular(nombre: str, descuento: int) -> str:
    """Titular de una oferta de la portada."""
    if descuento == 0:
        return nombre
    return f"{nombre} con un {descuento} % de descuento"
