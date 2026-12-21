package com.certidevs.brujula.inventario;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.resttestclient.TestRestTemplate;
import org.springframework.boot.resttestclient.autoconfigure.AutoConfigureTestRestTemplate;
import org.springframework.http.HttpStatus;

@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@AutoConfigureTestRestTemplate
class StockApiServicesIT {

    @Autowired
    private TestRestTemplate http;

    @Test
    void laApiUsaElPostgresServicioDelPipeline() {
        var respuesta = http.getForEntity("/api/existencias/MOCHILA-02", java.util.Map.class);

        assertEquals(HttpStatus.OK, respuesta.getStatusCode());
        assertNotNull(respuesta.getBody());
        assertEquals("Mochila de montaña", respuesta.getBody().get("nombre"));
        assertEquals(7, respuesta.getBody().get("cantidad"));
    }
}
