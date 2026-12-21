#!/bin/sh
# Despliega $IMAGEN como la web de esta rama y le cuenta a GitLab en qué dirección responde
set -eu

NOMBRE="revision-$CI_COMMIT_REF_SLUG"

chmod 600 "$CLAVE_DESPLIEGUE"
en_servidor() { ssh -i "$CLAVE_DESPLIEGUE" -o UserKnownHostsFile="$HUELLAS_SERVIDORES" "deploy@$SERVIDOR" "$@"; }

echo "$CI_REGISTRY_PASSWORD" | en_servidor docker login "$CI_REGISTRY" -u "$CI_REGISTRY_USER" --password-stdin
en_servidor docker pull --quiet "$IMAGEN"
en_servidor "docker rm -f $NOMBRE 2>/dev/null || true"

# El primer puerto libre entre 8101 y 8109
PUERTO=8101
while [ -n "$(en_servidor docker ps -q --filter "publish=$PUERTO")" ]; do
  PUERTO=$((PUERTO + 1))
  [ "$PUERTO" -le 8109 ] || { echo "No quedan puertos libres entre 8101 y 8109"; exit 1; }
done

en_servidor docker run -d --name "$NOMBRE" -p "$PUERTO:8000" -e "ENTORNO=$CI_ENVIRONMENT_NAME" "$IMAGEN"
en_servidor docker logout "$CI_REGISTRY"

for intento in 1 2 3 4 5 6 7 8 9 10; do
  respuesta=$(wget -qO- "http://$SERVIDOR:$PUERTO/salud" || true)
  echo "Intento $intento: $respuesta"
  case "$respuesta" in *"\"version\":\"$CI_COMMIT_SHORT_SHA\""*)
    echo "URL_REVISION=http://localhost:$PUERTO" > revision.env
    echo "Revisión disponible en http://localhost:$PUERTO"; exit 0 ;; esac
  sleep 2
done
echo "La versión $CI_COMMIT_SHORT_SHA no responde en el puerto $PUERTO"
exit 1
