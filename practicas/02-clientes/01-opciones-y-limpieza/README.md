# Práctica 02. Limpieza de repositorio y opciones de push

En este proyecto alguien subió un fichero `ajustes.env` de prueba y un temporal `borrador.tmp`, y el `.gitignore` no los excluye. Además, el trabajo `verificar` del pipeline no imprime el valor de la variable `ETIQUETA` que se pasa al hacer `git push -o ci.variable="ETIQUETA=..."`.

## Qué tienes que hacer

1. Elimina `ajustes.env` y `borrador.tmp` de la carpeta.
2. Añade `*.tmp` y `*.env` a `.gitignore`.
3. Actualiza `.gitlab-ci.yml` para que el trabajo `verificar` imprima `ETIQUETA=$ETIQUETA` cuando reciba esa variable desde una opción de push o desde la API.

Cuando practiques en tu copia Git, prueba también a subir un cambio menor de documentación con `git push -o ci.skip`.

## Cómo comprobarla

```bash
export GITLAB_TOKEN="tu-token-con-alcance-api"
./practicas/comprobar.sh 02-clientes/01-opciones-y-limpieza
```
