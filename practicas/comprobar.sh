#!/usr/bin/env bash
# Comprueba una práctica del curso de GitLab CI/CD contra un GitLab real.
# Solo necesita bash, git y Docker. Python corre dentro de python:3.14-slim.
#
# Uso:
#   export GITLAB_TOKEN="..."
#   ./practicas/comprobar.sh 03-control/01-solo-lo-que-cambia [ruta-alternativa]
set -euo pipefail

if [ "${1:-}" = "" ] || [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ]; then
  echo "Uso: GITLAB_TOKEN=... $0 <NN-modulo/NN-practica> [ruta-carpeta]"
  echo "Ejemplo: $0 01-fundamentos/01-pipeline-roto"
  echo ""
  echo "Variables opcionales:"
  echo "  GITLAB_URL             (por defecto: http://gitlab.localtest.me:8929)"
  echo "  GITLAB_GRUPO           (por defecto: practicas)"
  echo "  GITLAB_CONSERVAR=1     conserva el proyecto al terminar"
  echo "  GITLAB_ESPERA=300      segundos de espera por cada pipeline"
  echo "  GITLAB_DOCKER_NETWORK  red Docker para llegar al GitLab local"
  exit 1
fi

PRACTICA="${1%/}"
RAIZ="$(cd "$(dirname "$0")" && pwd)"
DIR_CARPETA="${2:-$RAIZ/$PRACTICA}"

if [ ! -d "$DIR_CARPETA" ]; then
  echo "ERROR: no existe la carpeta '$DIR_CARPETA'." >&2
  exit 2
fi

if [ -z "${GITLAB_TOKEN:-}" ]; then
  echo "ERROR: define la variable de entorno GITLAB_TOKEN antes de ejecutar este script." >&2
  echo "Puedes crear un token personal con alcance 'api' en User Settings > Access Tokens." >&2
  exit 2
fi

for cmd in git docker; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "ERROR: falta '$cmd'. Instala las herramientas del curso antes de continuar." >&2
    exit 2
  fi
done

GITLAB_URL="${GITLAB_URL:-http://gitlab.localtest.me:8929}"
GITLAB_GRUPO="${GITLAB_GRUPO:-practicas}"
GITLAB_CONSERVAR="${GITLAB_CONSERVAR:-0}"
GITLAB_ESPERA="${GITLAB_ESPERA:-300}"
IMAGEN_PYTHON="python:3.14-slim"

TMPDIR_WORK="$(mktemp -d)"
cleanup() {
  rm -rf "$TMPDIR_WORK"
}
trap cleanup EXIT

# Prepara la red Docker para alcanzar GitLab local sin pedir nada extra al alumno.
DOCKER_NET_ARGS=()
if [ -n "${GITLAB_DOCKER_NETWORK:-}" ]; then
  DOCKER_NET_ARGS=(--network "$GITLAB_DOCKER_NETWORK")
elif [[ "$GITLAB_URL" == *"gitlab.localtest.me"* ]] && docker network inspect gitlab-lab >/dev/null 2>&1; then
  DOCKER_NET_ARGS=(--network gitlab-lab)
fi

cat >"$TMPDIR_WORK/check.py" <<'PYEOF'
import base64
import json
import os
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

PRACTICA = os.environ["PRACTICA"]
URL = os.environ["GITLAB_URL"].rstrip("/")
TOKEN = os.environ["GITLAB_TOKEN"]
GRUPO = os.environ["GITLAB_GRUPO"].strip("/")
CONSERVAR = os.environ.get("GITLAB_CONSERVAR", "0") == "1"
ESPERA = int(os.environ.get("GITLAB_ESPERA", "300"))
CARPETA = Path("/practica")

ACABADO = {"success", "failed", "canceled", "skipped", "manual"}
IGNORAR_PARTES = {".git", "__pycache__", ".pytest_cache", "node_modules", ".venv"}
IGNORAR_NOMBRES = {".DS_Store"}


class Fallo(Exception):
    def __init__(self, esperado: str, encontrado: str, leccion: str):
        super().__init__(encontrado)
        self.esperado = esperado
        self.encontrado = encontrado
        self.leccion = leccion


def api(metodo: str, ruta: str, datos=None, fallo: bool = True):
    cab = {"PRIVATE-TOKEN": TOKEN, "Content-Type": "application/json"}
    cuerpo = json.dumps(datos).encode("utf-8") if datos is not None else None
    req = urllib.request.Request(f"{URL}/api/v4{ruta}", data=cuerpo, headers=cab, method=metodo)
    for intento in range(4):
        try:
            with urllib.request.urlopen(req, timeout=60) as r:
                raw = r.read()
                if not raw:
                    return {}
                try:
                    return json.loads(raw.decode("utf-8"))
                except ValueError:
                    return raw.decode("utf-8", errors="replace")
        except urllib.error.HTTPError as e:
            if e.code in (500, 502, 503) and intento < 3:
                time.sleep(4)
                continue
            if not fallo:
                return None
            detalle = e.read().decode("utf-8", errors="replace")[:400]
            raise RuntimeError(f"Error de GitLab ({metodo} {ruta}): HTTP {e.code} {detalle}") from None
        except urllib.error.URLError as e:
            if intento == 3:
                raise RuntimeError(f"No puedo conectar con {URL}: {e.reason}") from None
            time.sleep(4)


def api_raw(ruta: str, fallo: bool = True):
    cab = {"PRIVATE-TOKEN": TOKEN}
    req = urllib.request.Request(f"{URL}/api/v4{ruta}", headers=cab, method="GET")
    try:
        with urllib.request.urlopen(req, timeout=60) as r:
            return r.read()
    except urllib.error.HTTPError as e:
        if not fallo:
            return None
        raise RuntimeError(f"Error de GitLab (GET {ruta}): HTTP {e.code}") from None


def asegurar_grupo(ruta_grupo: str) -> int:
    cod = urllib.parse.quote(ruta_grupo, safe="")
    g = api("GET", f"/groups/{cod}", fallo=False)
    if g:
        return g["id"]
    padre, _, nombre = ruta_grupo.rpartition("/")
    payload = {"name": nombre, "path": nombre, "visibility": "private"}
    if padre:
        payload["parent_id"] = asegurar_grupo(padre)
    return api("POST", "/groups", payload)["id"]


def borrar_proyecto(ruta: str) -> None:
    cod = urllib.parse.quote(ruta, safe="")
    p = api("GET", f"/projects/{cod}", fallo=False)
    if not p:
        return
    for reg in api("GET", f"/projects/{p['id']}/registry/repositories", fallo=False) or []:
        base = f"/projects/{p['id']}/registry/repositories/{reg['id']}/tags"
        for tag in api("GET", f"{base}?per_page=100", fallo=False) or []:
            api("DELETE", f"{base}/{urllib.parse.quote(tag['name'], safe='')}", fallo=False)
    api("DELETE", f"/projects/{p['id']}", fallo=False)
    q = api("GET", f"/projects/{p['id']}", fallo=False)
    if q:
        api(
            "DELETE",
            f"/projects/{p['id']}?permanently_remove=true&full_path={urllib.parse.quote(q['path_with_namespace'], safe='')}",
            fallo=False,
        )
    fin = time.time() + 90
    while time.time() < fin and api("GET", f"/projects/{cod}", fallo=False):
        time.sleep(2)


