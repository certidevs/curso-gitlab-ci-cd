# Chuleta 01. Fundamentos de GitLab CI/CD

## Palabras clave básicas

| Clave | Nivel | Valor por defecto | Uso |
|---|---|---|---|
| `stages` | raíz | `[.pre, build, test, deploy, .post]` | Lista ordenada de etapas |
| `default` | raíz | ninguno | Ajustes comunes heredados por los trabajos |
| `stage` | trabajo | `test` | Etapa a la que pertenece el trabajo |
| `image` | trabajo / `default` | la del runner | Imagen Docker donde corre el trabajo |
| `before_script` | trabajo / `default` | vacío | Órdenes previas al `script` |
| `script` | trabajo | obligatorio | Lista de órdenes que definen el trabajo |
| `after_script` | trabajo / `default` | vacío | Órdenes de cierre en un shell aparte |
| `allow_failure` | trabajo | `false` | Deja seguir el pipeline si falla (`true` o `exit_codes`) |
| `artifacts:paths` | trabajo | ninguno | Ficheros que se guardan y pasan a etapas siguientes |

## Variables predefinidas frecuentes

| Variable | Contenido |
|---|---|
| `CI_COMMIT_BRANCH` | Nombre de la rama en pipelines de rama |
| `CI_DEFAULT_BRANCH` | Rama por defecto del proyecto (`main`) |
| `CI_COMMIT_SHORT_SHA` | Ocho primeros caracteres del commit |
| `CI_PIPELINE_ID` | Identificador del pipeline en la instancia |
| `CI_JOB_NAME` | Nombre del trabajo actual |
| `CI_PROJECT_DIR` | Ruta donde el runner clona el repositorio |

## Errores típicos

| Mensaje | Qué significa y cómo se arregla |
|---|---|
| `mapping values are not allowed in this context` | Hay `: ` sin comillas en una línea de `script`. Envuelve el comando en comillas simples. |
| `chosen stage does not exist` | El valor de `stage:` no está en `stages:`. Añádelo o corrige el nombre. |
| `No such file or directory` en otra etapa | Cada trabajo usa un contenedor limpio. Publica el fichero con `artifacts:paths`. |
| `This job is stuck` / *Pending* | Ningún runner coincide con `tags` o no hay runners activos para el proyecto. |

## Ejemplo listo para copiar

```yaml
default:
  image: python:3.14-slim

stages:
  - test
  - build

pruebas:
  stage: test
  script:
    - 'echo "Estado: ejecutando pruebas"'
    - python -m unittest discover

empaquetar:
  stage: build
  script:
    - mkdir -p dist
    - tar -czf dist/app.tar.gz .
  artifacts:
    paths:
      - dist/app.tar.gz
    expire_in: 1 day
```
