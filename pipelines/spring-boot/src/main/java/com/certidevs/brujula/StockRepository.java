package com.certidevs.brujula;

import java.util.Optional;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
public class StockRepository {

    private final JdbcTemplate jdbcTemplate;

    public StockRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public Optional<Existencia> buscar(String sku) {
        return jdbcTemplate.query(
                "SELECT sku, nombre, unidades, ubicacion FROM existencias WHERE sku = ?",
                (resultSet, rowNumber) -> new Existencia(
                        resultSet.getString("sku"),
                        resultSet.getString("nombre"),
                        resultSet.getInt("unidades"),
                        resultSet.getString("ubicacion")),
                sku)
                .stream()
                .findFirst();
    }
}