def crear_proyecto(slug: str, variables: dict | None = None) -> tuple[str, str]:
    ruta = f"{GRUPO}/{slug}"
    borrar_proyecto(ruta)
    gid = asegurar_grupo(GRUPO)
    p = api(
        "POST",
        "/projects",
        {
            "name": slug,
            "path": slug,
            "namespace_id": gid,
            "visibility": "private",
            "initialize_with_readme": False,
            "default_branch": "main",
            "auto_devops_enabled": False,
            "only_allow_merge_if_pipeline_succeeds": False,
        },
    )
    pid = str(p["id"])
    for k, v in (variables or {}).items():
        if isinstance(v, dict):
            payload = {"key": k, **v}
        else:
            payload = {"key": k, "value": str(v)}
        api("POST", f"/projects/{pid}/variables", payload)
    return pid, ruta


def leer_ficheros(carpeta: Path, excluir_readme: bool = True) -> dict[str, bytes]:
    ficheros = {}
    for f in sorted(carpeta.rglob("*")):
        if not f.is_file():
            continue
        rel = f.relative_to(carpeta)
        if any(part in IGNORAR_PARTES for part in rel.parts):
            continue
        if f.name in IGNORAR_NOMBRES:
            continue
        if excluir_readme and str(rel) == "README.md":
            continue
        ficheros[rel.as_posix()] = f.read_bytes()
    return ficheros


def subir_commit(pid: str, rama: str, mensaje: str, ficheros: dict[str, bytes], crear_rama_desde: str | None = None, sin_pipeline: bool = False) -> str:
    acciones = []
    ref_consulta = crear_rama_desde or rama
    for ruta, contenido in ficheros.items():
        cod = urllib.parse.quote(ruta, safe="")
        existe = api("GET", f"/projects/{pid}/repository/files/{cod}?ref={urllib.parse.quote(ref_consulta, safe='')}", fallo=False)
        accion = "update" if existe else "create"
        acciones.append(
            {
                "action": accion,
                "file_path": ruta,
                "content": base64.b64encode(contenido).decode("ascii"),
                "encoding": "base64",
            }
        )
    if sin_pipeline:
        mensaje = f"{mensaje}\n\n[skip ci]"
    payload = {"branch": rama, "commit_message": mensaje, "actions": acciones}
    if crear_rama_desde:
        payload["start_branch"] = crear_rama_desde
    return api("POST", f"/projects/{pid}/repository/commits", payload)["id"]


def trabajos_sin_runner(pid: str, pipeline_id: int) -> list[str]:
    """Trabajos en espera cuyas etiquetas no tiene ningún runner disponible para el proyecto."""
    nombres = []
    for trabajo in api("GET", f"/projects/{pid}/pipelines/{pipeline_id}/jobs?per_page=100", fallo=False) or []:
        etiquetas = trabajo.get("tag_list") or []
        if trabajo["status"] != "pending" or not etiquetas:
            continue
        consulta = urllib.parse.urlencode({"tag_list": ",".join(etiquetas)})
        if api("GET", f"/projects/{pid}/runners?{consulta}", fallo=False) == []:
            nombres.append(trabajo["name"])
    return nombres


def esperar_pipeline(pid: str, sha: str | None = None, pipeline_id: int | None = None, tope: int = ESPERA, aceptar_sin_pipeline: bool = False) -> dict | None:
    fin = time.time() + tope
    inicio = time.time()
    ultimo = None
    while time.time() < fin:
        if pipeline_id is not None:
            p = api("GET", f"/projects/{pid}/pipelines/{pipeline_id}", fallo=False)
        else:
            ps = api("GET", f"/projects/{pid}/pipelines?sha={sha}&per_page=10", fallo=False) or []
            p = ps[0] if ps else None
        if p:
            ultimo = p
            estado = p["status"]
            if estado in ACABADO:
                return p
            # Si ningún runner tiene las etiquetas que pide un trabajo, no va a arrancar nunca: avisar ya.
            if estado == "pending" and time.time() - inicio > 10:
                sin_runner = trabajos_sin_runner(pid, p["id"])
                if sin_runner:
                    return {**p, "_pending_jobs": sin_runner}
        elif aceptar_sin_pipeline and time.time() - inicio > 15:
            return None
        elif time.time() - inicio > 60:
            return None
        time.sleep(3)
    return ultimo


def listar_trabajos(pid: str, pipeline_id: int) -> list[dict]:
    return api("GET", f"/projects/{pid}/pipelines/{pipeline_id}/jobs?per_page=100") or []


def por_nombre(trabajos: list[dict]) -> dict[str, dict]:
    return {t["name"]: t for t in trabajos}


def registro(pid: str, job_id: int) -> str:
    raw = api_raw(f"/projects/{pid}/jobs/{job_id}/trace", fallo=False) or b""
    texto = raw.decode("utf-8", errors="replace")
    return re.sub(r"\x1b\[[0-9;]*[a-zA-Z]", "", texto)


def lint_proyecto(pid: str) -> dict:
    return api("GET", f"/projects/{pid}/ci/lint?include_merged_yaml=true", fallo=False) or {}


def resumen_trabajos(trabajos: list[dict]) -> str:
    if not trabajos:
        return "ningún trabajo"
    return ", ".join(f"{t['name']}={t['status']}" for t in sorted(trabajos, key=lambda x: x["name"]))


def comprobar_01_pipeline_roto(pid: str, ruta: str):
    ficheros = leer_ficheros(CARPETA)
    sha = subir_commit(pid, "main", "Subida de la práctica", ficheros)
    lint = lint_proyecto(pid)
    if not lint.get("valid", False):
        errs = "; ".join(lint.get("errors", [])) or "configuración inválida"
        raise Fallo(
            "Un `.gitlab-ci.yml` válido con las etapas y trabajos corregidos.",
            f"GitLab ha rechazado la configuración: {errs}",
            "El fichero de configuración del pipeline y Depurar un pipeline",
        )
    p = esperar_pipeline(pid, sha=sha)
    if not p:
        raise Fallo("Un pipeline ejecutado en `main`.", "No se ha creado ningún pipeline.", "Tu primer pipeline completo")
    trabajos = por_nombre(listar_trabajos(pid, p["id"]))
    necesarios = ("formato", "pruebas", "empaquetar")
    for nombre in necesarios:
        if nombre not in trabajos:
            raise Fallo(
                f"Los trabajos {', '.join(necesarios)} en el pipeline.",
                f"Falta el trabajo `{nombre}`. Han salido: {resumen_trabajos(list(trabajos.values()))}.",
                "Etapas y trabajos",
            )
    if p["status"] != "success":
        mal = [f"{n}={trabajos[n]['status']}" for n in necesarios if trabajos[n]["status"] != "success"]
        raise Fallo(
            "Todos los trabajos en `success`.",
            f"El pipeline ha terminado en `{p['status']}` ({', '.join(mal)}).",
            "Depurar un pipeline que falla o que no arranca",
        )
    traza = registro(pid, trabajos["empaquetar"]["id"])
    if "dist/notas.tar.gz" not in traza and "notas.tar.gz" not in traza:
        raise Fallo(
            "Que `empaquetar` genere y compruebe `dist/notas.tar.gz`.",
            "El registro de `empaquetar` no muestra `notas.tar.gz`.",
            "Etapas y trabajos",
        )
    art = api_raw(f"/projects/{pid}/jobs/{trabajos['empaquetar']['id']}/artifacts/dist/notas.tar.gz", fallo=False)
    if not art:
        raise Fallo(
            "El artefacto `dist/notas.tar.gz` disponible tras `empaquetar`.",
            "No se encuentra el artefacto `dist/notas.tar.gz` en GitLab.",
            "Etapas y trabajos (y un trabajo no hereda ficheros de otro sin pasarlos)",
        )
    return "Pipeline en verde con `formato`, `pruebas` y `empaquetar`, y artefacto `dist/notas.tar.gz`."


