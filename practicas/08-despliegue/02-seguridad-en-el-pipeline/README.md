# Práctica 12. Seguridad en el pipeline y scripts estrictos

Este proyecto tiene tres problemas de seguridad:

1. `app.py` guarda una contraseña literal (`DB_PASSWORD`), y el pipeline no pasa reglas de seguridad de `ruff` (`--select S`).
2. `ci/comprobar.sh` no usa `set -eu`, así que puede seguir ejecutándose tras un fallo de una orden.
3. No existe ningún informe `informe-seguridad.json` publicado como artefacto.

## Qué tienes que hacer

1. Modifica `app.py` para leer `DB_PASSWORD` desde `os.environ.get("DB_PASSWORD", "")` en lugar de escribirla en el código.
2. En `ci/comprobar.sh`, añade `set -eu` al principio para detener el script en cuanto falle una orden o falte una variable.
3. En `.gitlab-ci.yml`, ejecuta `ruff check --select S --output-format=json --output-file=informe-seguridad.json app.py` en el trabajo `seguridad` y publica `informe-seguridad.json` como artefacto (`when: always`).

## Cómo comprobarla

```bash
export GITLAB_TOKEN="tu-token-con-alcance-api"
./practicas/comprobar.sh 08-despliegue/02-seguridad-en-el-pipeline
```
