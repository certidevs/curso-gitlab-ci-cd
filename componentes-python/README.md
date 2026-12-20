# Componentes Python de Brújula

El proyecto publica el componente `pruebas`, definido en `templates/pruebas.yml`.
Añade un trabajo que instala las dependencias y ejecuta las pruebas indicadas
por el consumidor.

## Entradas

- `test-path` es obligatorio y señala el fichero de pruebas del consumidor.
- `job-prefix` evita colisiones entre nombres de trabajos; por defecto, `componente-`.
- `stage` selecciona una etapa ya declarada; por defecto, `test`.
- `python-image` selecciona la imagen; por defecto, `python:3.14-slim`.

## Uso

En el `.gitlab-ci.yml` del consumidor, fija `include:component` en
`$CI_SERVER_FQDN/brujula/componentes-python/pruebas@1.0.0` y pasa
`test-path: tests/test_precios.py`.
