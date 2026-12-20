import json
from dataclasses import dataclass
from decimal import Decimal
from pathlib import Path

from catalogo.precios import precio_final

FICHERO = Path(__file__).with_name("productos.json")


@dataclass(frozen=True)
class Producto:
    referencia: str
    nombre: str
    precio: Decimal
    descuento: int

    @property
    def final(self) -> Decimal:
        return precio_final(self.precio, self.descuento)


def cargar(fichero: Path = FICHERO) -> list[Producto]:
    datos = json.loads(fichero.read_text(encoding="utf-8"))
    return [Producto(d["referencia"], d["nombre"], Decimal(d["precio"]), d["descuento"]) for d in datos]
