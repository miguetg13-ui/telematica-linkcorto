"""
Aplicación Web - Proyecto Final Telemática
Servicio de acortador de URLs con estadísticas
Autor: [Tu nombre]
Materia: Telemática - Tercer Semestre
"""

from flask import Flask, render_template, request, redirect, jsonify
import sqlite3
import string
import random
import os
from datetime import datetime

app = Flask(__name__)

# ─────────────────────────────────────────────
# Configuración de base de datos SQLite
# ─────────────────────────────────────────────
DB_PATH = os.environ.get("DB_PATH", "/data/urls.db")

def get_db():
    """Crea o conecta a la base de datos SQLite."""
    os.makedirs(os.path.dirname(DB_PATH), exist_ok=True)
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    return conn

def init_db():
    """Inicializa las tablas si no existen."""
    conn = get_db()
    conn.execute("""
        CREATE TABLE IF NOT EXISTS urls (
            id        INTEGER PRIMARY KEY AUTOINCREMENT,
            code      TEXT UNIQUE NOT NULL,
            original  TEXT NOT NULL,
            clicks    INTEGER DEFAULT 0,
            created   TEXT NOT NULL
        )
    """)
    conn.commit()
    conn.close()

# ─────────────────────────────────────────────
# Utilidades
# ─────────────────────────────────────────────
def generate_code(length=6):
    """Genera un código aleatorio único de 6 caracteres."""
    chars = string.ascii_letters + string.digits
    return "".join(random.choices(chars, k=length))

# ─────────────────────────────────────────────
# Rutas de la aplicación
# ─────────────────────────────────────────────

@app.route("/")
def index():
    """Página principal con formulario y listado de URLs."""
    conn = get_db()
    urls = conn.execute(
        "SELECT * FROM urls ORDER BY id DESC LIMIT 20"
    ).fetchall()
    conn.close()
    return render_template("index.html", urls=urls)


@app.route("/shorten", methods=["POST"])
def shorten():
    """Recibe una URL larga y devuelve una URL corta."""
    original = request.form.get("url", "").strip()

    # Validación básica
    if not original.startswith(("http://", "https://")):
        original = "https://" + original

    code = generate_code()
    created = datetime.now().strftime("%Y-%m-%d %H:%M")

    conn = get_db()
    # Reintenta si hay colisión de código
    while True:
        try:
            conn.execute(
                "INSERT INTO urls (code, original, created) VALUES (?, ?, ?)",
                (code, original, created)
            )
            conn.commit()
            break
        except sqlite3.IntegrityError:
            code = generate_code()
    conn.close()

    return redirect("/")


@app.route("/<code>")
def redirect_url(code):
    """Redirige al usuario a la URL original y cuenta el clic."""
    conn = get_db()
    row = conn.execute("SELECT * FROM urls WHERE code = ?", (code,)).fetchone()

    if row is None:
        conn.close()
        return render_template("404.html"), 404

    # Incrementa el contador de clics
    conn.execute("UPDATE urls SET clicks = clicks + 1 WHERE code = ?", (code,))
    conn.commit()
    conn.close()

    return redirect(row["original"])


@app.route("/api/stats")
def api_stats():
    """Endpoint JSON con estadísticas generales del servicio."""
    conn = get_db()
    total_urls   = conn.execute("SELECT COUNT(*) FROM urls").fetchone()[0]
    total_clicks = conn.execute("SELECT SUM(clicks) FROM urls").fetchone()[0] or 0
    top_urls     = conn.execute(
        "SELECT code, original, clicks FROM urls ORDER BY clicks DESC LIMIT 5"
    ).fetchall()
    conn.close()

    return jsonify({
        "total_urls":   total_urls,
        "total_clicks": total_clicks,
        "top_urls": [dict(u) for u in top_urls]
    })


@app.route("/health")
def health():
    """Endpoint de salud para el load balancer / monitoreo."""
    return jsonify({"status": "ok", "timestamp": datetime.now().isoformat()})


# ─────────────────────────────────────────────
# Punto de entrada
# ─────────────────────────────────────────────
if __name__ == "__main__":
    init_db()
    app.run(host="0.0.0.0", port=5000, debug=False)
