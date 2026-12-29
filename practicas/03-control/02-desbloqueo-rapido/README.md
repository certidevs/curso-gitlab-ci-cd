# Práctica 04. Desbloquear el pipeline y frenar publicaciones

El pipeline de este proyecto tiene dos problemas:

1. `empaquetar` está en la etapa `build`, así que espera a que termine `estilo-lento` aunque solo necesita `compilar`.
2. `publicar` se lanza automáticamente en cualquier rama, incluidas las ramas de trabajo.

## Qué tienes que hacer

Actualiza `.gitlab-ci.yml` para que:

1. `empaquetar` use `needs: [compilar]` y arranque en cuanto termine `compilar`, sin esperar a `estilo-lento`.
2. `publicar` solo exista en la rama por defecto (`$CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH`) y quede en espera manual (`when: manual`).

No reduzcas el `sleep` de `estilo-lento` ni borres trabajos.

## Cómo comprobarla

```bash
export GITLAB_TOKEN="tu-token-con-alcance-api"
./practicas/comprobar.sh 03-control/02-desbloqueo-rapido
```
