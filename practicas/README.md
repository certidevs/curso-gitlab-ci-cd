# Prácticas del curso de GitLab CI/CD

Aquí tienes 16 prácticas, una o dos por cada módulo, distintas de los ejemplos de las lecciones. Cada práctica parte de un proyecto pequeño con un fallo real o un requisito pendiente. Lo resuelves con lo que has visto hasta ese módulo, en 15 a 40 minutos.

## Cómo se hacen

1. Copia la carpeta de la práctica a un directorio de trabajo fuera de este repositorio.
2. Lee su `README.md` y reproduce el problema.
3. Edita los ficheros de la carpeta hasta cumplir lo que pide el enunciado.
4. Comprueba tu trabajo contra tu GitLab con `./practicas/comprobar.sh`.
5. Si te bloqueas, compara tu versión con la de `soluciones/` dentro del mismo módulo.

## Cómo se comprueban

Solo necesitas `bash`, `git` y Docker, las mismas herramientas del laboratorio. Exporta tu token personal en la variable `GITLAB_TOKEN` y lanza el script con el módulo y la práctica. El script nunca imprime el token.

```bash
export GITLAB_TOKEN="tu-token-con-alcance-api"
./practicas/comprobar.sh 03-control/01-solo-lo-que-cambia
```

Si quieres comprobar una solución o una copia propia, pasa la ruta como segundo argumento:

```bash
./practicas/comprobar.sh 03-control/01-solo-lo-que-cambia practicas/03-control/soluciones/01-solo-lo-que-cambia
```

Variables opcionales que admite `comprobar.sh`:

| Variable | Valor por defecto | Para qué sirve |
|---|---|---|
| `GITLAB_URL` | `http://gitlab.localtest.me:8929` | Dirección de tu GitLab |
| `GITLAB_GRUPO` | `practicas` | Grupo donde se crean los proyectos de prueba |
| `GITLAB_CONSERVAR` | `0` | Pon `1` si quieres inspeccionar el proyecto al acabar |
| `GITLAB_ESPERA` | `300` | Segundos máximos de espera por pipeline |
| `GITLAB_DOCKER_NETWORK` | automática | Red Docker si tu GitLab no responde en la red por defecto |

El script crea un proyecto `p-<módulo>-<práctica>` dentro de `GITLAB_GRUPO`, sube tu carpeta, espera a que corra el pipeline y revisa los trabajos, sus estados, el registro y los artefactos. Al terminar borra ese proyecto, salvo que pongas `GITLAB_CONSERVAR=1`; si ya existía de otra comprobación, lo borra antes de empezar. No guardes nada tuyo en él. No evalúa el YAML como texto.

Si usas `http://gitlab.localtest.me:8929` del laboratorio local, `comprobar.sh` detecta la red `gitlab-lab` y conecta desde el contenedor `python:3.14-slim`. Cuando trabajas contra `https://gitlab.com`, no hace falta ninguna red especial.

## Tabla de prácticas

| Módulo | Práctica | Qué arreglas o completas | Tiempo |
|---|---|---|---|
| 01. Fundamentos | [`01-fundamentos/01-pipeline-roto`](01-fundamentos/01-pipeline-roto/) | Tres fallos que impiden que arranque y empaquete un pipeline básico | 15 min |
| 02. Clientes | [`02-clientes/01-opciones-y-limpieza`](02-clientes/01-opciones-y-limpieza/) | Ficheros temporales en Git y opciones de push para saltar o parametrizar pipelines | 20 min |
| 03. Control | [`03-control/01-solo-lo-que-cambia`](03-control/01-solo-lo-que-cambia/) | Pipelines de merge request duplicados y pruebas lentas cuando solo cambia documentación | 25 min |
| 03. Control | [`03-control/02-desbloqueo-rapido`](03-control/02-desbloqueo-rapido/) | Pipeline lento por esperar etapas completas y publicación desde ramas incorrectas | 25 min |
| 04. Artefactos | [`04-artefactos/01-cache-que-no-acierta`](04-artefactos/01-cache-que-no-acierta/) | Caché fuera del proyecto, clave fija e informe JUnit ausente | 25 min |
| 04. Artefactos | [`04-artefactos/02-servicio-y-artefacto`](04-artefactos/02-servicio-y-artefacto/) | Servicio PostgreSQL inaccesible por usar `localhost` y artefacto no descargado | 30 min |
| 05. Ejecutores | [`05-ejecutores/01-etiquetas-y-limites`](05-ejecutores/01-etiquetas-y-limites/) | Trabajo colgado en *Pending* por etiqueta inexistente y sin límites de tiempo ni reintento | 20 min |
| 06. Variables | [`06-variables/01-secreto-en-el-registro`](06-variables/01-secreto-en-el-registro/) | Secreto impreso en el registro y selección de entorno sin `spec: inputs` | 25 min |
| 07. Reutilizar | [`07-reutilizar/01-include-que-pisa`](07-reutilizar/01-include-que-pisa/) | Un `include` cuyos comandos se pierden al redefinir `before_script` sin `extends` | 25 min |
| 07. Reutilizar | [`07-reutilizar/02-componente-con-entradas`](07-reutilizar/02-componente-con-entradas/) | Plantilla reutilizable con `spec: inputs`, opciones válidas e interpolación correcta | 30 min |
| 08. Despliegue | [`08-despliegue/01-entorno-desde-rama-equivocada`](08-despliegue/01-entorno-desde-rama-equivocada/) | Despliegue a producción desde cualquier rama, sin `environment`, `resource_group` ni aprobación manual | 30 min |
| 08. Despliegue | [`08-despliegue/02-seguridad-en-el-pipeline`](08-despliegue/02-seguridad-en-el-pipeline/) | Credencial literal, script que oculta fallos HTTP y revisión de seguridad sin informe | 30 min |
| 09. `glab` | [`09-glab/01-pipeline-con-glab`](09-glab/01-pipeline-con-glab/) | Trabajo en `release` que consulta la API con `glab` y `GLAB_ENABLE_CI_AUTOLOGIN` | 25 min |
| 10. Recetas | [`10-recetas/01-node-con-informes`](10-recetas/01-node-con-informes/) | Pipeline de Node.js que no guarda la caché de npm ni publica pruebas y cobertura | 35 min |
| 11. GitHub | [`11-github/01-workflow-roto`](11-github/01-workflow-roto/) | Workflow de GitHub Actions con errores validado desde GitLab con `actionlint` | 25 min |
| 12. Operar | [`12-operar/01-paquete-sin-acceso`](12-operar/01-paquete-sin-acceso/) | Paquete genérico publicado en cada commit de `main` con versión fija en lugar de tags `v*` | 30 min |

## Soluciones

Cada módulo guarda sus soluciones en `practicas/NN-<módulo>/soluciones/NN-<nombre>/`. Intenta la práctica antes de abrirlas. Para ver la diferencia, pasa el comprobador primero con el punto de partida, que falla, y después con la solución.
