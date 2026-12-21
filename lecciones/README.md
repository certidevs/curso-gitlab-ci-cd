# Código de las lecciones

Cada carpeta tiene los ficheros de una lección. Si la lección cambia un fichero por el camino, `versiones/` guarda los pasos en orden y el fichero principal es el último.

## 1. Qué es GitLab CI/CD y primer pipeline
- [Qué es GitLab CI/CD y cómo se ejecuta un pipeline](01-fundamentos/01-introduccion)
- [El fichero de configuración del pipeline](01-fundamentos/03-fichero-de-configuracion)
- [Etapas y trabajos](01-fundamentos/04-etapas-y-trabajos)
- [Tu primer pipeline completo: de la configuración al registro](01-fundamentos/05-primer-pipeline)
- [Depurar un pipeline que falla o que no arranca](01-fundamentos/06-depurar)

## 2. Controlar la ejecución
- [Reglas de ejecución](02-control/01-reglas)
- [Dependencias entre trabajos](02-control/02-dependencias)
- [Pipelines de merge request y programados](02-control/03-pipelines-de-merge-request)
- [Pipelines hijos y entre proyectos](02-control/04-pipelines-hijos)
- [Un pipeline distinto por rama y por cambio](02-control/05-pipeline-por-rama)

## 3. Artefactos y caché

## 4. Ejecutores
- [Tipos de ejecutor y cómo se asignan los trabajos](04-ejecutores/01-ejecutores)
- [Registrar un ejecutor propio](04-ejecutores/02-ejecutor-propio)
- [Aislamiento y seguridad de los ejecutores](04-ejecutores/03-aislamiento)
- [Escalado y coste](04-ejecutores/04-escalado)

## 5. Variables, entradas y secretos
- [Variables de CI/CD y su precedencia](05-variables/01-variables)
- [Entradas del pipeline](05-variables/02-entradas)
- [Secretos: el gestor propio y los externos](05-variables/03-secretos)
- [Proteger las credenciales de un despliegue](05-variables/04-configurar-secretos)

## 6. Componentes y plantillas
- [Incluir y extender configuración](06-reutilizar/01-inclusiones)
- [Componentes de CI/CD y su catálogo](06-reutilizar/02-componentes)
- [Crear y publicar un componente](06-reutilizar/03-crear-componente)
- [Una plantilla común para varios proyectos](06-reutilizar/04-plantilla-de-equipo)
- [Migrar a GitLab CI/CD desde GitHub Actions o Jenkins](06-reutilizar/05-migrar)

## 7. Entornos, despliegue y seguridad
- [Entornos y despliegues](07-despliegue/01-entornos)
- [Desplegar una aplicación en dos entornos](07-despliegue/02-desplegar)
- [Un entorno de revisión para cada merge request](07-despliegue/03-entornos-de-revision)
- [Aprobaciones y despliegues protegidos](07-despliegue/04-aprobaciones)
- [Análisis de seguridad en el pipeline](07-despliegue/05-analisis-de-seguridad)
- [Seguridad del propio pipeline](07-despliegue/06-seguridad-del-pipeline)
- [Publicar versiones con etiquetas, notas y descargas](07-despliegue/07-versiones)
- [Lista de comprobación de un pipeline de equipo](07-despliegue/08-lista-de-comprobacion)

## 8. GitLab desde la terminal con glab
- [De la incidencia a la fusión sin salir de la terminal](08-glab/02-glab-merge-requests)
- [Seguir, lanzar y arreglar pipelines con glab](08-glab/03-glab-pipelines)
- [Variables, programaciones y runners con glab](08-glab/04-glab-administrar)
- [La API de GitLab desde la terminal: consultas, alias y scripts](08-glab/05-glab-api)
- [Usar glab dentro de un trabajo de CI/CD](08-glab/06-glab-en-el-pipeline)
- [Un cambio completo, de la incidencia a producción, con glab](08-glab/07-glab-practica)

## 9. Pipelines por stack y pruebas de navegador
- [Pipeline de una API con FastAPI y PostgreSQL](09-recetas/01-receta-fastapi)
- [Pipeline de un servicio con Spring Boot y Testcontainers](09-recetas/02-receta-spring-boot)
- [Pipeline de una aplicación Angular](09-recetas/03-receta-angular)
- [Pruebas de navegador con Playwright en el pipeline](09-recetas/04-receta-playwright)
- [Pruebas de navegador con Selenium en el pipeline](09-recetas/05-receta-selenium)
- [React, Node, .NET, Go y PHP: qué cambia en cada pipeline](09-recetas/06-receta-otros-stacks)

## 10. GitLab, GitHub y Jenkins: comparar, migrar y convivir

## 11. Git y clientes para GitLab

## 12. Paquetes, infraestructura y runners en producción