def comprobar_02_opciones_y_limpieza(pid: str, ruta: str):
    ficheros = leer_ficheros(CARPETA)
    prohibidos = [k for k in ficheros if k.endswith(".tmp") or k.endswith(".env")]
    if prohibidos:
        raise Fallo(
            "Ningún fichero `*.env` ni `*.tmp` en el proyecto.",
            f"Todavía están en la carpeta: {', '.join(sorted(prohibidos))}.",
            "Git para trabajar con pipelines y Conflictos, vuelta atrás y secretos",
        )
    gitignore = ficheros.get(".gitignore", b"").decode("utf-8", errors="replace")
    if "*.tmp" not in gitignore or "*.env" not in gitignore:
        raise Fallo(
            "Que `.gitignore` ignore `*.tmp` y `*.env`.",
            "Falta `*.tmp` o `*.env` en `.gitignore`.",
            "Git para trabajar con pipelines: ramas, commits y cambios pequeños",
        )
    # 1. Subida normal (sin variable de push).
    sha1 = subir_commit(pid, "main", "Primera comprobación", ficheros)
    lint = lint_proyecto(pid)
    if not lint.get("valid", False):
        raise Fallo(
            "Un `.gitlab-ci.yml` válido.",
            f"GitLab ha rechazado la configuración: {'; '.join(lint.get('errors', []))}",
            "Validar la configuración antes de subir",
        )
    p1 = esperar_pipeline(pid, sha=sha1)
    if not p1 or p1["status"] != "success":
        raise Fallo(
            "El pipeline normal en `success`.",
            f"Ha terminado en `{p1['status'] if p1 else 'sin pipeline'}`.",
            "Tu primer pipeline completo",
        )
    # 2. Pipeline con variable pasada como en `-o ci.variable="ETIQUETA=practica"`.
    p2 = api("POST", f"/projects/{pid}/pipeline", {"ref": "main", "variables": [{"key": "ETIQUETA", "value": "practica-ok"}]})
    p2_fin = esperar_pipeline(pid, pipeline_id=p2["id"])
    if not p2_fin or p2_fin["status"] != "success":
        raise Fallo(
            "Que el pipeline con `ETIQUETA=practica-ok` termine en `success`.",
            f"Ha terminado en `{p2_fin['status'] if p2_fin else 'sin resultado'}`.",
            "Lo que Git hace solo con GitLab: opciones de push",
        )
    trabajos = por_nombre(listar_trabajos(pid, p2_fin["id"]))
    if "verificar" not in trabajos:
        raise Fallo(
            "Un trabajo llamado `verificar`.",
            f"Han salido: {resumen_trabajos(list(trabajos.values()))}.",
            "Etapas y trabajos",
        )
    traza = registro(pid, trabajos["verificar"]["id"])
    if "ETIQUETA=practica-ok" not in traza:
        raise Fallo(
            "Que `verificar` imprima `ETIQUETA=practica-ok` cuando recibe la variable.",
            "El registro de `verificar` no muestra `ETIQUETA=practica-ok`.",
            "Lo que Git hace solo con GitLab: opciones de push (`-o ci.variable`)",
        )
    return "Sin `*.env` ni `*.tmp`, `.gitignore` limpio y `verificar` lee la variable de push `ETIQUETA`."


def comprobar_03_solo_lo_que_cambia(pid: str, ruta: str):
    ficheros = leer_ficheros(CARPETA)
    subir_commit(pid, "main", "Base del monorepo", ficheros, sin_pipeline=True)
    lint = lint_proyecto(pid)
    if not lint.get("valid", False):
        raise Fallo(
            "Un `.gitlab-ci.yml` válido.",
            f"GitLab ha rechazado la configuración: {'; '.join(lint.get('errors', []))}",
            "Reglas de ejecución",
        )
    # Caso A: MR que solo toca docs/
    doc_actual = ficheros.get("docs/guia.md", b"# Guia\n").decode("utf-8", errors="replace")
    subir_commit(pid, "docs/cambio-texto", "Actualiza guía", {"docs/guia.md": (doc_actual + "\nCambio de prueba.\n").encode()}, crear_rama_desde="main")
    mr_docs = api("POST", f"/projects/{pid}/merge_requests", {"source_branch": "docs/cambio-texto", "target_branch": "main", "title": "Cambio solo en docs"})
    ps_mr_docs = []
    for _ in range(10):
        ps_mr_docs = api("GET", f"/projects/{pid}/pipelines?sha={mr_docs['sha']}&source=merge_request_event&per_page=5", fallo=False) or []
        if ps_mr_docs:
            break
        time.sleep(2)
    p_docs = esperar_pipeline(pid, pipeline_id=ps_mr_docs[0]["id"]) if ps_mr_docs else esperar_pipeline(pid, sha=mr_docs["sha"])
    if not p_docs:
        raise Fallo(
            "Un pipeline de merge request al tocar solo `docs/`.",
            "No se ha creado pipeline para la merge request de documentación.",
            "Pipelines de merge request y programados",
        )
    # El pipeline de rama y el de merge request no deben convivir. No se cuentan los de merge request:
    # si la abres justo después de subir el commit, GitLab puede crear dos.
    ps_docs = api("GET", f"/projects/{pid}/pipelines?sha={mr_docs['sha']}&per_page=10") or []
    t_docs = por_nombre(listar_trabajos(pid, p_docs["id"]))
    if "pruebas-api" in t_docs:
        raise Fallo(
            "Que `pruebas-api` NO se ejecute cuando solo cambia `docs/guia.md`.",
            f"Ha salido `pruebas-api` en la MR de documentación ({resumen_trabajos(list(t_docs.values()))}).",
            "Reglas de ejecución (`rules: changes:`)",
        )
    if "revisar-docs" not in t_docs or t_docs["revisar-docs"]["status"] != "success":
        raise Fallo(
            "Que `revisar-docs` pase en `success` al cambiar `docs/guia.md`.",
            f"Trabajos de la MR de docs: {resumen_trabajos(list(t_docs.values()))}.",
            "Reglas de ejecución (`rules: changes:`)",
        )
    # Caso B: MR que toca api/
    api_actual = ficheros.get("api/calculo.py", b"").decode("utf-8", errors="replace")
    subir_commit(pid, "feat/cambio-api", "Toca cálculo", {"api/calculo.py": (api_actual + "\n# ajuste\n").encode()}, crear_rama_desde="main")
    mr_api = api("POST", f"/projects/{pid}/merge_requests", {"source_branch": "feat/cambio-api", "target_branch": "main", "title": "Cambio en api"})
    ps_mr_api = []
    for _ in range(10):
        ps_mr_api = api("GET", f"/projects/{pid}/pipelines?sha={mr_api['sha']}&source=merge_request_event&per_page=5", fallo=False) or []
        if ps_mr_api:
            break
        time.sleep(2)
    p_api = esperar_pipeline(pid, pipeline_id=ps_mr_api[0]["id"]) if ps_mr_api else esperar_pipeline(pid, sha=mr_api["sha"])
    if not p_api:
        raise Fallo(
            "Un pipeline de merge request al tocar `api/`.",
            "No se ha creado pipeline para la merge request de `api/`.",
            "Pipelines de merge request y programados",
        )
    t_api = por_nombre(listar_trabajos(pid, p_api["id"]))
    if "pruebas-api" not in t_api or t_api["pruebas-api"]["status"] != "success":
        raise Fallo(
            "Que `pruebas-api` se ejecute y pase cuando cambia `api/calculo.py`.",
            f"Trabajos de la MR de api: {resumen_trabajos(list(t_api.values()))}.",
            "Reglas de ejecución (`rules: changes:`)",
        )
    origenes = sorted(p.get("source", "") for p in ps_docs)
    if set(origenes) != {"merge_request_event"}:
        raise Fallo(
            "Que el commit de la merge request solo lance pipelines con origen `merge_request_event`, gracias a `workflow: rules`.",
            f"El mismo commit ha lanzado {len(origenes)} pipelines: {', '.join(origenes) or 'ninguno'}.",
            "Pipelines de merge request y programados (`workflow`)",
        )
    return "MR de `docs/` solo corre `revisar-docs`; MR de `api/` corre `pruebas-api`; ambos como `merge_request_event`."


