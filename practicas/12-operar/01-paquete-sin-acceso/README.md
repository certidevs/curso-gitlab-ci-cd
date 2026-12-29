# Práctica 16. Publicar un paquete solo en etiquetas `v*`

El proyecto `utilidades` publica un paquete genérico en GitLab en cada push a `main` y siempre con la versión fija `1.0.0`, en lugar de publicar únicamente cuando se crea una etiqueta `vX.Y.Z` y usar esa versión sin el prefijo `v`. Además, `curl` no usa `--fail-with-body`, así que ocultaría un error HTTP del registro.

## Qué tienes que hacer

Arregla `.gitlab-ci.yml` para que:

1. `publicar-paquete` solo se ejecute cuando `$CI_COMMIT_TAG =~ /^v[0-9]+\.[0-9]+\.[0-9]+$/` (nunca en `main`).
2. Calcule `VERSION="${CI_COMMIT_TAG#v}"` y empaquete `utilidades/` en `dist/utilidades-$VERSION.tar.gz`.
3. Suba el paquete al registro genérico con `curl --fail-with-body --silent --show-error --header "JOB-TOKEN: $CI_JOB_TOKEN" --upload-file ...`.

## Cómo comprobarla

```bash
export GITLAB_TOKEN="tu-token-con-alcance-api"
./practicas/comprobar.sh 12-operar/01-paquete-sin-acceso
```
