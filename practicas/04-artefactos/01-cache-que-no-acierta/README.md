# Práctica 05. Caché que nunca acierta e informe perdido

Este proyecto Python vuelve a descargar `pytest` en cada ejecución porque la caché apunta a `/root/.cache/pip` (fuera del directorio del proyecto) y usa una clave fija `cache-global`. Además, no publica el informe JUnit de `pytest` para que GitLab muestre el número de pruebas.

## Qué tienes que hacer

Arregla `.gitlab-ci.yml` para que:

1. Defina `PIP_CACHE_DIR: "$CI_PROJECT_DIR/.cache/pip"`.
2. La caché de `pruebas` use `key: files: [requirements-dev.txt]` y `paths: [.cache/pip]`.
3. `pruebas` genere `informe.xml` con `--junitxml=informe.xml` y lo publique con `artifacts: reports: junit: informe.xml` (con `when: always`).

## Cómo comprobarla

```bash
export GITLAB_TOKEN="tu-token-con-alcance-api"
./practicas/comprobar.sh 04-artefactos/01-cache-que-no-acierta
```
