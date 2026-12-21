package com.certidevs.brujula;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.resttestclient.autoconfigure.AutoConfigureRestTestClient;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.SpringBootTest.WebEnvironment;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.test.web.servlet.client.RestTestClient;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

@Testcontainers
@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@AutoConfigureRestTestClient
class StockApiContainerIT {

    @Container
    static final PostgreSQLContainer<?> POSTGRES = new PostgreSQLContainer<>(
            DockerImageName.parse("postgres:18.7-alpine"))
            .withDatabaseName("brujula")
            .withUsername("brujula")
            .withPassword("brujula")
            .withCreateContainerCmdModifier(command -> command.withName("bd"));

    @Autowired
    private RestTestClient client;

    @DynamicPropertySource
    static void postgresProperties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", POSTGRES::getJdbcUrl);
        registry.add("spring.datasource.username", POSTGRES::getUsername);
        registry.add("spring.datasource.password", POSTGRES::getPassword);
    }

    @Test
    void obtieneUnaExistenciaDePostgres() {
        client.get()
                .uri("/api/existencias/CHAQUETA-01")
                .exchange()
                .expectStatus().isOk()
                .expectBody(Existencia.class)
                .value(existencia -> assertThat(existencia)
                        .isEqualTo(new Existencia("CHAQUETA-01", "Chaqueta ligera", 12, "A-03")));
    }

    @Test
    void devuelve404CuandoNoExisteElSku() {
        client.get()
                .uri("/api/existencias/NO-EXISTE")
                .exchange()
                .expectStatus().isNotFound()
                .expectBody()
                .jsonPath("$.error").isEqualTo("No existe el SKU NO-EXISTE");
    }
}
