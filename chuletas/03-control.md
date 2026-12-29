# Chuleta 03. Controlar la ejecución

## Palabras clave y valores por defecto

| Clave | Valor por defecto | Qué controla |
|---|---|---|
| `workflow:rules` | ejecuta en ramas y tags | Decide si se crea el pipeline entero |
| `workflow:auto_cancel:on_new_commit` | `conservative` | Qué cancela un commit nuevo: con `interruptible`, los trabajos que lo permiten; con `none`, nada |
| `rules:if` | siempre verdadero | Evalúa una condición de variables |
| `rules:changes:paths` | ninguno | Comprueba ficheros modificados respecto a `compare_to` |
| `rules:exists` | ninguno | Comprueba si existen ficheros en el repositorio |
| `rules:when` | `on_success` | `always`, `never`, `manual`, `delayed`, `on_failure` |
| `needs` | espera la etapa anterior | Declara dependencias exactas (DAG); `[]` arranca al instante |
| `needs:optional` | `false` | Permite arrancar si el trabajo necesitado no está en el pipeline |
| `trigger:include` | ninguno | Lanza un pipeline hijo en el mismo proyecto |
| `trigger:strategy` | ninguno | Usa `mirror` para reflejar el estado del hijo (no `depend`) |

## Variables de origen del pipeline

| Valor de `CI_PIPELINE_SOURCE` | Cuándo ocurre |
|---|---|
| `push` | Push normal a una rama o etiqueta |
| `merge_request_event` | Pipeline creado para una merge request |
| `schedule` | Ejecución programada en GitLab |
| `web` | Lanzamiento manual desde la interfaz |
| `api` | Lanzamiento por la API REST |
| `parent_pipeline` | Pipeline hijo disparado por un padre |

## Errores típicos

| Síntoma | Causa y salida |
|---|---|
| Dos pipelines por commit en una MR | Falta `workflow:rules` para evitar `push` cuando hay una MR abierta. |
| `rules:changes` siempre se cumple en una rama nueva | No hay commit anterior con el que comparar. Fija `compare_to: refs/heads/main`. |
| Trabajo bloqueado por `needs` | El trabajo necesitado se excluyó por sus `rules`. Usa `optional: true`. |
| El trabajo no aparece nunca | Una regla anterior coincidió con `when: never`. Recuerda que gana la primera coincidencia. |

## Ejemplo listo para copiar

```yaml
workflow:
  auto_cancel:
    on_new_commit: interruptible
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH

stages: [test, build, deploy]

pruebas:
  stage: test
  script: [echo "pruebas"]
  rules:
    - if: $CI_PIPELINE_SOURCE == "merge_request_event"
      changes:
        paths: ["src/**/*"]
        compare_to: refs/heads/main
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH

empaquetar:
  stage: build
  needs: [{job: pruebas, optional: true}]
  script: [echo "empaquetar"]
```
