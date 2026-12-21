import os

from flask import Flask, render_template

from catalogo.productos import cargar_todos

VERSION = os.environ.get("VERSION", "local")
ENTORNO = os.environ.get("ENTORNO", "local")

app = Flask(__name__)


@app.get("/")
def portada():
    return render_template("portada.html", productos=cargar_todos(), version=VERSION, entorno=ENTORNO)


@app.get("/salud")
def salud():
    return {"estado": "ok", "version": VERSION, "entorno": ENTORNO}
