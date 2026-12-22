#!/usr/bin/env bash
# Lo común a las pruebas: un gh falso que aplica el filtro de verdad (con jq) a una respuesta inventada, sin tocar GitHub.
set -u
raiz=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'sleep 0.3; rm -rf "$tmp" 2>/dev/null' EXIT
mkdir -p "$tmp/bin" "$tmp/nada"
export CLAUDE_PLUGIN_DATA=$tmp/datos RESPUESTA=$tmp/respuesta.json LLAMADAS=$tmp/llamadas CUERPO=$tmp/cuerpo AVISOS_IA_ESPERA=1
: > "$LLAMADAS"

cat > "$tmp/bin/gh" <<'GH'
#!/usr/bin/env bash
printf '%s\n' "$*" | tr '\n' ' ' >> "$LLAMADAS"; echo >> "$LLAMADAS"
[ -f "$RESPUESTA" ] || exit 1
for a; do case $a in body=*) printf '%s\n' "${a#body=}" > "$CUERPO" ;; esac; done
case "$*" in
  *graphql*) while [ $# -gt 0 ]; do [ "$1" = --jq ] && filtro=$2; shift; done
    jq -r "$filtro" "$RESPUESTA" | tr -d '\r' ;;
  *PATCH*comments/404*) echo "gh: Not Found (HTTP 404)" >&2; exit 1 ;;
  *issues/31/comments*) echo 555 ;;
  *repos/acme/web/issues\ *) echo 31 ;;
esac
GH
chmod +x "$tmp/bin/gh"
export PATH=$tmp/bin:$PATH

git_() { git -c user.name=ana -c user.email=ana@example.com "$@"; }
# Un repo en la rama fix/login, que ha cambiado src/login.ts y tiene un fichero nuevo.
nuevo_repo() {
  git init -q "$1" && cd "$1" && mkdir src && echo a > src/login.ts && echo b > src/otro.ts && git add -A && git_ commit -qm inicio
  git remote add origin git@github.com:acme/web.git
  git remote add upstream https://github.com/original/web.git
  git update-ref refs/remotes/origin/main HEAD && git symbolic-ref refs/remotes/origin/HEAD refs/remotes/origin/main
  git switch -qc fix/login && echo a2 > src/login.ts && git_ commit -qam cambio && echo n > "src/nuevo año.ts"
  cd - >/dev/null
}
nuevo_repo "$tmp/repo"

fallos=0
hook() { (cd "$1" && printf '{"session_id":"%s","hook_event_name":"%s"%s,"prompt":"dice \\"session_id\\":\\"otra\\" ñ"}' "$2" "${3:-UserPromptSubmit}" "${4:-}" | bash "$raiz/hooks/avisos.sh"); }
dice() { case "$2" in *"$3"*) echo "ok   $1" ;; *) echo "MAL  $1: falta «$3» en: $2"; fallos=1 ;; esac; }
no_dice() { case "$2" in *"$3"*) echo "MAL  $1: sobra «$3» en: $2"; fallos=1 ;; *) echo "ok   $1" ;; esac; }
calla() { if [ -z "$2" ]; then echo "ok   $1"; else echo "MAL  $1: dice: $2"; fallos=1; fi; }
# Lo que publica va en segundo plano: se le da un momento.
publica() { for _ in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20; do grep -q -- "$2" "$LLAMADAS" && break; sleep 0.2; done; dice "$1" "$(cat "$LLAMADAS")" "$2"; }

permiso=WRITE privado=true equipo='[{"login":"ana"},{"login":"luis"}]' avisos='' curso='' fusionados='' historia=null
respuesta() {
  printf '{"data":{"viewer":{"login":"ana"},"repository":{"viewerPermission":"%s","isPrivate":%s,"assignableUsers":{"nodes":%s},"avisos":{"nodes":[%s]},"enCurso":{"nodes":[%s]},"fusionados":{"nodes":[%s]},"defaultBranchRef":{"target":%s}}}}' \
    "$permiso" "$privado" "$equipo" "$avisos" "$curso" "$fusionados" "$historia" > "$RESPUESTA"
}
aviso() { printf '{"number":%s,"title":"%s","authorAssociation":"%s","author":{"login":"%s"},"assignees":{"nodes":%s},"comments":{"totalCount":%s}}' "$@"; }
# haciendo <quién> <asociación> <hace cuántos minutos> <rama> <ficheros con \t delante>
haciendo() { printf '{"number":31,"comments":{"nodes":[{"authorAssociation":"%s","author":{"login":"%s"},"body":"Hola\\n```\\n%s\\t%s%s\\n```"}]}}' "$2" "$1" "$(jq -nr "now - $3 * 60 | floor | todate")" "$4" "$5"; }
para_ana='[{"login":"ana"}]' para_luis='[{"login":"luis"}]'
uno=$(aviso 12 'El login devuelve sesion, no token' MEMBER luis "$para_ana" 0)

