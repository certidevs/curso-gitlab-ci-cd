# Chuleta 10. Pipelines por stack y pruebas de navegador

## Imágenes y caché por tecnología

| Stack | Imagen del curso | Variable o ruta de caché | Pruebas / lint |
|---|---|---|---|
| Python | `python:3.14-slim` | `PIP_CACHE_DIR=$CI_PROJECT_DIR/.cache/pip` | `pytest --junitxml=...`, `ruff check` |
| Python (`uv`) | `ghcr.io/astral-sh/uv:0.13.14-python3.14-trixie-slim` | `UV_CACHE_DIR=$CI_PROJECT_DIR/.cache/uv` | `uv sync --locked`, `uv run pytest` |
| Spring Boot | `maven:3.10.3-eclipse-temurin-21` | `-Dmaven.repo.local=$CI_PROJECT_DIR/.m2/repository` | `./mvnw test`, `./mvnw verify` |
| Node / Angular / React | `node:26.15.1-bookworm-slim` | `npm_config_cache=$CI_PROJECT_DIR/.npm` | `npm ci`, `npm run lint`, `npm run test:ci` |
| Go | `golang:1.27.5-alpine` | `GOMODCACHE`, `GOCACHE` en `.cache/` | `go vet ./...`, `gotestsum` |
| .NET | `mcr.microsoft.com/dotnet/sdk:11.0.101` | `NUGET_PACKAGES=$CI_PROJECT_DIR/.nuget` | `dotnet test` |
| PHP | `php:8.6.1-cli-bookworm` | `COMPOSER_CACHE_DIR=$CI_PROJECT_DIR/.cache/composer` | `composer test` |
| Playwright | `mcr.microsoft.com/playwright:v1.66.0-noble` | `npm_config_cache=$CI_PROJECT_DIR/.npm` | `npx playwright test` |

## Informes de pruebas y cobertura

| Herramienta | Opción JUnit / cobertura | Regex `coverage:` |
|---|---|---|
| `pytest` + `pytest-cov` | `--junitxml=informe.xml --cov-report=xml:cobertura.xml` | `'/TOTAL.*\s(\d+(?:\.\d+)?%)/'` |
| Node (`node --test`) | `--experimental-test-coverage --test-reporter=junit` | `'/all files\s*\|\s*([0-9]+(?:\.[0-9]+)?)/'` |
| Jest / Vitest | `reports/junit.xml` + `cobertura-coverage.xml` | `'/^All files\s*\|\s*([0-9]+(?:\.[0-9]+)?)/'` |
| Go (`gotestsum`) | `--junitfile reports/junit.xml` | `'/^COVERAGE: ([0-9]+(?:\.[0-9]+)?)%$/'` |

## Errores típicos

| Síntoma | Causa y salida |
|---|---|
| Caché Maven vacía en cada pipeline | Maven guarda en `/root/.m2`. Pasa `-Dmaven.repo.local=$CI_PROJECT_DIR/.m2/repository`. |
| Playwright pide bajar navegadores | La versión de `@playwright/test` no coincide con la imagen Docker. Alinéalas. |
| Prueba de integración dependiente del orden | Limpia las tablas en el fixture antes de cada prueba. |
| Cobertura siempre en blanco en GitLab | Falta la regex `coverage:` o lleva algo detrás de la última barra (`/.../i` no funciona). |

## Ejemplo listo para copiar

```yaml
pruebas-node:
  stage: test
  image: node:26.15.1-bookworm-slim
  script:
    - mkdir -p reports
    - node --test --experimental-test-coverage --test-reporter=spec --test-reporter-destination=stdout --test-reporter=junit --test-reporter-destination=reports/junit.xml envio.test.mjs
  coverage: '/all files\s*\|\s*([0-9]+(?:\.[0-9]+)?)/'
  artifacts:
    when: always
    reports:
      junit: reports/junit.xml
```
