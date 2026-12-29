from pathlib import Path


def test_la_plantilla_existe():
    assert Path("templates/pruebas.yml").is_file()


def test_el_readme_existe():
    assert Path("README.md").is_file()


def test_la_plantilla_tiene_descripcion():
    assert "description:" in Path("templates/pruebas.yml").read_text()
