package com.certidevs.brujula;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.resttestclient.autoconfigure.AutoConfigureRestTestClient;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.SpringBootTest.WebEnvironment;
import org.springframework.test.web.servlet.client.RestTestClient;

@SpringBootTest(webEnvironment = WebEnvironment.RANDOM_PORT)
@AutoConfigureRestTestClient
class StockApiServicesIT {

    @Autowired
    private RestTestClient client;

    @Test
    void obtieneUnaExistenciaDelServicioPostgres() {
        client.get()
                .uri("/api/existencias/CHAQUETA-01")
                .exchange()
                .expectStatus().isOk()
                .expectBody(Existencia.class)
                .value(existencia -> assertThat(existencia)
                        .isEqualTo(new Existencia("CHAQUETA-01", "Chaqueta ligera", 12, "A-03")));
    }
}
