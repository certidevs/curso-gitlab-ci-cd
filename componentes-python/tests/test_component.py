from pathlib import Path


def test_component_template_exists():
    assert Path("templates/pruebas.yml").is_file()


def test_project_readme_exists():
    assert Path("README.md").is_file()


def test_component_declares_its_version():
    template = Path("templates/pruebas.yml").read_text()
    assert "component:" in template
