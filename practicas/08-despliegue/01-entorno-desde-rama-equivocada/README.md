# Práctica 11. Despliegue desde una rama equivocada

En este proyecto, `desplegar-produccion` se ejecuta automáticamente en cualquier rama, no declara `environment:`, no tiene `resource_group:` y no exige confirmación manual. Además, `desplegar-pruebas` tampoco registra el entorno `pruebas` en GitLab.

## Qué tienes que hacer

Arregla `.gitlab-ci.yml` para que:

1. `desplegar-pruebas` declare `environment: {name: pruebas}`, `resource_group: pruebas` y solo corra en `$CI_DEFAULT_BRANCH`.
2. `desplegar-produccion` declare `environment: {name: produccion}`, `resource_group: produccion`, `needs: [desplegar-pruebas]` y una regla para `$CI_DEFAULT_BRANCH` con `when: manual` y `allow_failure: false`.
3. En ramas distintas de `main`, no se cree `desplegar-produccion`.

Nota: aquí el despliegue crea un artefacto de versión real por entorno en lugar de tocar servidores remotos, para que puedas comprobarlo sin interferir con otros proyectos.

## Cómo comprobarla

```bash
export GITLAB_TOKEN="tu-token-con-alcance-api"
./practicas/comprobar.sh 08-despliegue/01-entorno-desde-rama-equivocada
```
