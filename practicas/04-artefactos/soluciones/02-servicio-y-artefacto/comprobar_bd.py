import os
import psycopg

url = os.environ["DATABASE_URL"]
with psycopg.connect(url) as conn:
    with conn.cursor() as cur:
        cur.execute("CREATE TABLE IF NOT EXISTS productos (id SERIAL PRIMARY KEY, nombre TEXT NOT NULL)")
        cur.execute("TRUNCATE productos")
        cur.executemany(
            "INSERT INTO productos (nombre) VALUES (%s)",
            [("Mochila",), ("Cantimplora",), ("Brújula",)],
        )
        cur.execute("SELECT COUNT(*) FROM productos")
        total = cur.fetchone()[0]
    conn.commit()

with open("informe-bd.txt", "w", encoding="utf-8") as f:
    f.write(f"productos={total}\n")

print(f"Comprobado en PostgreSQL: productos={total}")
