package com.certidevs.brujula.inventario;

import java.util.List;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/existencias")
public class StockController {

    private final StockService service;

    public StockController(StockService service) {
        this.service = service;
    }

    @GetMapping
    public List<StockItem> listar() {
        return service.listar();
    }

    @GetMapping("/{sku}")
    public ResponseEntity<StockItem> buscar(@PathVariable("sku") String sku) {
        var existencia = service.buscar(sku);
        if (existencia.isEmpty()) {
            return ResponseEntity.notFound().build();
        }
        return ResponseEntity.ok(existencia.get());
    }
}
