#!/usr/bin/env bash
set -euo pipefail

report="${1:?Indica la ruta del XML de JaCoCo}"
if [[ ! -f "$report" ]]; then
  printf 'No existe el informe de JaCoCo: %s\n' "$report" >&2
  exit 1
fi

LC_ALL=C awk '
function atributo(linea, nombre, clave, inicio, resto, fin) {
  clave = nombre "=\""
  inicio = index(linea, clave)
  if (inicio == 0) return ""
  resto = substr(linea, inicio + length(clave))
  fin = index(resto, "\"")
  return substr(resto, 1, fin - 1)
}

BEGIN {
  RS = "<counter type=\"LINE\""
}

NR > 1 {
  cubiertas = atributo($0, "covered")
  perdidas = atributo($0, "missed")
}

END {
  if (cubiertas == "" || perdidas == "") {
    print "No se encontró el contador de líneas de JaCoCo" > "/dev/stderr"
    exit 1
  }
  total = cubiertas + perdidas
  if (total == 0) {
    print "JaCoCo no registró líneas ejecutables" > "/dev/stderr"
    exit 1
  }
  printf "COVERAGE: %d%%\n", int(cubiertas * 100 / total + 0.5)
}' "$report"
