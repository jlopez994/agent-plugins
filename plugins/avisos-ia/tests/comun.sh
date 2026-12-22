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
for a; do case $a in content=*) printf '%s\n' "${a#content=}" > "$CUERPO" ;; esac; done
case "$*" in
  *graphql*) while [ $# -gt 0 ]; do [ "$1" = --jq ] && filtro=$2; shift; done
    jq -r "$filtro" "$RESPUESTA" | tr -d '\r' ;;
  *matching-refs*) printf 'refs/avisos-ia/ana/ff00\nrefs/avisos-ia/raro"/ab12\nrefs/avisos-ia/luis/ab12\n' ;;
  *git/blobs*) echo b10b ;;
  *PATCH*git/refs/avisos-ia*) [ -f "$RESPUESTA.ref" ] || { echo "gh: Reference does not exist (HTTP 422)" >&2; exit 1; } ;;
  *git/refs*ref=refs/avisos-ia*) touch "$RESPUESTA.ref" ;;
  *DELETE*) [ ! -f "$RESPUESTA.sin-red" ] || { echo "error connecting to api.github.com" >&2; exit 1; }; rm -f "$RESPUESTA.ref" ;;
esac
GH
chmod +x "$tmp/bin/gh"
export PATH=$tmp/bin:$PATH

git_() { git -c user.name=ana -c user.email=ana@example.com "$@"; }
# Un repo en la rama fix/login, que ha cambiado src/login.ts y tiene un fichero nuevo.
nuevo_repo() {
  git init -q "$1" && cd "$1" && git config user.email ana@example.com && mkdir src && echo a > src/login.ts && echo b > src/otro.ts && git add -A && git_ commit -qm inicio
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

# Lo apuntado en una carpeta.
apunte() { cat "$CLAUDE_PLUGIN_DATA/en-curso/acme-web/entradas/$(git -C "$1" rev-parse --show-toplevel | tr -d '\n' | cksum | cut -d' ' -f1)" 2>/dev/null; }

permiso=WRITE privado=true equipo='[{"login":"ana"},{"login":"luis"}]' avisos='' curso='' fusionados='' mio='' historia=null
respuesta() {
  printf '{"data":{"viewer":{"login":"ana"},"repository":{"viewerPermission":"%s","isPrivate":%s,"assignableUsers":{"nodes":%s},"avisos":{"nodes":[%s]},"r0":%s,"fusionados":{"nodes":[%s]},"mio":{"nodes":[%s]},"referencia":{"target":%s}}}}' \
    "$permiso" "$privado" "$equipo" "$avisos" "${curso:-null}" "$fusionados" "$mio" "$historia" > "$RESPUESTA"
}
aviso() { printf '{"number":%s,"title":"%s","authorAssociation":"%s","author":{"login":"%s"},"assignees":{"nodes":%s},"comments":{"totalCount":%s}}' "$@"; }
# Lo que ha apuntado luis: haciendo <hace cuántos minutos> <rama> <ficheros con \t delante>
haciendo() { printf '{"text":"%s\\t%s%s\\n"}' "$(jq -nr "now - $1 * 60 | floor | todate")" "$2" "$3"; }
para_ana='[{"login":"ana"}]' para_luis='[{"login":"luis"}]'
uno=$(aviso 12 'El login devuelve sesion, no token' MEMBER luis "$para_ana" 0)

