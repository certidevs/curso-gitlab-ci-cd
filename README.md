# Curso de GitLab CI/CD: laboratorio y código

Código, laboratorio y prácticas del [curso completo de GitLab CI/CD](https://campus.certidevs.com/catalogo/cursos/certificado-completo-gitlab-ci) de CertiDevs. Con unas pocas órdenes tienes en tu ordenador un GitLab completo, con un runner, un registro de imágenes y dos servidores en los que se despliega de verdad.

## Qué hay aquí

| Carpeta | Qué es |
|---|---|
| [`entorno/`](entorno) | El laboratorio: GitLab, runner, registro y los servidores de pruebas y producción |
| [`catalogo/`](catalogo) | La aplicación del curso, una tienda de montaña en Python, sin pipeline. Es el punto de partida |
| [`catalogo-completo/`](catalogo-completo) | La misma aplicación con el pipeline terminado: pruebas, análisis, imagen y despliegue en dos entornos |
| [`lecciones/`](lecciones) | Los ficheros de cada lección, como quedan al final y paso a paso |
| [`pipelines/`](pipelines) | Un proyecto pequeño por lección: recetas por tecnología, caché, imágenes, migraciones, Kubernetes |
| [`despliegue/`](despliegue) | El catálogo preparado para las lecciones de despliegue y seguridad |
| [`monorepo/`](monorepo), [`calidad/`](calidad) | Dos aplicaciones en un repositorio y otro proyecto al que llamar, para los pipelines hijos y entre proyectos |
| [`plantillas/`](plantillas), [`inclusiones/`](inclusiones), [`ci-compartido/`](ci-compartido) | Configuración compartida entre proyectos con `include` |
| [`componentes-ejemplo/`](componentes-ejemplo), [`componentes-python/`](componentes-python) | Componentes de CI/CD para usar y para publicar |
| [`practicas/`](practicas) | 16 prácticas guiadas con solución y un script que las comprueba en tu GitLab |
| [`chuletas/`](chuletas) | Una chuleta de una página por cada módulo del curso |

## Montar el laboratorio

Necesitas [Docker](https://docs.docker.com/get-started/get-docker/) con 6 GB de memoria asignados, unos 10 GB de disco y una terminal con `bash` (en Windows, WSL).

```bash
git clone https://github.com/certidevs/curso-gitlab-ci-cd.git
cd curso-gitlab-ci-cd/entorno
cp .env.example .env        # cambia las dos contraseñas
docker compose up -d
./preparar.sh
```

La primera vez tarda varios minutos. Al terminar, entra en <http://gitlab.localtest.me:8929> con el usuario `ana` y la contraseña `LAB_PASSWORD` de tu `.env`.

| Servicio | Dirección |
|---|---|
| GitLab | <http://gitlab.localtest.me:8929> |
| Registro de imágenes | `gitlab.localtest.me:5050` |
| Servidor de pruebas | <http://localhost:8081> |
| Servidor de producción | <http://localhost:8082> |

`localtest.me` es un dominio público que apunta a tu propio equipo. Si tu red no lo resuelve, añade `127.0.0.1 gitlab.localtest.me` al fichero `hosts`.

## Subir la aplicación

Crea en GitLab el proyecto vacío `catalogo` dentro del grupo `brujula`, sin README, y súbela desde la raíz de este repositorio:

```bash
cp -R catalogo ~/catalogo && cd ~/catalogo
git init -b main && git add . && git commit -m "Primera versión"
git remote add origin http://gitlab.localtest.me:8929/brujula/catalogo.git
git push -u origin main
```

Para probar `catalogo-completo`, crea antes en *Settings > CI/CD > Variables* estas dos variables de tipo *File*, protegidas:

| Variable | Contenido |
|---|---|
| `CLAVE_DESPLIEGUE` | `entorno/claves/despliegue`, con su salto de línea final |
| `HUELLAS_SERVIDORES` | `entorno/claves/known_hosts` |

## Parar y borrar

```bash
docker compose stop         # lo para y conserva todo
docker compose up -d        # lo vuelve a arrancar
docker compose down -v      # lo borra con sus proyectos
```

Después de `down -v`, vuelve a ejecutar `./preparar.sh` al levantarlo.

## Usarlo con GitLab.com

La sintaxis del pipeline es la misma en GitLab.com. Los despliegues necesitan un servidor tuyo al que se llegue desde internet: pon su nombre en `SERVIDOR` y su clave en las variables.

## Aviso

El laboratorio es para practicar en tu ordenador. Usa HTTP sin cifrar, un runner con privilegios y Docker dentro de Docker, y solo escucha en `127.0.0.1`. No lo publiques en internet.

## Licencia

[MIT](LICENSE). GitLab es una marca de GitLab Inc. Este repositorio no está afiliado a GitLab.
