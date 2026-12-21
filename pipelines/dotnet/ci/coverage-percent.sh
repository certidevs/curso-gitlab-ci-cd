#!/bin/sh
set -eu
informe=$(find "$CI_PROJECT_DIR/TestResults" -name coverage.cobertura.xml -print -quit)
[ -n "$informe" ] || { echo 'No se ha generado coverage.cobertura.xml' >&2; exit 1; }
awk -F'"' '/<coverage / { printf "COVERAGE: %.1f%%\n", $2 * 100; encontrado = 1 } END { if (!encontrado) exit 1 }' "$informe"
