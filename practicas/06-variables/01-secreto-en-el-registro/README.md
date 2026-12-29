# Práctica 08. Secreto en el registro y entrada del pipeline

El trabajo `desplegar-config` escribe `TOKEN_API` en el registro con `echo`. El enmascarado tapa el valor exacto, pero no una copia transformada (por ejemplo, codificada en base64), así que una credencial no se imprime nunca. Además, el entorno está fijo en el fichero (`ENTORNO: local`) en lugar de recibirse como entrada con tipo en `spec: inputs:`.

## Qué tienes que hacer

Arregla `.gitlab-ci.yml` para que:

1. Declare `spec: inputs:` en la raíz con la entrada `entorno` (`type: string`, `options: [pruebas, produccion]`, `default: pruebas`).
2. `desplegar-config` no imprima nunca el valor de `TOKEN_API` (ni `env` ni `printenv`). Solo compruebe que la variable existe y no está vacía (`test -n "${TOKEN_API:-}"`).
3. `desplegar-config` imprima `ENTORNO=$[[ inputs.entorno ]]`.

## Cómo comprobarla

```bash
export GITLAB_TOKEN="tu-token-con-alcance-api"
./practicas/comprobar.sh 06-variables/01-secreto-en-el-registro
```