def comprobar_03_desbloqueo_rapido(pid: str, ruta: str):
    ficheros = leer_ficheros(CARPETA)
    sha_main = subir_commit(pid, "main", "Base", ficheros)
    lint = lint_proyecto(pid)
    if not lint.get("valid", False):
        raise Fallo(
            "Un `.gitlab-ci.yml` válido.",
            f"GitLab ha rechazado la configuración: {'; '.join(lint.get('errors', []))}",
            "Dependencias entre trabajos",
        )
    # Rama de desarrollo: publicar NO debe aparecer.
    sha_feat = subir_commit(pid, "feature/ajuste", "Cambio en rama", {"README-app.txt": b"ajuste\n"}, crear_rama_desde="main")
    p_feat = esperar_pipeline(pid, sha=sha_feat)
    if not p_feat:
        raise Fallo("Un pipeline en `feature/ajuste`.", "No se ha creado pipeline.", "Reglas de ejecución")
    t_feat = por_nombre(listar_trabajos(pid, p_feat["id"]))
    if "publicar" in t_feat:
        raise Fallo(
            "Que `publicar` NO exista en ramas distintas de `main`.",
            f"`publicar` se ha creado en `feature/ajuste` ({resumen_trabajos(list(t_feat.values()))}).",
            "Reglas de ejecución",
        )
    p_main = esperar_pipeline(pid, sha=sha_main)
    if not p_main:
        raise Fallo("Un pipeline en `main`.", "No se ha creado pipeline en `main`.", "Dependencias entre trabajos")
    t_main = por_nombre(listar_trabajos(pid, p_main["id"]))
    for nombre in ("compilar", "estilo-lento", "empaquetar", "publicar"):
        if nombre not in t_main:
            raise Fallo(
                f"El trabajo `{nombre}` en `main`.",
                f"Falta `{nombre}`. Han salido: {resumen_trabajos(list(t_main.values()))}.",
                "Dependencias entre trabajos",
            )
    if t_main["empaquetar"]["status"] != "success":
        raise Fallo(
            "Que `empaquetar` termine en `success`.",
            f"`empaquetar` está en `{t_main['empaquetar']['status']}`.",
            "Dependencias entre trabajos (`needs`)",
        )
    if t_main["publicar"]["status"] != "manual":
        raise Fallo(
            "Que `publicar` quede esperando en `manual` en `main`.",
            f"`publicar` está en `{t_main['publicar']['status']}`.",
            "Reglas de ejecución (`when: manual`)",
        )
    # Comprobar que empaquetar empezó sin esperar a estilo-lento (usando needs: [compilar]).
    emp = api("GET", f"/projects/{pid}/jobs/{t_main['empaquetar']['id']}")
    est = api("GET", f"/projects/{pid}/jobs/{t_main['estilo-lento']['id']}")
    if emp.get("started_at") and est.get("finished_at"):
        if emp["started_at"] >= est["finished_at"]:
            raise Fallo(
                "Que `empaquetar` arranque en cuanto termina `compilar`, sin esperar a `estilo-lento`.",
                "`empaquetar` empezó después de acabar `estilo-lento`.",
                "Dependencias entre trabajos (`needs: [compilar]`)",
            )
    return "`empaquetar` arranca con `needs` sin esperar a `estilo-lento`; `publicar` es manual en `main` y no sale en ramas."


def comprobar_04_cache_que_no_acierta(pid: str, ruta: str):
    ficheros = leer_ficheros(CARPETA)
    sha1 = subir_commit(pid, "main", "Primer pipeline (calienta caché)", ficheros)
    lint = lint_proyecto(pid)
    if not lint.get("valid", False):
        raise Fallo(
            "Un `.gitlab-ci.yml` válido.",
            f"GitLab ha rechazado la configuración: {'; '.join(lint.get('errors', []))}",
            "Caché de dependencias",
        )
    p1 = esperar_pipeline(pid, sha=sha1)
    if not p1 or p1["status"] != "success":
        raise Fallo(
            "Que el primer pipeline pase en `success`.",
            f"Terminó en `{p1['status'] if p1 else 'sin pipeline'}`.",
            "Caché de dependencias",
        )
    # Segundo pipeline con las mismas dependencias: la caché debe restaurarse.
    p2 = api("POST", f"/projects/{pid}/pipeline", {"ref": "main"})
    p2_fin = esperar_pipeline(pid, pipeline_id=p2["id"])
    if not p2_fin or p2_fin["status"] != "success":
        raise Fallo(
            "Que el segundo pipeline pase en `success`.",
            f"Terminó en `{p2_fin['status'] if p2_fin else 'sin resultado'}`.",
            "Caché de dependencias",
        )
    t2 = por_nombre(listar_trabajos(pid, p2_fin["id"]))
    if "pruebas" not in t2:
        raise Fallo("El trabajo `pruebas`.", f"Han salido: {resumen_trabajos(list(t2.values()))}.", "Informes de pruebas")
    traza = registro(pid, t2["pruebas"]["id"])
    if "Successfully extracted cache" not in traza:
        raise Fallo(
            "Que el segundo pipeline restaure la caché (`Successfully extracted cache`).",
            "No se ha reutilizado ninguna caché en el segundo pipeline.",
            "Caché de dependencias (`PIP_CACHE_DIR` dentro de `$CI_PROJECT_DIR` y `cache:key:files`)",
        )
    rep = api("GET", f"/projects/{pid}/pipelines/{p2_fin['id']}/test_report", fallo=False) or {}
    if (rep.get("total_count") or 0) < 1:
        raise Fallo(
            "Un informe JUnit con al menos 1 prueba en GitLab.",
            f"GitLab muestra `total_count={rep.get('total_count', 0)}` pruebas.",
            "Pruebas, cobertura y calidad dentro de la merge request",
        )
    return f"Caché reutilizada en el segundo pipeline e informe JUnit con {rep['total_count']} pruebas."


