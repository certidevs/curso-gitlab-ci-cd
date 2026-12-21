package inventario

import (
	"errors"
	"sort"
	"strings"
)

var ErrExistenciaDuplicada = errors.New("el SKU ya existe")
var ErrDatosObligatorios = errors.New("el SKU y el nombre son obligatorios")

type Existencia struct {
	SKU    string `json:"sku"`
	Nombre string `json:"nombre"`
}

type Inventario struct {
	existencias map[string]Existencia
}

func Nuevo() *Inventario {
	return &Inventario{existencias: make(map[string]Existencia)}
}

func (i *Inventario) Agregar(sku, nombre string) (Existencia, error) {
	clave := strings.ToUpper(strings.TrimSpace(sku))
	etiqueta := strings.TrimSpace(nombre)
	if clave == "" || etiqueta == "" {
		return Existencia{}, ErrDatosObligatorios
	}
	if _, existe := i.existencias[clave]; existe {
		return Existencia{}, ErrExistenciaDuplicada
	}
	item := Existencia{SKU: clave, Nombre: etiqueta}
	i.existencias[clave] = item
	return item, nil
}

func (i *Inventario) Listar() []Existencia {
	resultado := make([]Existencia, 0, len(i.existencias))
	for _, item := range i.existencias {
		resultado = append(resultado, item)
	}
	sort.Slice(resultado, func(a, b int) bool { return resultado[a].SKU < resultado[b].SKU })
	return resultado
}
