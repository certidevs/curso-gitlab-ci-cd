# Chuleta 12. Paquetes, infraestructura, migraciones y runners

## Operaciones frecuentes

| Área | Clave o herramienta | Regla clave |
|---|---|---|
| Paquetes genéricos | `$CI_API_V4_URL/projects/$CI_PROJECT_ID/packages/generic/<nombre>/<ver>/<fichero>` | Publica solo en tags `vX.Y.Z`, nunca sobrescribas una versión |
| Acceso entre proyectos | Lista de acceso de `CI_JOB_TOKEN` | Se configura en el proyecto **dueño** del paquete |
| OpenTofu / Terraform | `tofu plan -detailed-exitcode` | `0` sin cambios, `1` error, `2` deriva detectada |
| Estado de infraestructura | `resource_group` + artefacto `plan.cache` | Rechaza planes obsoletos si cambió el estado |
| Migraciones sin cortes | Expandir, migrar datos, cambiar código, contraer | Nunca borres una columna que usa la versión activa |
| Kubernetes | `kubectl apply` + `kubectl rollout status` | Mantén `maxUnavailable: 0` en el despliegue |
| Parada limpia de runner | `SIGQUIT` | Deja terminar los trabajos en curso. `shutdown_timeout` solo limita la parada forzada (`SIGTERM`) |

## Códigos HTTP y errores típicos

| Síntoma | Causa y salida |
|---|---|
| `400 Bad Request` al publicar en el registro de PyPI | Esa versión ya existe. Crea una etiqueta nueva (`v1.0.1`). |
| Un paquete genérico con dos ficheros iguales | GitLab añade el nuevo a la misma versión. Se desactiva en el grupo, en *Settings > Packages and registries*. |
| `403` / `404` instalando paquete privado | Añade el proyecto consumidor a la lista de acceso `CI_JOB_TOKEN` del proyecto productor. |
| `tofu plan` sale con código `2` | Hay deriva respecto al estado deseado. Revisa el plan antes de aplicar. |
| `kubectl rollout status` falla | El pod nuevo no queda listo; los anteriores siguen sirviendo si `maxUnavailable: 0`. |
| Disco lleno en el host del runner | Programa `docker system prune` con criterio para imágenes antiguas. |

## Ejemplo listo para copiar

```yaml
publicar-paquete:
  stage: publish
  image: alpine:3.23
  before_script:
    - apk add --no-cache --quiet curl
  rules:
    - if: $CI_COMMIT_TAG =~ /^v[0-9]+\.[0-9]+\.[0-9]+$/
  script:
    - VERSION="${CI_COMMIT_TAG#v}"
    - mkdir -p dist
    - tar -czf "dist/paquete-$VERSION.tar.gz" src
    - >
      curl --fail-with-body --silent --show-error
      --header "JOB-TOKEN: $CI_JOB_TOKEN"
      --upload-file "dist/paquete-$VERSION.tar.gz"
      "$CI_API_V4_URL/projects/$CI_PROJECT_ID/packages/generic/paquete/$VERSION/paquete-$VERSION.tar.gz"
```