def comprobar_04_servicio_y_artefacto(pid: str, ruta: str):
    ficheros = leer_ficheros(CARPETA)
    sha = subir_commit(pid, "main", "Prueba de servicio y artefacto", ficheros)
    lint = lint_proyecto(pid)
    if not lint.get("valid", False):
        raise Fallo(
            "Un `.gitlab-ci.yml` válido.",
            f"GitLab ha rechazado la configuración: {'; '.join(lint.get('errors', []))}",
            "Pruebas de integración con una base de datos de verdad",
        )
    p = esperar_pipeline(pid, sha=sha)
    if not p or p["status"] != "success":
        t = por_nombre(listar_trabajos(pid, p["id"])) if p else {}
        fallo_info = resumen_trabajos(list(t.values())) if t else "sin trabajos"
        raise Fallo(
            "Que `integracion` y `resumen` terminen en `success`.",
            f"Estado: `{p['status'] if p else 'sin pipeline'}` ({fallo_info}).",
            "Pruebas de integración con una base de datos de verdad",
        )
    t = por_nombre(listar_trabajos(pid, p["id"]))
    for nombre in ("integracion", "resumen"):
        if nombre not in t or t[nombre]["status"] != "success":
            raise Fallo(
                f"El trabajo `{nombre}` en `success`.",
                f"Han salido: {resumen_trabajos(list(t.values()))}.",
                "Artefactos e informes",
            )
    traza = registro(pid, t["resumen"]["id"])
    if "productos=3" not in traza:
        raise Fallo(
            "Que `resumen` lea `informe-bd.txt` con `productos=3`.",
            "El registro de `resumen` no contiene `productos=3`.",
            "Artefactos e informes (`artifacts:paths` y `dependencies`)",
        )
    return "Servicio PostgreSQL accesible por alias `bd` y `resumen` recibe `informe-bd.txt` (`productos=3`)."


def comprobar_05_etiquetas_y_limites(pid: str, ruta: str):
    ficheros = leer_ficheros(CARPETA)
    sha = subir_commit(pid, "main", "Ajuste de etiquetas y límites", ficheros)
    lint = lint_proyecto(pid)
    if not lint.get("valid", False):
        raise Fallo(
            "Un `.gitlab-ci.yml` válido.",
            f"GitLab ha rechazado la configuración: {'; '.join(lint.get('errors', []))}",
            "Tipos de ejecutor y cómo se asignan los trabajos",
        )
    p = esperar_pipeline(pid, sha=sha, tope=min(ESPERA, 150))
    if not p:
        raise Fallo("Un pipeline ejecutado.", "No se ha creado pipeline.", "Tipos de ejecutor")
    if p.get("_pending_jobs"):
        raise Fallo(
            "Que ningún trabajo quede colgado en *Pending* esperando un runner.",
            f"Siguen en *Pending*: {', '.join(p['_pending_jobs'])}. Revisa sus `tags`.",
            "Tipos de ejecutor y cómo se asignan los trabajos",
        )
    if p["status"] != "success":
        t = listar_trabajos(pid, p["id"])
        raise Fallo(
            "Pipeline en `success`.",
            f"Terminó en `{p['status']}` ({resumen_trabajos(t)}).",
            "Tipos de ejecutor y cómo se asignan los trabajos",
        )
    t = por_nombre(listar_trabajos(pid, p["id"]))
    if "comprobar-entorno" not in t:
        raise Fallo("El trabajo `comprobar-entorno`.", f"Han salido: {resumen_trabajos(list(t.values()))}.", "Tipos de ejecutor")
    merged = lint.get("merged_yaml", "")
    if "timeout:" not in merged or "retry:" not in merged:
        raise Fallo(
            "Que `comprobar-entorno` defina `timeout:` y `retry:` para controlar fallos y cuelgues.",
            "La configuración compilada no incluye `timeout:` y `retry:`.",
            "Aislamiento, seguridad y escalado de ejecutores",
        )
    traza = registro(pid, t["comprobar-entorno"]["id"])
    if "ENTORNO_LISTO=ok" not in traza:
        raise Fallo(
            "Que `comprobar-entorno` imprima `ENTORNO_LISTO=ok`.",
            "El registro no muestra `ENTORNO_LISTO=ok`.",
            "Tipos de ejecutor",
        )
    return "Sin trabajos colgados en *Pending*, `timeout` y `retry` activos, `comprobar-entorno` en `success`."


def comprobar_06_secreto_en_el_registro(pid: str, ruta: str):
    secreto_prueba = "ClaveDemoBrujula987654"
    api("POST", f"/projects/{pid}/variables", {"key": "TOKEN_API", "value": secreto_prueba, "masked": True, "protected": False})
    ficheros = leer_ficheros(CARPETA)
    subir_commit(pid, "main", "Configurar inputs y ocultar secreto", ficheros, sin_pipeline=True)
    lint = lint_proyecto(pid)
    if not lint.get("valid", False):
        raise Fallo(
            "Un `.gitlab-ci.yml` válido con `spec: inputs:`.",
            f"GitLab ha rechazado la configuración: {'; '.join(lint.get('errors', []))}",
            "Entradas del pipeline (`spec: inputs`)",
        )
    try:
        p = api("POST", f"/projects/{pid}/pipeline", {"ref": "main", "inputs": {"entorno": "pruebas"}})
    except RuntimeError as e:
        raise Fallo(
            "Una entrada `entorno` declarada en `spec: inputs:` con opciones `pruebas` y `produccion`.",
            f"GitLab no pudo lanzar el pipeline con `inputs`: {e}",
            "Entradas del pipeline (`spec: inputs`)",
        ) from None
    p_fin = esperar_pipeline(pid, pipeline_id=p["id"])
    if not p_fin or p_fin["status"] != "success":
        raise Fallo(
            "Pipeline lanzado con `inputs: {entorno: pruebas}` en `success`.",
            f"Terminó en `{p_fin['status'] if p_fin else 'sin pipeline'}`.",
            "Entradas del pipeline",
        )
    t = por_nombre(listar_trabajos(pid, p_fin["id"]))
    if "desplegar-config" not in t:
        raise Fallo("El trabajo `desplegar-config`.", f"Han salido: {resumen_trabajos(list(t.values()))}.", "Variables de CI/CD")
    traza = registro(pid, t["desplegar-config"]["id"])
    if secreto_prueba in traza or "[MASKED]" in traza:
        raise Fallo(
            "Que el trabajo no imprima el valor de `TOKEN_API` (ni siquiera enmascarado con `env` o `echo`).",
            "El registro de `desplegar-config` intenta imprimir el valor de `TOKEN_API`.",
            "Proteger las credenciales de un despliegue",
        )
    if "ENTORNO=pruebas" not in traza:
        raise Fallo(
            "Que `desplegar-config` use la entrada `entorno` (`ENTORNO=pruebas`).",
            "El registro no muestra `ENTORNO=pruebas`.",
            "Entradas del pipeline (`$[[ inputs.entorno ]]`)",
        )
    return "Secreto no volcado en el registro y entrada `entorno=pruebas` aplicada."


