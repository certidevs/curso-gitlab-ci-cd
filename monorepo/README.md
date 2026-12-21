# Monorepo de Brújula

Un solo repositorio con dos aplicaciones independientes:

- `web/`: la portada de la tienda.
- `api/`: el cálculo de precios.

Cada carpeta tiene su código, sus pruebas en `tests/`, sus dependencias en `requirements-dev.txt` y su `pyproject.toml`. Se prueban desde su propia carpeta:

```bash
cd api
pip install -r requirements-dev.txt
python -m pytest
```
