# Chuleta 07. Reutilizar configuración y componentes

## Formas de `include`

| Tipo | Ejemplo | Cuándo se usa |
|---|---|---|
| `local` | `local: ci/base.yml` | Ficheros del mismo repositorio |
| `project` | `project: grupo/ci` + `ref` + `file` | Plantilla en otro proyecto de GitLab |
| `template` | `template: Jobs/SAST.gitlab-ci.yml` | Plantillas oficiales de GitLab |
| `component` | `component: $CI_SERVER_FQDN/grupo/comp/nombre@1.0.0` | Componente de CI/CD versionado |
| `remote` | `remote: https://.../plantilla.yml` | URL pública fija |

## Reutilizar dentro del mismo YAML

| Mecanismo | Qué hace | Cuidado |
|---|---|---|
| Trabajo oculto (`.base`) | No se ejecuta, solo sirve de plantilla | Empieza por punto |
| `extends` | Hereda claves y fusiona mapas | Una lista (`script`, `before_script`) se reemplaza entera |
| `!reference [job, clave]` | Copia una lista o bloque concreto sin pisar el resto | Muy útil para conservar `before_script` |
| `parallel:matrix` | Genera trabajos combinando valores | Evita duplicar bloques casi iguales |
| `spec:inputs` | Parametriza una plantilla o componente | Se interpola con `$[[ inputs.nombre ]]` |

## Errores típicos

| Síntoma | Causa y salida |
|---|---|
| Desaparece el `before_script` base | Redefiniste la lista al usar `extends`. Añade `!reference [.base, before_script]`. |
| Nombre de trabajo repetido al incluir dos veces | La plantilla usa un nombre fijo. Parametrízalo: `"comprobar-$[[ inputs.servicio ]]"`. |
| `cannot be used because it is not in the list of allowed options` | El valor pasado no está en la lista `options` del componente. |
| Cambio inesperado en proyectos consumidores | Apuntaste a `ref: main` o a `@~latest`, que cambian solos. Fija una versión (`1.0.0`). |

## Ejemplo listo para copiar

```yaml
include:
  - local: ci/base.yml
  - local: ci/comprobar.yml
    inputs:
      servicio: api
      modo: estricto

stages: [test]

pruebas-api:
  extends: .base-python
  stage: test
  before_script:
    - !reference [.base-python, before_script]
    - echo "Preparando api"
  script:
    - python -m unittest discover
```