def comprobar_07_include_que_pisa(pid: str, ruta: str):
    ficheros = leer_ficheros(CARPETA)
    sha = subir_commit(pid, "main", "Arreglo de include y extends", ficheros)
    lint = lint_proyecto(pid)
    if not lint.get("valid", False):
        raise Fallo(
            "Un `.gitlab-ci.yml` válido.",
            f"GitLab ha rechazado la configuración: {'; '.join(lint.get('errors', []))}",
            "Incluir y extender configuración",
        )
    p = esperar_pipeline(pid, sha=sha)
    if not p or p["status"] != "success":
        raise Fallo(
            "Pipeline en `success`.",
            f"Terminó en `{p['status'] if p else 'sin pipeline'}`.",
            "Incluir y extender configuración",
        )
    t = por_nombre(listar_trabajos(pid, p["id"]))
    for nombre in ("pruebas-precios", "pruebas-pedidos"):
        if nombre not in t or t[nombre]["status"] != "success":
            raise Fallo(
                f"El trabajo `{nombre}` en `success`.",
                f"Han salido: {resumen_trabajos(list(t.values()))}.",
                "Incluir y extender configuración (`extends`)",
            )
        traza = registro(pid, t[nombre]["id"])
        if "BASE_PRECIOS_Y_PEDIDOS_OK" not in traza:
            raise Fallo(
                f"Que `{nombre}` conserve el `before_script` de la plantilla base (`BASE_PRECIOS_Y_PEDIDOS_OK`).",
                f"El registro de `{nombre}` no contiene `BASE_PRECIOS_Y_PEDIDOS_OK`: fue pisado.",
                "Incluir y extender configuración (`!reference` o `extends`)",
            )
    return "`pruebas-precios` y `pruebas-pedidos` heredan correctamente la plantilla incluida."


def comprobar_07_componente_con_entradas(pid: str, ruta: str):
    ficheros = leer_ficheros(CARPETA)
    sha = subir_commit(pid, "main", "Plantilla con inputs", ficheros)
    lint = lint_proyecto(pid)
    if not lint.get("valid", False):
        raise Fallo(
            "Un `.gitlab-ci.yml` válido con `include: ... inputs:`.",
            f"GitLab ha rechazado la configuración: {'; '.join(lint.get('errors', []))}",
            "Crear y publicar un componente",
        )
    p = esperar_pipeline(pid, sha=sha)
    if not p or p["status"] != "success":
        raise Fallo(
            "Pipeline en `success`.",
            f"Terminó en `{p['status'] if p else 'sin pipeline'}`.",
            "Componentes de CI/CD y entradas",
        )
    t = por_nombre(listar_trabajos(pid, p["id"]))
    esperados = {
        "comprobar-api": "SERVICIO=api MODO=estricto",
        "comprobar-web": "SERVICIO=web MODO=basico",
    }
    for nombre, marca in esperados.items():
        if nombre not in t or t[nombre]["status"] != "success":
            raise Fallo(
                f"El trabajo `{nombre}` en `success`.",
                f"Han salido: {resumen_trabajos(list(t.values()))}.",
                "Crear y publicar un componente",
            )
        traza = registro(pid, t[nombre]["id"])
        if marca not in traza:
            raise Fallo(
                f"Que `{nombre}` imprima `{marca}`.",
                f"El registro de `{nombre}` no contiene `{marca}`.",
                "Crear y publicar un componente (`$[[ inputs.* ]]`)",
            )
    return "`comprobar-api` y `comprobar-web` creados e interpolados con `spec: inputs`."


def comprobar_08_entorno_desde_rama_equivocada(pid: str, ruta: str):
    ficheros = leer_ficheros(CARPETA)
    sha_main = subir_commit(pid, "main", "Proteger producción", ficheros)
    lint = lint_proyecto(pid)
    if not lint.get("valid", False):
        raise Fallo(
            "Un `.gitlab-ci.yml` válido.",
            f"GitLab ha rechazado la configuración: {'; '.join(lint.get('errors', []))}",
            "Entornos y despliegues",
        )
    # 1. En una rama secundaria, desplegar-produccion NO puede crearse.
    sha_feat = subir_commit(pid, "feature/ajuste", "Cambio menor", {"README-app.txt": b"prueba\n"}, crear_rama_desde="main")
    p_feat = esperar_pipeline(pid, sha=sha_feat)
    if not p_feat:
        raise Fallo("Un pipeline en `feature/ajuste`.", "No se ha creado pipeline.", "Entornos y despliegues")
    t_feat = por_nombre(listar_trabajos(pid, p_feat["id"]))
    if "desplegar-produccion" in t_feat:
        raise Fallo(
            "Que `desplegar-produccion` NO se cree desde `feature/ajuste`.",
            f"Ha salido `desplegar-produccion` en una rama de trabajo ({resumen_trabajos(list(t_feat.values()))}).",
            "Desplegar una aplicación en dos entornos",
        )
    # 2. En main, desplegar-produccion debe ser manual y con environment + resource_group.
    p_main = esperar_pipeline(pid, sha=sha_main)
    if not p_main:
        raise Fallo("Un pipeline en `main`.", "No se ha creado pipeline.", "Entornos y despliegues")
    t_main = por_nombre(listar_trabajos(pid, p_main["id"]))
    if "desplegar-produccion" not in t_main:
        raise Fallo(
            "El trabajo `desplegar-produccion` en `main`.",
            f"Han salido: {resumen_trabajos(list(t_main.values()))}.",
            "Entornos y despliegues",
        )
    if t_main["desplegar-produccion"]["status"] != "manual":
        raise Fallo(
            "Que `desplegar-produccion` quede en estado `manual` en `main`.",
            f"Está en `{t_main['desplegar-produccion']['status']}`.",
            "Aprobaciones y despliegues protegidos (`when: manual`)",
        )
    merged = lint.get("merged_yaml", "")
    if "resource_group:" not in merged:
        raise Fallo(
            "Que `desplegar-produccion` declare `resource_group:`.",
            "La configuración compilada no tiene `resource_group:`.",
            "Entornos y despliegues",
        )
    envs = {e["name"] for e in (api("GET", f"/projects/{pid}/environments", fallo=False) or [])}
    if "pruebas" not in envs or "produccion" not in envs:
        raise Fallo(
            "Que existan los entornos `pruebas` y `produccion` en GitLab.",
            f"Entornos encontrados: {', '.join(sorted(envs)) or 'ninguno'}.",
            "Entornos y despliegues (`environment:`)",
        )
    return "Sin despliegue en ramas, `manual` + `resource_group` en `main` y entornos `pruebas`/`produccion` creados."


