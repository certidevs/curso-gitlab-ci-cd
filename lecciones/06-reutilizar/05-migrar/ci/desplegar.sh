#!/bin/sh
# Despliega $IMAGEN en $SERVIDOR y comprueba que la versión que responde es la nueva
set -eu

chmod 600 "$CLAVE_DESPLIEGUE"
en_servidor() {
  ssh -i "$CLAVE_DESPLIEGUE" \
    -o UserKnownHostsFile="$HUELLAS_SERVIDORES" \
    "deploy@$SERVIDOR" "$@"
}

printf '%s' "$CI_REGISTRY_PASSWORD" |
  en_servidor docker login "$CI_REGISTRY" \
    -u "$CI_REGISTRY_USER" --password-stdin
en_servidor docker pull --quiet "$IMAGEN"
en_servidor "docker rm -f catalogo 2>/dev/null || true"
en_servidor docker run -d --name catalogo --restart unless-stopped -p 80:8000 \
  -e "ENTORNO=$CI_ENVIRONMENT_NAME" "$IMAGEN"
en_servidor docker logout "$CI_REGISTRY"

for intento in 1 2 3 4 5 6 7 8 9 10; do
  respuesta=$(wget -qO- "http://$SERVIDOR/salud" || true)
  echo "Intento $intento: $respuesta"
  case "$respuesta" in
    *"\"version\":\"$VERSION\""*)
      echo "Desplegada la versión $VERSION en $CI_ENVIRONMENT_NAME"
      exit 0
      ;;
  esac
  sleep 2
done
echo "La versión $VERSION no responde en $SERVIDOR"
exit 1
