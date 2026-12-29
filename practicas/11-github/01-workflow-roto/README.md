# Práctica 15. Validar un workflow de GitHub Actions desde GitLab

Un equipo convive con GitHub y GitLab. El repositorio conserva `.github/workflows/ci.yml`, pero contiene errores que nadie detectó al moverlo: una etiqueta de runner mal escrita (`runs-on: ubunt-latest`), un error de nombre en la lista de pasos (`stepts:` en lugar de `steps:`) y ningún bloque `permissions:` de mínimo privilegio.

## Qué tienes que hacer

1. Corrige `.github/workflows/ci.yml` para que `actionlint` no encuentre errores:
   - Usa `runs-on: ubuntu-latest`.
   - Corrige `steps:`.
   - Deja `permissions: contents: read`.
2. Revisa `.gitlab-ci.yml`: ejecuta `actionlint` con la imagen `rhysd/actionlint:1.7.12` dentro del trabajo `validar-github`. No necesitas crear nada en GitHub.

## Cómo comprobarla

```bash
export GITLAB_TOKEN="tu-token-con-alcance-api"
./practicas/comprobar.sh 11-github/01-workflow-roto
```