def comprobar_08_seguridad_en_el_pipeline(pid: str, ruta: str):
    ficheros = leer_ficheros(CARPETA)
    sha = subir_commit(pid, "main", "Endurecer seguridad del pipeline", ficheros)
    lint = lint_proyecto(pid)
    if not lint.get("valid", False):
        raise Fallo(
            "Un `.gitlab-ci.yml` válido.",
            f"GitLab ha rechazado la configuración: {'; '.join(lint.get('errors', []))}",
            "Seguridad del propio pipeline",
        )
    p = esperar_pipeline(pid, sha=sha)
    if not p or p["status"] != "success":
        t = listar_trabajos(pid, p["id"]) if p else []
        raise Fallo(
            "Que `seguridad` y `verificar-script` terminen en `success`.",
            f"Terminó en `{p['status'] if p else 'sin pipeline'}` ({resumen_trabajos(t)}).",
            "Análisis de seguridad en el pipeline",
        )
    t = por_nombre(listar_trabajos(pid, p["id"]))
    for nombre in ("seguridad", "verificar-script"):
        if nombre not in t or t[nombre]["status"] != "success":
            raise Fallo(
                f"El trabajo `{nombre}` en `success`.",
                f"Han salido: {resumen_trabajos(list(t.values()))}.",
                "Seguridad del propio pipeline",
            )
    art = api_raw(f"/projects/{pid}/jobs/{t['seguridad']['id']}/artifacts/informe-seguridad.json", fallo=False)
    if not art:
        raise Fallo(
            "El artefacto `informe-seguridad.json` publicado por `seguridad`.",
            "No se ha encontrado `informe-seguridad.json` en los artefactos.",
            "Análisis de seguridad en el pipeline",
        )
    try:
        hallazgos = json.loads(art.decode("utf-8"))
    except ValueError:
        raise Fallo("JSON válido en `informe-seguridad.json`.", "El artefacto no es JSON válido.", "Análisis de seguridad en el pipeline")
    if hallazgos != []:
        raise Fallo(
            "Un informe de Ruff sin hallazgos (`[]`).",
            f"`informe-seguridad.json` trae {len(hallazgos) if isinstance(hallazgos, list) else 'otro contenido'} hallazgos.",
            "Análisis de seguridad en el pipeline",
        )
    return "Análisis de seguridad y comprobación de script en verde, con `informe-seguridad.json`."


def comprobar_09_pipeline_con_glab(pid: str, ruta: str):
    ficheros = leer_ficheros(CARPETA)
    sha = subir_commit(pid, "main", "Usar glab en CI", ficheros)
    lint = lint_proyecto(pid)
    if not lint.get("valid", False):
        raise Fallo(
            "Un `.gitlab-ci.yml` válido.",
            f"GitLab ha rechazado la configuración: {'; '.join(lint.get('errors', []))}",
            "Usar glab dentro de un trabajo de CI/CD",
        )
    p = esperar_pipeline(pid, sha=sha)
    if not p or p["status"] != "success":
        t = listar_trabajos(pid, p["id"]) if p else []
        raise Fallo(
            "Que `consultar-glab` termine en `success` usando `GLAB_ENABLE_CI_AUTOLOGIN`.",
            f"Terminó en `{p['status'] if p else 'sin pipeline'}` ({resumen_trabajos(t)}).",
            "Usar glab dentro de un trabajo de CI/CD",
        )
    t = por_nombre(listar_trabajos(pid, p["id"]))
    if "consultar-glab" not in t:
        raise Fallo("El trabajo `consultar-glab`.", f"Han salido: {resumen_trabajos(list(t.values()))}.", "Usar glab dentro de un trabajo de CI/CD")
    art = api_raw(f"/projects/{pid}/jobs/{t['consultar-glab']['id']}/artifacts/trabajos.json", fallo=False)
    if not art:
        raise Fallo(
            "El artefacto `trabajos.json` creado con `glab api`.",
            "No se ha encontrado `trabajos.json` en los artefactos.",
            "La API de GitLab desde la terminal y dentro de CI/CD",
        )
    try:
        datos = json.loads(art.decode("utf-8"))
    except ValueError:
        raise Fallo("JSON válido en `trabajos.json`.", "El artefacto no es JSON válido.", "La API de GitLab desde la terminal")
    propios = [j for j in datos if isinstance(j, dict) and j.get("pipeline", {}).get("id") == p["id"]] if isinstance(datos, list) else []
    if "consultar-glab" not in [j.get("name") for j in propios]:
        raise Fallo(
            f"Que `trabajos.json` contenga los trabajos del pipeline {p['id']}, con `consultar-glab` entre ellos.",
            "La respuesta guardada es de otra ruta de la API o de otro pipeline.",
            "Usar glab dentro de un trabajo de CI/CD",
        )
    return "`glab api` entró con el token del trabajo y guardó en `trabajos.json` los trabajos del pipeline."


def comprobar_10_node_con_informes(pid: str, ruta: str):
    ficheros = leer_ficheros(CARPETA)
    sha1 = subir_commit(pid, "main", "Pipeline Node con caché e informes", ficheros)
    lint = lint_proyecto(pid)
    if not lint.get("valid", False):
        raise Fallo(
            "Un `.gitlab-ci.yml` válido.",
            f"GitLab ha rechazado la configuración: {'; '.join(lint.get('errors', []))}",
            "React, Node, .NET, Go y PHP: qué cambia en cada pipeline",
        )
    p1 = esperar_pipeline(pid, sha=sha1)
    if not p1 or p1["status"] != "success":
        t = listar_trabajos(pid, p1["id"]) if p1 else []
        raise Fallo(
            "Que el pipeline de Node termine en `success`.",
            f"Terminó en `{p1['status'] if p1 else 'sin pipeline'}` ({resumen_trabajos(t)}).",
            "React, Node, .NET, Go y PHP: qué cambia en cada pipeline",
        )
    t = por_nombre(listar_trabajos(pid, p1["id"]))
    if "pruebas" not in t:
        raise Fallo("El trabajo `pruebas`.", f"Han salido: {resumen_trabajos(list(t.values()))}.", "Informes de pruebas")
    rep = api("GET", f"/projects/{pid}/pipelines/{p1['id']}/test_report", fallo=False) or {}
    if (rep.get("total_count") or 0) < 1:
        raise Fallo(
            "Informe JUnit con al menos 1 prueba en GitLab.",
            f"GitLab muestra `total_count={rep.get('total_count', 0)}` pruebas.",
            "Pruebas, cobertura y calidad dentro de la merge request",
        )
    job = api("GET", f"/projects/{pid}/jobs/{t['pruebas']['id']}")
    if job.get("coverage") is None:
        raise Fallo(
            "Que GitLab extraiga el porcentaje de cobertura (`coverage:` en el trabajo).",
            "El campo `coverage` del trabajo es `null`.",
            "React, Node, .NET, Go y PHP: qué cambia en cada pipeline",
        )
    return f"JUnit con {rep['total_count']} pruebas y cobertura {job['coverage']}%."


