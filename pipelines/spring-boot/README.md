# Inventario Spring Boot
`./mvnw verify` ejecuta pruebas unitarias con Surefire e integración con Failsafe y Testcontainers.
La alternativa con PostgreSQL como servicio usa `./mvnw verify -Dit.include='**/*ServicesIT.java'`.
