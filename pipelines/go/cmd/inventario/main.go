package main

import (
	"encoding/json"
	"fmt"
	"os"

	"example.com/brujula/inventario/inventario"
)

func main() {
	almacen := inventario.Nuevo()
	if _, err := almacen.Agregar("chaqueta-01", "Chaqueta ligera"); err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
	if err := json.NewEncoder(os.Stdout).Encode(almacen.Listar()); err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}
}