def comprobar_11_workflow_roto(pid: str, ruta: str):
    ficheros = leer_ficheros(CARPETA)
    sha = subir_commit(pid, "main", "Validar workflow de GitHub desde GitLab", ficheros)
    lint = lint_proyecto(pid)
    if not lint.get("valid", False):
        raise Fallo(
            "Un `.gitlab-ci.yml` válido.",
            f"GitLab ha rechazado la configuración: {'; '.join(lint.get('errors', []))}",
            "GitLab CI/CD frente a GitHub Actions",
        )
    p = esperar_pipeline(pid, sha=sha)
    if not p or p["status"] != "success":
        t = listar_trabajos(pid, p["id"]) if p else []
        extra = ""
        if "validar-github" in por_nombre(t):
            extra = " Salida: " + " | ".join(registro(pid, por_nombre(t)["validar-github"]["id"]).splitlines()[-8:])
        raise Fallo(
            "Que `validar-github` ejecute `actionlint` y pase en `success`.",
            f"Terminó en `{p['status'] if p else 'sin pipeline'}` ({resumen_trabajos(t)}).{extra}",
            "Trabajar con GitHub y GitLab a la vez",
        )
    t = por_nombre(listar_trabajos(pid, p["id"]))
    if "validar-github" not in t:
        raise Fallo("El trabajo `validar-github`.", f"Han salido: {resumen_trabajos(list(t.values()))}.", "GitLab CI/CD frente a GitHub Actions")
    return "`.github/workflows/ci.yml` validado sin errores con `actionlint` en GitLab."


def comprobar_12_paquete_sin_acceso(pid: str, ruta: str):
    ficheros = leer_ficheros(CARPETA)
    sha_main = subir_commit(pid, "main", "Publicar solo en tags", ficheros)
    lint = lint_proyecto(pid)
    if not lint.get("valid", False):
        raise Fallo(
            "Un `.gitlab-ci.yml` válido.",
            f"GitLab ha rechazado la configuración: {'; '.join(lint.get('errors', []))}",
            "Publicar una biblioteca en el registro de paquetes",
        )
    # 1. En main NO debe publicarse el paquete.
    p_main = esperar_pipeline(pid, sha=sha_main, aceptar_sin_pipeline=True)
    if p_main:
        t_main = por_nombre(listar_trabajos(pid, p_main["id"]))
        if "publicar-paquete" in t_main:
            raise Fallo(
                "Que `publicar-paquete` NO se ejecute en `main`.",
                f"`publicar-paquete` salió en `main` ({resumen_trabajos(list(t_main.values()))}).",
                "Publicar una biblioteca en el registro de paquetes",
            )
    # 2. Al crear una etiqueta v1.0.0 debe publicarse en el registro de paquetes.
    tag = api("POST", f"/projects/{pid}/repository/tags", {"tag_name": "v1.0.0", "ref": "main"})
    p_tag = esperar_pipeline(pid, sha=tag["commit"]["id"])
    # Buscar específicamente el pipeline de la etiqueta.
    ps_tag = api("GET", f"/projects/{pid}/pipelines?ref=v1.0.0&per_page=5") or []
    if ps_tag:
        p_tag = esperar_pipeline(pid, pipeline_id=ps_tag[0]["id"])
    if not p_tag or p_tag["status"] != "success":
        t = listar_trabajos(pid, p_tag["id"]) if p_tag else []
        raise Fallo(
            "Que el pipeline de la etiqueta `v1.0.0` termine en `success`.",
            f"Terminó en `{p_tag['status'] if p_tag else 'sin pipeline'}` ({resumen_trabajos(t)}).",
            "Publicar una biblioteca en el registro de paquetes",
        )
    paquetes = api("GET", f"/projects/{pid}/packages", fallo=False) or []
    if not any(pkg.get("version") == "1.0.0" for pkg in paquetes):
        raise Fallo(
            "Que exista un paquete versión `1.0.0` en el registro del proyecto.",
            f"Paquetes encontrados: {[pkg.get('version') for pkg in paquetes] or 'ninguno'}.",
            "Publicar una biblioteca en el registro de paquetes",
        )
    return "Sin publicación en `main`; la etiqueta `v1.0.0` publicó el paquete `1.0.0` en el registro."


COMPROBADORES = {
    "01-fundamentos/01-pipeline-roto": comprobar_01_pipeline_roto,
    "02-clientes/01-opciones-y-limpieza": comprobar_02_opciones_y_limpieza,
    "03-control/01-solo-lo-que-cambia": comprobar_03_solo_lo_que_cambia,
    "03-control/02-desbloqueo-rapido": comprobar_03_desbloqueo_rapido,
    "04-artefactos/01-cache-que-no-acierta": comprobar_04_cache_que_no_acierta,
    "04-artefactos/02-servicio-y-artefacto": comprobar_04_servicio_y_artefacto,
    "05-ejecutores/01-etiquetas-y-limites": comprobar_05_etiquetas_y_limites,
    "06-variables/01-secreto-en-el-registro": comprobar_06_secreto_en_el_registro,
    "07-reutilizar/01-include-que-pisa": comprobar_07_include_que_pisa,
    "07-reutilizar/02-componente-con-entradas": comprobar_07_componente_con_entradas,
    "08-despliegue/01-entorno-desde-rama-equivocada": comprobar_08_entorno_desde_rama_equivocada,
    "08-despliegue/02-seguridad-en-el-pipeline": comprobar_08_seguridad_en_el_pipeline,
    "09-glab/01-pipeline-con-glab": comprobar_09_pipeline_con_glab,
    "10-recetas/01-node-con-informes": comprobar_10_node_con_informes,
    "11-github/01-workflow-roto": comprobar_11_workflow_roto,
    "12-operar/01-paquete-sin-acceso": comprobar_12_paquete_sin_acceso,
}


def main() -> int:
    fn = COMPROBADORES.get(PRACTICA)
    if not fn:
        print(f"ERROR: práctica desconocida '{PRACTICA}'.", file=sys.stderr)
        print("Disponibles:", ", ".join(sorted(COMPROBADORES)), file=sys.stderr)
        return 2
    slug = "p-" + PRACTICA.replace("/", "-")
    pid, ruta = crear_proyecto(slug)
    try:
        resumen = fn(pid, ruta)
        print(f"CORRECTO [{PRACTICA}]: {resumen}")
        return 0
    except Fallo as f:
        print(f"FALLO [{PRACTICA}]")
        print(f"  Esperaba:   {f.esperado}")
        print(f"  Encontrado: {f.encontrado}")
        print(f"  Revisa:     {f.leccion}")
        return 1
    except Exception as e:
        print(f"ERROR [{PRACTICA}]: {e}", file=sys.stderr)
        return 3
    finally:
        if not CONSERVAR:
            borrar_proyecto(ruta)
        else:
            print(f"Proyecto conservado: {URL}/{ruta}")


if __name__ == "__main__":
    sys.exit(main())
PYEOF

docker run --rm -i \
  ${DOCKER_NET_ARGS[@]+"${DOCKER_NET_ARGS[@]}"} \
  -e PRACTICA="$PRACTICA" \
  -e GITLAB_URL="$GITLAB_URL" \
  -e GITLAB_TOKEN \
  -e GITLAB_GRUPO="$GITLAB_GRUPO" \
  -e GITLAB_CONSERVAR="$GITLAB_CONSERVAR" \
  -e GITLAB_ESPERA="$GITLAB_ESPERA" \
  -v "$DIR_CARPETA:/practica:ro" \
  -v "$TMPDIR_WORK/check.py:/tmp/check.py:ro" \
  "$IMAGEN_PYTHON" \
  python /tmp/check.py
