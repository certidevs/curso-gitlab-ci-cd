# Práctica 03. Ejecutar solo lo que cambia

Este monorepo tiene una API en `api/` y documentación en `docs/`. Cada vez que alguien cambia una frase en `docs/guia.md`, el pipeline ejecuta también las pruebas de `api/`. Además, no tiene `workflow: rules`, así que al abrir una merge request se mezclan pipelines de rama y de merge request.

## Qué tienes que hacer

Actualiza `.gitlab-ci.yml` para que:

1. Use `workflow: rules` y lance pipelines en `merge_request_event` y en la rama por defecto (`$CI_DEFAULT_BRANCH`).
2. `revisar-docs` se ejecute cuando cambia `docs/**/*` (en merge requests usa `compare_to: refs/heads/main` o las reglas de cambios de GitLab para merge requests).
3. `pruebas-api` se ejecute solo cuando cambia `api/**/*` (y en la rama por defecto), nunca cuando una merge request toca únicamente `docs/`.

## Cómo comprobarla

```bash
export GITLAB_TOKEN="tu-token-con-alcance-api"
./practicas/comprobar.sh 03-control/01-solo-lo-que-cambia
```
