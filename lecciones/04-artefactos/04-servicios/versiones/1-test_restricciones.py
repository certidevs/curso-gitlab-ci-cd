from catalogo import existencias


def test_unidades_negativas():
    with existencias.conectar() as conexion:
        existencias.guardar(conexion, "BOT-020", -1)
