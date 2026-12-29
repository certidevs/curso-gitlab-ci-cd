# Práctica 06. Servicio PostgreSQL y artefacto entre etapas

El trabajo `integracion` levanta PostgreSQL como servicio, pero intenta conectarse a `localhost`, que apunta al contenedor del trabajo y no al servicio. Además, el trabajo `resumen` necesita leer `informe-bd.txt` creado por `integracion`.

## Qué tienes que hacer

Arregla `.gitlab-ci.yml` para que:

1. El servicio `postgres:18-alpine` tenga `alias: bd` y `DATABASE_URL` apunte a `postgresql://brujula:solo-para-pruebas@bd:5432/brujula`.
2. `integracion` publique `informe-bd.txt` como artefacto.
3. `resumen` descargue solo ese artefacto con `dependencies: [integracion]` y muestre su contenido (`productos=3`).

## Cómo comprobarla

```bash
export GITLAB_TOKEN="tu-token-con-alcance-api"
./practicas/comprobar.sh 04-artefactos/02-servicio-y-artefacto
```
