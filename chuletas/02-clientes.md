# Chuleta 02. Git y clientes para GitLab

## Órdenes de Git útiles con pipelines

| Orden | Qué hace |
|---|---|
| `git switch -c feat/cambio` | Crea y cambia a una rama de trabajo nueva |
| `git diff origin/main...HEAD` | Muestra los cambios de la rama desde su base común |
| `git rebase origin/main` | Reaplica los commits de tu rama sobre `origin/main` |
| `git push --force-with-lease` | Sube una rama reescrita sin pisar commits ajenos |
| `git revert <sha>` | Deshace un commit publicado sin reescribir el historial |
| `git bisect start HEAD <sha-bueno>` | Localiza por bisección el commit que rompió una prueba |
| `git reflog` | Recupera un commit o rama tras un movimiento erróneo |

## Opciones de `git push` que entiende GitLab

| Opción | Efecto en GitLab |
|---|---|
| `-o ci.skip` | Sube el commit sin crear pipeline |
| `-o ci.variable="CLAVE=valor"` | Pasa una variable al pipeline de ese push |
| `-o merge_request.create` | Abre una merge request desde la rama subida |
| `-o merge_request.target=main` | Fija la rama destino de la merge request |
| `-o merge_request.remove_source_branch` | Borra la rama origen al fusionar |
| `-o merge_request.auto_merge` | Fusiona sola cuando el pipeline acaba en verde |

## Errores típicos

| Síntoma | Causa y salida |
|---|---|
| Push rechazado (`non-fast-forward`) | El remoto tiene commits nuevos o rehiciste el historial. Usa `git pull --rebase` o `--force-with-lease`. |
| Un secreto borrado con `git rm` sigue visible | Sigue en commits anteriores. Revoca la credencial de inmediato y reescribe historial solo si toca. |
| Pipeline innecesario en un cambio de texto | Sube con `-o ci.skip` o incluye `[skip ci]` en el mensaje del commit. |
| `HTTP Basic: Access denied` | Token caducado o sin alcance `write_repository`. Renueva el acceso o usa SSH. |

## Ejemplo listo para copiar

```bash
git switch -c fix/timeout-pruebas
git add .gitlab-ci.yml
git commit -m "Ajusta el tiempo de espera del trabajo"
git push -u origin fix/timeout-pruebas \
  -o merge_request.create \
  -o merge_request.target=main \
  -o ci.variable="MODO=rapido"
```
