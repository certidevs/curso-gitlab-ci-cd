package com.certidevs.brujula.inventario;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "existencias")
public class StockItem {

    @Id
    @Column(length = 40, nullable = false)
    private String sku;

    @Column(length = 120, nullable = false)
    private String nombre;

    @Column(nullable = false)
    private int cantidad;

    protected StockItem() {
    }

    public StockItem(String sku, String nombre, int cantidad) {
        this.sku = sku;
        this.nombre = nombre;
        this.cantidad = cantidad;
    }

    public String getSku() {
        return sku;
    }

    public String getNombre() {
        return nombre;
    }

    public int getCantidad() {
        return cantidad;
    }
}
