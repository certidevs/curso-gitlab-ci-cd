# Componentes de CI/CD de Brújula — ejemplo

Componente de demostración para ejecutar un fichero de pruebas Python en un proyecto consumidor.

## Componente `pruebas-python`

Crea un trabajo con un nombre prefijado, instala las dependencias de desarrollo del proyecto consumidor y ejecuta el fichero indicado. `test-file` es obligatorio; `job-prefix`, `stage` y `python-image` tienen valores predeterminados.

Para incorporarlo, usa `include:component` con la referencia `$CI_SERVER_FQDN/brujula/componentes-ejemplo/pruebas-python@1.0.0` y pasa `test-file: tests/test_precios.py`. La etiqueta `1.0.0` es una versión de ejemplo del laboratorio; el proyecto no está publicado en el CI/CD Catalog.
