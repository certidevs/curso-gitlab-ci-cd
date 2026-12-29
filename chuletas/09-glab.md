# Chuleta 09. GitLab desde la terminal con `glab`

## Órdenes esenciales

| Área | Orden | Qué hace |
|---|---|---|
| Sesión | `glab auth login --stdin` | Inicia sesión sin dejar el token en el historial |
| Repositorio | `glab repo view` / `-R grupo/proyecto` | Trabaja sobre el repo actual o uno indicado |
| Ramas | `glab repo prune` | Borra las ramas locales cuya merge request ya está fusionada |
| Merge requests | `glab mr create --fill` | Abre una MR con título y cuerpo del commit |
| Revisión | `glab mr checkout 12` | Baja y activa la rama de la MR 12 |
| Fusión | `glab mr merge 12` | Con el pipeline en marcha, activa la fusión automática |
| Pipelines | `glab ci list` / `glab ci view` | Lista o sigue el estado del pipeline |
| Registros | `glab ci trace <job>` | Muestra la salida de un trabajo |
| Relanzar | `glab ci retry <job>` | Reintenta un trabajo fallido |
| Variables | `glab variable set CLAVE` | Crea o actualiza una variable de CI/CD |
| API | `glab api "projects/grupo%2Fproyecto"` | Llama a la API REST con tu sesión |
| Versiones | `glab release create v1.0.0 ...` | Publica una release con ficheros |

## Variables clave para usar `glab` en CI/CD

| Variable | Valor | Función |
|---|---|---|
| `GLAB_ENABLE_CI_AUTOLOGIN` | `"true"` | Usa `CI_JOB_TOKEN` y `CI_SERVER_HOST` automáticamente |
| `GITLAB_TOKEN` | token de proyecto/grupo | Necesario para acciones que `CI_JOB_TOKEN` no cubre (notas en MR) |
| Imagen oficial | `registry.gitlab.com/gitlab-org/cli:v1.140.0` | Versión fija lista para CI |

## Errores típicos

| Síntoma | Causa y salida |
|---|---|
| `404 Project Not Found` con `glab api` en un job | `CI_JOB_TOKEN` no llega a `projects/<id>`. Pide una ruta que sí admite (sus trabajos, releases o paquetes) o usa un `GITLAB_TOKEN`. |
| `401 Unauthorized` dentro de un job | Falta `GLAB_ENABLE_CI_AUTOLOGIN: "true"` o la acción pide un `GITLAB_TOKEN`. |
| `403 Forbidden` al comentar en una MR | `CI_JOB_TOKEN` no puede crear notas de MR; usa un token de acceso con alcance `api`. |
| `glab` apunta a `gitlab.com` en local | Configura `GITLAB_HOST` o inicia sesión con `--hostname`. |

## Ejemplo listo para copiar

```yaml
consultar-trabajos:
  stage: release
  image: registry.gitlab.com/gitlab-org/cli:v1.140.0
  variables:
    GLAB_ENABLE_CI_AUTOLOGIN: "true"
  script:
    - glab api "projects/$CI_PROJECT_ID/pipelines/$CI_PIPELINE_ID/jobs" > trabajos.json
  artifacts:
    paths: [trabajos.json]
```
