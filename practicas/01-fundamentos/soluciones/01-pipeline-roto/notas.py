def formatear_nota(titulo: str, importe: float) -> str:
    return f"{titulo.strip().title()}: {importe:.2f} EUR"


def total_notas(importes: list[float]) -> float:
    return round(sum(importes), 2)
