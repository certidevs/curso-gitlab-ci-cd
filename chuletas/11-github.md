# Chuleta 11. GitLab CI/CD frente a GitHub Actions y Jenkins

## Equivalencias de conceptos

| GitLab CI/CD | GitHub Actions | Jenkins (Declarative) |
|---|---|---|
| `.gitlab-ci.yml` | `.github/workflows/*.yml` | `Jenkinsfile` |
| `stages` | `jobs.<id>.needs` | `stages { stage(...) }` |
| `image` | `container.image` | `agent { docker { image ... } }` |
| `variables` | `env` | `environment` |
| `rules` | `on` + `if` | `when` |
| `artifacts` | `actions/upload-artifact` | `archiveArtifacts` |
| `cache` | `actions/cache` | caché en agente o plugin |
| `include` / componente | Reusable workflow / Action | Shared Library |
| Runner propio (`glrt-`) | Self-hosted runner | Agent / node con label |
| Merge request | Pull request | Change request |

## Validar workflows de GitHub en local o desde GitLab

| Orden | Qué comprueba |
|---|---|
| `docker run --rm -v "$PWD:/repo" -w /repo rhysd/actionlint:1.7.12` | Sintaxis, claves, expresiones, etiquetas de runner y `shellcheck` |

## Errores típicos al migrar o convivir

| Síntoma | Causa y salida |
|---|---|
| Workflows `.github/workflows/` no corren en GitLab | GitLab los conserva como ficheros normales; solo ejecuta `.gitlab-ci.yml`. |
| Secretos no se copian al importar | GitLab no importa secretos de Actions; créalos de nuevo en *Settings > CI/CD > Variables*. |
| Dos plataformas editadas a la vez | Define una sola fuente de verdad y usa *push mirror* en el sentido elegido. |
| `actionlint` avisa de etiqueta desconocida | Revisa erratas en `runs-on:` (por ejemplo `ubunt-latest` en vez de `ubuntu-latest`). |

## Ejemplo listo para copiar

```yaml
stages: [test]

validar-github:
  stage: test
  image:
    name: rhysd/actionlint:1.7.12
    entrypoint: [""]
  script:
    - actionlint .github/workflows/*.yml
```
