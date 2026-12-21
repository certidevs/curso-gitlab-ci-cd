package com.certidevs.brujula;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatIllegalArgumentException;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.util.Optional;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

class StockServiceTest {

    private StockRepository repository;
    private StockService service;

    @BeforeEach
    void setUp() {
        repository = mock(StockRepository.class);
        service = new StockService(repository);
    }

    @Test
    void devuelveLaExistenciaEncontrada() {
        Existencia expected = new Existencia("CHAQUETA-01", "Chaqueta ligera", 12, "A-03");
        when(repository.buscar("CHAQUETA-01")).thenReturn(Optional.of(expected));

        assertThat(service.buscar("CHAQUETA-01")).isEqualTo(expected);

        verify(repository).buscar("CHAQUETA-01");
    }

    @Test
    void rechazaUnSkuEnBlancoAntesDeConsultarLaBase() {
        assertThatIllegalArgumentException()
                .isThrownBy(() -> service.buscar(" "))
                .withMessage("El SKU no puede estar vacío");
    }
}
