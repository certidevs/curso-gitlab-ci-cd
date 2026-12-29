# Chuleta 04. Artefactos, caché, servicios e imágenes

## Artefactos frente a caché

| Aspecto | `artifacts` | `cache` |
|---|---|---|
| Para qué sirve | Pasar resultados entre trabajos o descargarlos | Acelerar reinstalaciones de dependencias |
| Garantía | Siempre se guarda si existe | Mejor esfuerzo, puede no estar |
| Caducidad | `expire_in` (30 días si no se indica y la instancia no lo cambia) | Se reemplaza por clave |
| Política | Descarga por defecto en etapas siguientes | `pull-push` por defecto (`pull` o `push`) |
| Ruta permitida | Dentro de `$CI_PROJECT_DIR` | Dentro de `$CI_PROJECT_DIR` |

## Claves principales

| Clave | Valor por defecto | Uso |
|---|---|---|
| `artifacts:when` | `on_success` | `always` o `on_failure` para guardar informes al fallar |
| `artifacts:reports:junit` | ninguno | Muestra pruebas en la MR y en la pestaña *Tests* |
| `artifacts:reports:coverage_report` | ninguno | Marca líneas cubiertas en el diff de la MR (`cobertura`) |
| `coverage` | ninguno | Regex para extraer el porcentaje en el trabajo |
| `cache:key:files` | ninguno | Calcula la clave a partir de ficheros lock |
| `cache:fallback_keys` | ninguno | Claves de respaldo si no hay acierto exacto |
| `dependencies` | todos los previos | Limita qué artefactos descarga el trabajo (`[]` ninguno) |
| `services:alias` | nombre de imagen | Nombre DNS con el que el trabajo alcanza el servicio |

## Errores típicos

| Síntoma | Causa y salida |
|---|---|
| `No files to upload` en caché | La ruta está fuera de `$CI_PROJECT_DIR` (como `/root/.cache`). Usa `PIP_CACHE_DIR` o `npm_config_cache`. |
| `Connection refused` a PostgreSQL | El servicio no responde en `localhost`. Usa el `alias` (por ejemplo `bd`). |
| Pestaña *Tests* vacía | El XML JUnit no está en `artifacts:reports:junit` o falta `when: always`. |
| `docker login` falla o expone clave | Pasa la contraseña con `--password-stdin`, nunca con `-p`. |

## Ejemplo listo para copiar

```yaml
variables:
  PIP_CACHE_DIR: "$CI_PROJECT_DIR/.cache/pip"

pruebas:
  image: python:3.14-slim
  services:
    - name: postgres:18-alpine
      alias: bd
  cache:
    key:
      files: [requirements-dev.txt]
    paths: [.cache/pip]
  script:
    - pip install -r requirements-dev.txt
    - python -m pytest --junitxml=informe.xml
  artifacts:
    when: always
    reports:
      junit: informe.xml
```
