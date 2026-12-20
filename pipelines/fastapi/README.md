# API de existencias con FastAPI

Incluye SQLAlchemy asíncrono, migración Alembic, OpenAPI y pruebas contra PostgreSQL.
Arranca PostgreSQL, configura `DATABASE_URL` si no usas `localhost` y ejecuta `uv sync --locked --all-groups`.
Aplica el esquema con `uv run alembic upgrade head` y arranca la API con `uv run uvicorn app.main:app --reload`.
Las pruebas usan esa base ya migrada: `uv run pytest tests/`.
