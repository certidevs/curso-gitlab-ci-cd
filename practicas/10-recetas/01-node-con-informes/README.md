# Práctica 14. Pipeline de Node.js con informes y cobertura

El proyecto `envios` usa el ejecutor de pruebas nativo de Node.js (`node --test`), pero su `.gitlab-ci.yml` tiene dos carencias:

1. No genera ni publica el informe JUnit en `reports/junit.xml` (`artifacts: reports: junit:`).
2. No activa el informe de cobertura (`--experimental-test-coverage`) ni define la expresión regular `coverage:` para que GitLab extraiga el porcentaje.

## Qué tienes que hacer

Arregla `.gitlab-ci.yml` para que el trabajo `pruebas`:

1. Cree la carpeta `reports/` y ejecute `node --test` con `--experimental-test-coverage`, `--test-reporter=spec`, `--test-reporter-destination=stdout`, `--test-reporter=junit` y `--test-reporter-destination=reports/junit.xml`.
2. Defina `coverage:` para extraer el porcentaje de líneas (`all files | <número>`). La expresión va entre barras y sin nada detrás de la última: con `/.../i`, GitLab no reconoce el porcentaje.
3. Publique `reports/junit.xml` con `artifacts: reports: junit: reports/junit.xml` (`when: always`).

## Cómo comprobarla

```bash
export GITLAB_TOKEN="tu-token-con-alcance-api"
./practicas/comprobar.sh 10-recetas/01-node-con-informes
```
