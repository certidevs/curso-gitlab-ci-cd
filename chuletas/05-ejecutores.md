# Chuleta 05. Ejecutores y runners

## Tipos de runner y ejecutor

| Concepto | Opciones | Nota |
|---|---|---|
| Ámbito del runner | Instancia, grupo, proyecto | Define qué proyectos pueden usarlo |
| Ejecutor | `docker`, `shell`, `kubernetes`, `docker-autoscaler` | Define cómo corre el trabajo |
| Token de autenticación | Prefijo `glrt-` | Se crea en la interfaz o por API antes de registrar |
| Concurrencia global | `concurrent` en `config.toml` | Máximo de trabajos a la vez en el proceso |
| Límite por runner | `limit` dentro de `[[runners]]` | Tope para ese bloque concreto |

## Palabras clave de control en `.gitlab-ci.yml`

| Clave | Valor por defecto | Uso |
|---|---|---|
| `tags` | sin etiquetas | Exige que el runner tenga todas las etiquetas |
| `timeout` | el del proyecto (1 h) | Corta un trabajo colgado (p. ej. `10 minutes`) |
| `retry:max` | `0` | Número de reintentos (0, 1 o 2) |
| `retry:when` | `always` | Filtra motivos (`runner_system_failure`, `stuck_or_timeout_failure`) |
| `interruptible` | `false` | Permite cancelar el trabajo si entra un commit nuevo |
| `image:pull_policy` | la del runner | Controla `if-not-present` o `always` si el runner lo permite |

## Órdenes útiles de `gitlab-runner`

| Orden | Qué hace |
|---|---|
| `gitlab-runner verify` | Comprueba que el runner se comunica con GitLab |
| `gitlab-runner list` | Lista los runners configurados en `config.toml` |
| `gitlab-runner register --non-interactive ...` | Registra un runner con su token `glrt-` |
| `gitlab-runner status` | Muestra si el servicio está activo |

## Errores típicos

| Síntoma | Causa y salida |
|---|---|
| Trabajo en *Pending* indefinido | Ningún runner tiene las `tags` pedidas o `run_untagged=false`. |
| `failed to pull image` | Nombre o etiqueta errónea, o falta login al registro privado. |
| Trabajos `shell` que se pisan | Comparten host y ficheros; usa ejecutor `docker` para aislar cada trabajo. |
| Runner lento con mucho uso | Revisa `concurrent`, `limit` y la política de caché de imágenes. |

## Ejemplo listo para copiar

```yaml
comprobar:
  image: alpine:3.23
  timeout: 5 minutes
  interruptible: true
  retry:
    max: 1
    when:
      - runner_system_failure
      - stuck_or_timeout_failure
  script:
    - uname -a
```
