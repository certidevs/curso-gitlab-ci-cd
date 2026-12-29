#!/usr/bin/env bash
# Deja el laboratorio listo: espera a GitLab, crea las personas y el grupo, registra un runner
# y genera la clave con la que los pipelines entran en los servidores. Se puede repetir sin miedo.
set -euo pipefail
cd "$(dirname "$0")"
set -a; . ./.env; set +a
URL=http://gitlab.localtest.me:8929

echo "Esperando a GitLab (la primera vez tarda varios minutos)..."
until curl -fs "$URL/users/sign_in" >/dev/null; do sleep 5; done

# Un token de administración que caduca mañana, solo para este script
TOKEN="lab-$(openssl rand -hex 16)"
docker exec -i -e TOKEN="$TOKEN" gitlab gitlab-rails runner - <<'RUBY'
u = User.find_by_username!("root")
u.personal_access_tokens.where(name: "preparar-laboratorio").delete_all
t = u.personal_access_tokens.build(name: "preparar-laboratorio", scopes: ["api", "admin_mode"], expires_at: 1.day.from_now)
t.set_token(ENV["TOKEN"])
t.save!
RUBY
api() { curl -sS -H "PRIVATE-TOKEN: $TOKEN" "$@"; }
campo() { sed -n "s/.*\"$1\":\"\{0,1\}\([^\",}]*\).*/\1/p" | head -1; }

api -X PUT "$URL/api/v4/application/settings" -d signup_enabled=false -d 'import_sources[]=git' -d 'import_sources[]=github' \
  -d allow_local_requests_from_web_hooks_and_services=true -d auto_devops_enabled=false \
  --data-urlencode 'default_branch_name=main' >/dev/null

persona() {
  api -X POST "$URL/api/v4/users" -d "username=$1" -d "name=$2" -d "email=$1@example.com" \
    --data-urlencode "password=$LAB_PASSWORD" -d skip_confirmation=true -d color_scheme_id=1 >/dev/null
  api "$URL/api/v4/users?username=$1" | sed 's/^\[{"id":\([0-9]*\).*/\1/'
}
ANA=$(persona ana Ana)
LUIS=$(persona luis Luis)

api -X POST "$URL/api/v4/groups" -d name=Brujula -d path=brujula -d visibility=private >/dev/null
api -X POST "$URL/api/v4/groups/brujula/members" -d "user_id=$ANA" -d access_level=50 >/dev/null
api -X POST "$URL/api/v4/groups/brujula/members" -d "user_id=$LUIS" -d access_level=30 >/dev/null
echo "Personas: ana (Owner) y luis (Developer) en el grupo brujula"

# Los trabajos que construyen imágenes usan docker:dind, que tiene que aceptar el registro sin TLS del laboratorio
docker run --rm -v gitlab-lab-dind:/d alpine:3.25 sh -c \
  'echo "{\"insecure-registries\":[\"gitlab.localtest.me:5050\"]}" > /d/daemon.json'

if ! docker exec gitlab-runner grep -q 'name = "laboratorio"' /etc/gitlab-runner/config.toml 2>/dev/null; then
  RUNNER=$(api -X POST "$URL/api/v4/user/runners" -d runner_type=instance_type -d description=laboratorio \
    -d run_untagged=true | campo token)
  docker exec gitlab-runner gitlab-runner register --non-interactive --name laboratorio \
    --url "$URL" --token "$RUNNER" --executor docker --docker-image alpine:3.25 \
    --docker-privileged --docker-network-mode gitlab-lab \
    --docker-pull-policy if-not-present \
    --docker-volumes /cache --docker-volumes /certs/client \
    --docker-volumes gitlab-lab-dind:/etc/docker:ro
  docker exec gitlab-runner sed -i 's/^concurrent = .*/concurrent = 4/' /etc/gitlab-runner/config.toml
fi
echo "Runner: laboratorio"

mkdir -p claves
[ -f claves/despliegue ] || ssh-keygen -q -t ed25519 -N "" -C despliegue -f claves/despliegue
docker exec -i servidor-pruebas sh -c 'cat > /etc/ssh/lab/authorized_keys' < claves/despliegue.pub
ssh_hosts() { for s in servidor-pruebas servidor-produccion; do
  docker exec $s sh -c "printf '%s ' $s; cut -d' ' -f1,2 /etc/ssh/lab/$s/ssh_host_ed25519_key.pub"; done; }
ssh_hosts > claves/known_hosts
echo "Servidores: clave en claves/despliegue, huellas en claves/known_hosts"

echo
echo "Listo. Entra en $URL con el usuario ana y la contraseña LAB_PASSWORD de tu .env"
