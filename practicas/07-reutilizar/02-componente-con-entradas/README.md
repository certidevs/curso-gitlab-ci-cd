# Práctica 10. Plantilla reutilizable con entradas

El equipo quiere comprobar dos servicios (`api` y `web`) con una misma plantilla `ci/comprobar.yml`. Ahora la plantilla tiene errores: le falta la sección `spec: inputs:` con `servicio` y `modo` (opciones `basico` y `estricto`), y `.gitlab-ci.yml` la incluye sin pasar `inputs:`.

## Qué tienes que hacer

1. En `ci/comprobar.yml`, declara `spec: inputs:` con:
   - `servicio` (`type: string`, obligatoria).
   - `modo` (`type: string`, `options: [basico, estricto]`, `default: basico`).
   - El trabajo `comprobar-$[[ inputs.servicio ]]` que imprime `SERVICIO=$[[ inputs.servicio ]] MODO=$[[ inputs.modo ]]`.
2. En `.gitlab-ci.yml`, incluye `ci/comprobar.yml` dos veces: una con `servicio: api`, `modo: estricto` y otra con `servicio: web`, `modo: basico`.

## Cómo comprobarla

```bash
export GITLAB_TOKEN="tu-token-con-alcance-api"
./practicas/comprobar.sh 07-reutilizar/02-componente-con-entradas
```
