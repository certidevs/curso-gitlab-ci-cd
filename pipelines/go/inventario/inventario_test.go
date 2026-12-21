package inventario

import (
	"errors"
	"testing"
)

func TestAgregaExistenciaYNormalizaSKU(t *testing.T) {
	almacen := Nuevo()
	item, err := almacen.Agregar(" chaqueta-01 ", "Chaqueta ligera")
	if err != nil {
		t.Fatalf("Agregar devolvió error: %v", err)
	}
	if item.SKU != "CHAQUETA-01" || item.Nombre != "Chaqueta ligera" {
		t.Fatalf("existencia inesperada: %#v", item)
	}
	if got := len(almacen.Listar()); got != 1 {
		t.Fatalf("Listar devolvió %d elementos; se esperaba 1", got)
	}
}

func TestRechazaSkuDuplicado(t *testing.T) {
	almacen := Nuevo()
	if _, err := almacen.Agregar("cable-01", "Cable de montaña"); err != nil {
		t.Fatal(err)
	}
	if _, err := almacen.Agregar("CABLE-01", "Cable duplicado"); !errors.Is(err, ErrExistenciaDuplicada) {
		t.Fatalf("se esperaba ErrExistenciaDuplicada; se obtuvo %v", err)
	}
	if got := len(almacen.Listar()); got != 1 {
		t.Fatalf("el duplicado cambió el inventario: %d elementos", got)
	}
}

func TestRechazaCamposVacios(t *testing.T) {
	_, err := Nuevo().Agregar(" ", "Producto")
	if !errors.Is(err, ErrDatosObligatorios) {
		t.Fatalf("se esperaba ErrDatosObligatorios; se obtuvo %v", err)
	}
}
