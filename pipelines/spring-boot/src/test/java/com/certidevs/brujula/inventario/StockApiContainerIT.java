package com.certidevs.brujula.inventario;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.resttestclient.TestRestTemplate;
import org.springframework.boot.resttestclient.autoconfigure.AutoConfigureTestRestTemplate;
import org.springframework.http.HttpStatus;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.postgresql.PostgreSQLContainer;

@Testcontainers
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@AutoConfigureTestRestTemplate
class StockApiContainerIT {

    @Container
    static final PostgreSQLContainer DATABASE = new PostgreSQLContainer("postgres:18.7-alpine")
            .withDatabaseName("brujula")
            .withUsername("brujula")
            .withPassword("brujula")
            .withCommand("postgres", "-c", "shared_buffers=32MB", "-c", "max_connections=20")
            .withCreateContainerCmdModifier(cmd -> {
                cmd.withName("postgres");
                cmd.getHostConfig().withMemory(256L * 1024 * 1024);
            });

    @Autowired
    private TestRestTemplate http;

    @DynamicPropertySource
    static void datasource(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", DATABASE::getJdbcUrl);
        registry.add("spring.datasource.username", DATABASE::getUsername);
        registry.add("spring.datasource.password", DATABASE::getPassword);
    }

    @Test
    void flywayCreaElEsquemaYLaApiLeePostgres() {
        var respuesta = http.getForEntity("/api/existencias/CHAQUETA-01", java.util.Map.class);

        assertEquals(HttpStatus.OK, respuesta.getStatusCode());
        assertNotNull(respuesta.getBody());
        assertEquals("Chaqueta ligera", respuesta.getBody().get("nombre"));
        assertEquals(12, respuesta.getBody().get("cantidad"));
    }
}
