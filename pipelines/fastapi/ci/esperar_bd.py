import os
import socket
import time

from sqlalchemy.engine import make_url

url = make_url(os.environ["DATABASE_URL"])
host = url.host or "localhost"
port = url.port or 5432
limite = time.monotonic() + 60

while time.monotonic() < limite:
    try:
        with socket.create_connection((host, port), timeout=2):
            print(f"PostgreSQL responde en {host}:{port}")
            break
    except OSError:
        time.sleep(1)
else:
    raise SystemExit(f"PostgreSQL no responde en {host}:{port}")
