set -euo pipefail

origen="brujula/catalogo"
destino="${1:?Indica el proyecto: bash configurar-proyecto.sh grupo/proyecto}"
descripcion="Pruebas de cada día laborable"

echo "Variables"
glab variable export --repo "$origen" | glab variable import --repo "$destino" --skip-existing

echo "Programación"
if [[ "$(glab schedule list --repo "$destino")" == *"$descripcion"* ]]; then
  echo "La programación ya existe"
else
  glab schedule create --repo "$destino" --description "$descripcion" \
    --ref main --cron "0 6 * * 1-5" --cronTimeZone "Europe/Madrid"
fi

echo "Miembros"
if salida=$(glab repo members add --repo "$destino" --username luis --role developer 2>&1); then
  echo "$salida"
elif [[ "$salida" == *"already exists"* ]]; then
  echo "luis ya es miembro"
else
  echo "$salida" >&2
  exit 1
fi

echo "Runners disponibles"
glab runner list --repo "$destino"
