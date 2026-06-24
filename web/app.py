"""
app.py
------
Backend Flask que conecta con la base de datos Oracle del proyecto Netflix
y expone tanto la pagina web (HTML) como una API JSON que la pagina consume
con JavaScript (fetch) para mostrar el catalogo, el historial y los clientes.

Requisitos (ver requirements.txt):
    pip install flask oracledb python-dotenv

Variables de entorno esperadas (archivo .env, ver .env.example):
    DB_USER, DB_PASSWORD, DB_DSN  (ej: localhost:1521/XEPDB1 o tu servicio de Oracle Cloud)
"""

import os
from flask import Flask, jsonify, render_template, request
import oracledb
from dotenv import load_dotenv

load_dotenv()

app = Flask(__name__)

DB_USER = os.getenv("DB_USER")
DB_PASSWORD = os.getenv("DB_PASSWORD")
DB_DSN = os.getenv("DB_DSN")


def get_connection():
    """Abre una conexion nueva a Oracle. Se cierra siempre con 'with'."""
    return oracledb.connect(user=DB_USER, password=DB_PASSWORD, dsn=DB_DSN)


def query(sql, params=None):
    """Ejecuta un SELECT y devuelve una lista de diccionarios (clave = columna)."""
    with get_connection() as conn:
        cursor = conn.cursor()
        cursor.execute(sql, params or {})
        columns = [col[0].lower() for col in cursor.description]
        rows = cursor.fetchall()
        return [dict(zip(columns, row)) for row in rows]


# ---------------------------------------------------------------------------
# RUTAS DE PAGINAS (HTML)
# ---------------------------------------------------------------------------

@app.route("/")
def home():
    return render_template("index.html")


@app.route("/informe")
def informe():
    return render_template("informe.html")


@app.route("/diagrama")
def diagrama():
    return render_template("diagrama.html")


@app.route("/cliente/<int:id_cliente>")
def perfil_cliente(id_cliente):
    return render_template("perfil.html", id_cliente=id_cliente)


# ---------------------------------------------------------------------------
# API JSON (consumida por el JavaScript de las paginas)
# ---------------------------------------------------------------------------

@app.route("/api/catalogo")
def api_catalogo():
    """Devuelve todo el catalogo de contenido con sus categorias (vw_catalogo)."""
    data = query("SELECT * FROM vw_catalogo ORDER BY id_contenido")
    return jsonify(data)


@app.route("/api/categorias")
def api_categorias():
    data = query("SELECT * FROM CATEGORIA ORDER BY nombre_categoria")
    return jsonify(data)


@app.route("/api/clientes")
def api_clientes():
    data = query("""
        SELECT id_cliente, nombres, apellidos, correo, estado_cuenta
        FROM CLIENTE
        ORDER BY id_cliente
    """)
    return jsonify(data)


@app.route("/api/cliente/<int:id_cliente>/suscripcion")
def api_cliente_suscripcion(id_cliente):
    data = query(
        "SELECT * FROM vw_cliente_suscripcion WHERE id_cliente = :id",
        {"id": id_cliente},
    )
    return jsonify(data)


@app.route("/api/cliente/<int:id_cliente>/historial")
def api_cliente_historial(id_cliente):
    data = query(
        "SELECT * FROM vw_historial_cliente WHERE id_cliente = :id ORDER BY fecha_visualizacion DESC",
        {"id": id_cliente},
    )
    return jsonify(data)


@app.route("/api/cliente/<int:id_cliente>/dispositivos")
def api_cliente_dispositivos(id_cliente):
    data = query(
        "SELECT * FROM DISPOSITIVO WHERE id_cliente = :id",
        {"id": id_cliente},
    )
    return jsonify(data)


@app.route("/api/planes")
def api_planes():
    data = query("SELECT * FROM PLAN ORDER BY precio")
    return jsonify(data)


@app.route("/api/ranking")
def api_ranking():
    """Contenido mas visto: util para una fila 'Tendencias' en el home."""
    data = query("""
        SELECT co.id_contenido, co.titulo, COUNT(*) AS veces_visto
        FROM HISTORIAL h
        JOIN CONTENIDO co ON co.id_contenido = h.id_contenido
        GROUP BY co.id_contenido, co.titulo
        ORDER BY veces_visto DESC
    """)
    return jsonify(data)


if __name__ == "__main__":
    app.run(debug=True, port=5000)
