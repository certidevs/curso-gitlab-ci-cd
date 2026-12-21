from pathlib import Path

print("default:\n  image: python:3.14-slim\n")
for requisitos in sorted(Path().glob("*/requirements-dev.txt")):
    carpeta = requisitos.parent.name
    print(f"pruebas-{carpeta}:")
    print("  script:")
    print(f"    - cd {carpeta}")
    print("    - pip install --disable-pip-version-check --quiet -r requirements-dev.txt")
    print("    - python -m pytest")
    print()
