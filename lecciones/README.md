# Código de las lecciones

Cada carpeta tiene los ficheros de una lección. Si la lección cambia un fichero por el camino, `versiones/` guarda los pasos en orden y el fichero principal es el último.

## 1. Qué es GitLab CI/CD y primer pipeline
- [Qué es GitLab CI/CD y cómo se ejecuta un pipeline](01-fundamentos/01-introduccion)
- [El fichero de configuración del pipeline](01-fundamentos/03-fichero-de-configuracion)
- [Etapas y trabajos](01-fundamentos/04-etapas-y-trabajos)
- [Tu primer pipeline completo: de la configuración al registro](01-fundamentos/05-primer-pipeline)
- [Depurar un pipeline que falla o que no arranca](01-fundamentos/06-depurar)

## 2. Git y clientes para GitLab
- [Git para trabajar con pipelines: ramas, commits y cambios pequeños](02-clientes/01-git-flujo)
- [Conflictos, vuelta atrás y secretos en el historial](02-clientes/02-git-deshacer)
- [Lo que Git hace solo con GitLab: opciones de push, firmas y accesos](02-clientes/03-git-opciones-de-push)
- [GitLab en Visual Studio Code con la extensión oficial](02-clientes/04-vscode)
- [Web IDE, JetBrains y aplicaciones de escritorio](02-clientes/05-otros-clientes)

## 3. Controlar la ejecución
- [Reglas de ejecución](03-control/01-reglas)
- [Dependencias entre trabajos](03-control/02-dependencias)
- [Pipelines de merge request y programados](03-control/03-pipelines-de-merge-request)
- [Pipelines hijos y entre proyectos](03-control/04-pipelines-hijos)
- [Un pipeline distinto por rama y por cambio](03-control/05-pipeline-por-rama)

## 4. Artefactos y caché
- [Artefactos e informes](04-artefactos/01-artefactos)
- [Pruebas, cobertura y calidad dentro de la merge request](04-artefactos/02-informes-de-pruebas)
- [Caché de dependencias](04-artefactos/03-cache)
- [Pruebas de integración con una base de datos de verdad](04-artefactos/04-servicios)
- [Construir y publicar imágenes de contenedor](04-artefactos/05-imagenes)
- [Construir imágenes sin privilegios con Buildah](04-artefactos/06-buildah-rootless)
- [Acelerar un pipeline lento](04-artefactos/07-acelerar-pipeline)

## 5. Ejecutores
- [Tipos de ejecutor y cómo se asignan los trabajos](05-ejecutores/01-ejecutores)
- [Registrar un ejecutor propio](05-ejecutores/02-ejecutor-propio)
- [Aislamiento y seguridad de los ejecutores](05-ejecutores/03-aislamiento)
- [Escalado y coste](05-ejecutores/04-escalado)

## 6. Variables, entradas y secretos
- [Variables de CI/CD y su precedencia](06-variables/01-variables)
- [Entradas del pipeline](06-variables/02-entradas)
- [Secretos: el gestor propio y los externos](06-variables/03-secretos)
- [Proteger las credenciales de un despliegue](06-variables/04-configurar-secretos)

## 7. Componentes y plantillas
- [Incluir y extender configuración](07-reutilizar/01-inclusiones)
- [Componentes de CI/CD y su catálogo](07-reutilizar/02-componentes)
- [Crear y publicar un componente](07-reutilizar/03-crear-componente)
- [Una plantilla común para varios proyectos](07-reutilizar/04-plantilla-de-equipo)
- [Migrar a GitLab CI/CD desde GitHub Actions o Jenkins](07-reutilizar/05-migrar)

## 8. Entornos, despliegue y seguridad
- [Entornos y despliegues](08-despliegue/01-entornos)
- [Desplegar una aplicación en dos entornos](08-despliegue/02-desplegar)
- [Un entorno de revisión para cada merge request](08-despliegue/03-entornos-de-revision)
- [Aprobaciones y despliegues protegidos](08-despliegue/04-aprobaciones)
- [Análisis de seguridad en el pipeline](08-despliegue/05-analisis-de-seguridad)
- [Seguridad del propio pipeline](08-despliegue/06-seguridad-del-pipeline)
- [Publicar versiones con etiquetas, notas y descargas](08-despliegue/07-versiones)
- [Lista de comprobación de un pipeline de equipo](08-despliegue/08-lista-de-comprobacion)

## 9. GitLab desde la terminal con glab
- [De la incidencia a la fusión sin salir de la terminal](09-glab/02-glab-merge-requests)
- [Seguir, lanzar y arreglar pipelines con glab](09-glab/03-glab-pipelines)
- [Variables, programaciones y runners con glab](09-glab/04-glab-administrar)
- [La API de GitLab desde la terminal: consultas, alias y scripts](09-glab/05-glab-api)
- [Usar glab dentro de un trabajo de CI/CD](09-glab/06-glab-en-el-pipeline)
- [Un cambio completo, de la incidencia a producción, con glab](09-glab/07-glab-practica)

## 10. Pipelines por stack y pruebas de navegador
- [Pipeline de una API con FastAPI y PostgreSQL](10-recetas/01-receta-fastapi)
- [Pipeline de un servicio con Spring Boot y Testcontainers](10-recetas/02-receta-spring-boot)
- [Pipeline de una aplicación Angular](10-recetas/03-receta-angular)
- [Pruebas de navegador con Playwright en el pipeline](10-recetas/04-receta-playwright)
- [Pruebas de navegador con Selenium en el pipeline](10-recetas/05-receta-selenium)
- [React, Node, .NET, Go y PHP: qué cambia en cada pipeline](10-recetas/06-receta-otros-stacks)

## 11. GitLab, GitHub y Jenkins: comparar, migrar y convivir
- [GitLab y GitHub: qué cambia en el día a día](11-github/01-github-comparativa)
- [GitLab CI/CD frente a GitHub Actions](11-github/02-github-actions-comparativa)
- [GitLab CI/CD frente a Jenkins](11-github/03-jenkins-comparativa)
- [Runners propios en GitLab y en GitHub](11-github/04-runners-comparativa)
- [Trabajar con GitHub y GitLab a la vez](11-github/06-github-convivir)

## 12. Paquetes, infraestructura y runners en producción
- [Publicar una biblioteca en el registro de paquetes](12-operar/01-registro-de-paquetes)
- [Infraestructura como código con OpenTofu](12-operar/02-infraestructura)
- [Cambiar la base de datos en un despliegue sin cortes](12-operar/03-migraciones-bd)
- [Mantener runners propios: Linux, Mac, limpieza y vigilancia](12-operar/04-mantener-runners)
- [Opcional: desplegar en Kubernetes desde el pipeline](12-operar/05-kubernetes)
