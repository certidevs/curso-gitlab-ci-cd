# Práctica 13. Consultar la API con `glab` dentro del pipeline

El trabajo `consultar-glab` quiere pedir a la API los trabajos de su propio pipeline con la CLI `glab` y guardar el JSON en `trabajos.json`, pero falla por dos motivos:

1. Intenta autenticarse con una variable `TOKEN_INEXISTENTE` que no existe, en lugar de activar `GLAB_ENABLE_CI_AUTOLOGIN: "true"`.
2. No publica `trabajos.json` como artefacto.

## Qué tienes que hacer

Arregla `.gitlab-ci.yml` para que:

1. Use la imagen `registry.gitlab.com/gitlab-org/cli:v1.140.0`.
2. Active `GLAB_ENABLE_CI_AUTOLOGIN: "true"` y quite la referencia a `TOKEN_INEXISTENTE`.
3. Consulte `glab api "projects/$CI_PROJECT_ID/pipelines/$CI_PIPELINE_ID/jobs"` y guarde la salida en `trabajos.json` como artefacto.

El token del trabajo solo llega a una parte de la API: lee los trabajos de un pipeline, las releases o los paquetes, pero `projects/$CI_PROJECT_ID` responde `404 Project Not Found`. Para esa ruta hace falta un token de proyecto guardado en una variable.

## Cómo comprobarla

```bash
export GITLAB_TOKEN="tu-token-con-alcance-api"
./practicas/comprobar.sh 09-glab/01-pipeline-con-glab
```
