package com.certidevs.brujula;

import java.util.NoSuchElementException;

import org.springframework.stereotype.Service;

@Service
public class StockService {

    private final StockRepository repository;

    public StockService(StockRepository repository) {
        this.repository = repository;
    }

    public Existencia buscar(String sku) {
        if (sku == null || sku.isBlank()) {
            throw new IllegalArgumentException("El SKU no puede estar vacío");
        }
        return repository.buscar(sku)
                .orElseThrow(() -> new NoSuchElementException("No existe el SKU " + sku));
    }
}
