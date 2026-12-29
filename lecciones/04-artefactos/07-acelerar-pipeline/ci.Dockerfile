FROM python:3.14.11-slim
WORKDIR /workspace
COPY requirements-dev.txt .
RUN python -m pip install --root-user-action=ignore --no-cache-dir \
    --disable-pip-version-check -r requirements-dev.txt
