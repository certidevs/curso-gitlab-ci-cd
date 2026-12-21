set -euo pipefail

rojas=$(glab api graphql -F query=@mrs.graphql -F ruta=:fullpath -F cantidad=50 \
  | jq -r '.data.project.mergeRequests.nodes[] | select(.headPipeline.status == "FAILED") | "!\(.iid) \(.title)"')

if [[ -n "$rojas" ]]; then
  echo "Merge requests con el pipeline en rojo:"
  echo "$rojas"
  exit 1
fi
echo "Ninguna merge request tiene el pipeline en rojo"
