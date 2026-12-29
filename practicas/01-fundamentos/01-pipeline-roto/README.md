# Práctica 01. Pipeline que no arranca

El proyecto `notas` tiene un `.gitlab-ci.yml` con tres fallos habituales:

1. Una línea de `script` lleva dos puntos seguidos de espacio sin comillas alrededor.
2. Un trabajo usa una etapa que no existe en `stages`.
3. El trabajo `empaquetar` espera un fichero `resumen.txt` creado por `pruebas`, pero los trabajos no comparten ficheros sin pasarlos ni los publican como artefacto.

## Qué tienes que hacer

Arregla `.gitlab-ci.yml` para que:

- La validación de GitLab sea correcta.
- Existan los trabajos `formato`, `pruebas` y `empaquetar`, todos en `success`.
- `empaquetar` genere `dist/notas.tar.gz` y lo deje disponible como artefacto.

No hace falta instalar nada en tu equipo. No modifiques `notas.py` ni `test_notas.py`.

## Cómo comprobarla

```bash
export GITLAB_TOKEN="tu-token-con-alcance-api"
./practicas/comprobar.sh 01-fundamentos/01-pipeline-roto
```
