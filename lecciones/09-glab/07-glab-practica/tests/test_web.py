from catalogo.web import app


def test_portada_muestra_el_precio_rebajado():
    html = app.test_client().get("/").text
    assert "Botas Aneto" in html
    assert "127.42" in html


def test_salud():
    respuesta = app.test_client().get("/salud")
    assert respuesta.status_code == 200
    assert respuesta.json["estado"] == "ok"
