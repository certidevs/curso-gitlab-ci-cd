# Práctica 09. Un `include` cuyos comandos se pisan

El fichero `ci/base.yml` define la plantilla `.base-python` con un `before_script` que prepara el entorno e imprime `BASE_PRECIOS_Y_PEDIDOS_OK`. En `.gitlab-ci.yml`, `pruebas-pedidos` vuelve a escribir `before_script`, así que pisa el de la plantilla y se pierde la preparación común.

## Qué tienes que hacer

Arregla `.gitlab-ci.yml` para que:

1. `pruebas-precios` y `pruebas-pedidos` hereden `.base-python` con `extends: .base-python`.
2. `pruebas-pedidos` conserve el `before_script` de `.base-python` usando `!reference [.base-python, before_script]` antes de sus propios pasos.
3. No modifiques `ci/base.yml`.

## Cómo comprobarla

```bash
export GITLAB_TOKEN="tu-token-con-alcance-api"
./practicas/comprobar.sh 07-reutilizar/01-include-que-pisa
```
