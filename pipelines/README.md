# Un proyecto por lección

Cada carpeta es un proyecto pequeño con su código, sus dependencias fijadas y, si la lección no lo construye desde cero, su `.gitlab-ci.yml`. Copia la carpeta a un proyecto nuevo de tu GitLab y sigue la lección.

## Recetas por tecnología

| Carpeta | Qué comprueba el pipeline |
|---|---|
| [`fastapi/`](fastapi) | API en Python |
| [`spring-boot/`](spring-boot) | API en Java |
| [`angular/`](angular) | Web en Angular |
| [`playwright/`](playwright) | Pruebas de navegador con Playwright |
| [`selenium/`](selenium) | Pruebas de navegador con Selenium |
| [`react-vite/`](react-vite), [`node-express/`](node-express), [`go/`](go), [`dotnet/`](dotnet), [`laravel/`](laravel) | Otras cinco tecnologías, con el mismo esquema |

El `.gitlab-ci.yml` de esta carpeta ejecuta las cinco últimas a la vez y publica sus informes de pruebas y de cobertura.

## Artefactos, caché e imágenes

| Carpeta | Lección |
|---|---|
| [`artefactos/`](artefactos) | Artefactos |
| [`informes/`](informes) | Informes de pruebas, cobertura y calidad |
| [`cache/`](cache) | Caché de dependencias |
| [`servicios/`](servicios) | Pruebas con una base de datos al lado |
| [`imagenes/`](imagenes) | Construir y publicar imágenes de contenedor |
| [`acelerar-pipeline/`](acelerar-pipeline) | Acelerar un pipeline lento |

## Operar

| Carpeta | Lección |
|---|---|
| [`paquetes/`](paquetes) | Registro de paquetes |
| [`infraestructura/`](infraestructura) | Infraestructura como código |
| [`migraciones-bd/`](migraciones-bd) | Migraciones de base de datos |
| [`mantener-runners/`](mantener-runners) | Mantener los runners |
| [`kubernetes/`](kubernetes) | Desplegar en Kubernetes |
