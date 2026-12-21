package com.certidevs.brujula.inventario;

import java.util.List;
import java.util.Optional;

import org.springframework.stereotype.Service;

@Service
public class StockService {

    private final StockRepository repository;

    public StockService(StockRepository repository) {
        this.repository = repository;
    }

    public List<StockItem> listar() {
        return repository.findAll();
    }

    public Optional<StockItem> buscar(String sku) {
        return repository.findById(sku);
    }
}
