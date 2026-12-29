# Prepara OpenBao para la lección "Secretos: el gestor propio y los externos".
# No lo guardes en tu proyecto de GitLab: solo sirve para el laboratorio.
#
# 1. Arranca OpenBao en la red de GitLab:
#      docker run --name openbao --network gitlab-lab -d openbao/openbao:2.7.4 \
#        server -dev -dev-listen-address=0.0.0.0:8200 -dev-root-token-id=laboratorio
# 2. Ejecuta este guion dentro del contenedor:
#      docker exec -i openbao sh < preparar-openbao.sh

export BAO_ADDR=http://127.0.0.1:8200 BAO_TOKEN=laboratorio

# El secreto de prueba
bao kv put secret/despliegue password=secreto-de-prueba

# Cómo se comprueba la firma de GitLab
bao auth enable jwt
bao write auth/jwt/config \
  jwks_url=http://gitlab:8929/oauth/discovery/keys \
  bound_issuer=http://gitlab.localtest.me:8929

# Qué se puede leer
bao policy write gitlab-ci - <<'FIN'
path "secret/data/despliegue" {
  capabilities = ["read"]
}
FIN

# Quién puede leerlo
bao write auth/jwt/role/gitlab-lab - <<'FIN'
{
  "role_type": "jwt",
  "user_claim": "project_id",
  "bound_audiences": ["http://openbao:8200"],
  "bound_claims": {
    "project_path": "brujula/secretos/catalogo",
    "ref_protected": "true",
    "environment": "pruebas"
  },
  "token_policies": ["gitlab-ci"],
  "token_ttl": "5m"
}
FIN
