# Chuleta 08. Entornos, despliegue y seguridad

## Palabras clave de despliegue

| Clave | Valor por defecto | Para qué sirve |
|---|---|---|
| `environment:name` | ninguno | Registra el despliegue bajo un nombre (`pruebas`, `produccion`) |
| `environment:url` | ninguno | Enlace directo al entorno en la interfaz |
| `environment:action` | `start` | `prepare`, `verify`, `stop` o `access` |
| `environment:auto_stop_in` | nunca | Detiene entornos de revisión tras un tiempo |
| `resource_group` | ninguno | Impide dos despliegues a la vez sobre el mismo entorno |
| `when: manual` | automático | Exige pulsación humana antes de ejecutar |
| `allow_failure` | con `when: manual`, `false` dentro de `rules` y `true` fuera | Con `false`, un manual pendiente bloquea las etapas posteriores |
| `manual_confirmation` | ninguno | Pide confirmar en un cuadro antes de lanzar |

## Notas sobre planes de pago

En plan Free no hay entornos protegidos, aprobaciones de despliegue múltiples, análisis de dependencias ni panel de vulnerabilidades. Sí tienes `environment`, `resource_group`, `when: manual`, `manual_confirmation`, `Jobs/SAST.gitlab-ci.yml`, `Jobs/Secret-Detection.gitlab-ci.yml` y artefactos JSON.

## Higiene de seguridad en scripts

| Regla | Ejemplo |
|---|---|
| Abortar al primer error | `set -eu` en `sh` (`set -euo pipefail` en `bash`) |
| Fallar en errores HTTP | `curl --fail-with-body --silent --show-error` |
| SSH con huellas conocidas | `-o UserKnownHostsFile="$HUELLAS_SERVIDORES"` |
| Imagen fija | `python:3.14-slim`, nunca `latest` |
| Cancelar si entra otro commit | `interruptible: true` |

## Errores típicos

| Síntoma | Causa y salida |
|---|---|
| Producción se despliega desde una rama | Falta `rules: - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH`. |
| Dos despliegues simultáneos se pisan | Falta `resource_group: produccion`. |
| `curl` devuelve 500 y el trabajo sale verde | Falta `--fail` o `--fail-with-body`. |
| Credencial en el código detectada por escaneo | Muévela a una variable CI/CD o lee `os.environ`. |

## Ejemplo listo para copiar

```yaml
desplegar-produccion:
  stage: deploy
  image: alpine:3.23
  environment:
    name: produccion
    url: http://localhost:8082
  resource_group: produccion
  needs: [desplegar-pruebas]
  manual_confirmation: "Vas a desplegar en producción. ¿Continúas?"
  rules:
    - if: $CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH
      when: manual
      allow_failure: false
  script:
    - sh ci/desplegar.sh
```
