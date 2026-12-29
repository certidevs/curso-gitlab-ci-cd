# Práctica 07. Trabajo colgado en *Pending* y sin límites

El trabajo `comprobar-entorno` pide la etiqueta `gpu-inexistente`, así que ningún runner del laboratorio lo recoge y el pipeline se queda esperando. Además, no fija un límite de tiempo (`timeout:`) ni un reintento controlado (`retry:`) ante fallos del runner.

## Qué tienes que hacer

Arregla `.gitlab-ci.yml` para que:

1. Elimine la etiqueta inexistente `tags: [gpu-inexistente]` (los runners del laboratorio ejecutan trabajos sin etiqueta).
2. Añada `timeout: 5 minutes` en `comprobar-entorno`.
3. Añada `retry: {max: 1, when: runner_system_failure}` para reintentar solo fallos del sistema del runner.

## Cómo comprobarla

```bash
export GITLAB_TOKEN="tu-token-con-alcance-api"
./practicas/comprobar.sh 05-ejecutores/01-etiquetas-y-limites
```
