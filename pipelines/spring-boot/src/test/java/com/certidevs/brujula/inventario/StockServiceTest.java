package com.certidevs.brujula.inventario;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.Mockito.when;

import java.util.List;
import java.util.Optional;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

@ExtendWith(MockitoExtension.class)
class StockServiceTest {

    @Mock
    private StockRepository repository;

    @InjectMocks
    private StockService service;

    @Test
    void listaLasExistencias() {
        var chaqueta = new StockItem("CHAQUETA-01", "Chaqueta ligera", 12);
        when(repository.findAll()).thenReturn(List.of(chaqueta));

        assertEquals(List.of(chaqueta), service.listar());
    }

    @Test
    void buscaPorSkuSinInventarUnaExistencia() {
        var mochila = new StockItem("MOCHILA-02", "Mochila de montaña", 7);
        when(repository.findById("MOCHILA-02")).thenReturn(Optional.of(mochila));
        when(repository.findById("NO-EXISTE")).thenReturn(Optional.empty());

        assertEquals(mochila, service.buscar("MOCHILA-02").orElseThrow());
        assertTrue(service.buscar("NO-EXISTE").isEmpty());
    }
}
