#!/usr/bin/env bash
# Comparte qué hay a medias en cada carpeta de esta máquina de un repo. Va en una referencia de git propia,
# refs/avisos-ia/<usuario>/<máquina>, que apunta a un texto con una línea por carpeta: ni notifica a nadie ni sale en la web.
# Lo lanza avisos.sh en segundo plano.
# Uso: en-curso.sh <dueño/repo> <carpeta del repo en los datos del plugin> <segundos entre publicaciones> [listar]
repo=$1 dir=$2 espera=$3
leer() { cat "$dir/$1" 2>/dev/null; }
guardar() { printf '%s\n' "$2" > "$dir/$1"; }

# Dónde apunta cada persona lo suyo.
listar() {
  local listado
  listado=$(leer listado)
  [ $(($(date +%s) - ${listado:-0})) -ge "$espera" ] || return
  gh api "repos/$repo/git/matching-refs/avisos-ia/?per_page=100" --jq '.[].ref' > "$dir/refs.$$" 2>/dev/null && mv "$dir/refs.$$" "$dir/refs"
  rm -f "$dir/refs.$$"
  guardar listado "$(date +%s)"
}
if [ "${4:-}" = listar ]; then
  listar
  exit 0
fi

# Uno solo por repo: el que espera su turno ya publicará lo último de todas las carpetas.
candado=$dir/candado
if ! mkdir "$candado" 2>/dev/null; then
  [ -n "$(find "$candado" -maxdepth 0 -mmin +5 2>/dev/null)" ] || exit 0
fi
trap 'rmdir "$candado" 2>/dev/null' EXIT

[ -s "$dir/../maquina" ] || printf '%04x%04x\n' "$RANDOM" "$RANDOM" > "$dir/../maquina"
ref=refs/avisos-ia/$(leer yo)/$(leer ../maquina)

# Cada entrada es una línea: carpeta, hora, rama y ficheros, separados por tabuladores. La carpeta no se publica: solo sirve para
# descartar las que ya no existen, como la copia de trabajo de una rama terminada.
entradas() {
  find "$dir/entradas" -type f -mmin -1440 -exec cat {} + 2>/dev/null | while IFS=$'\t' read -r carpeta resto; do
    [ ! -d "$carpeta" ] || printf '%s\n' "$resto"
  done | LC_ALL=C sort -r | head -20
}
sin_hora() { cut -f2- | LC_ALL=C sort; }

publicar() {
  local sha error
  if [ -z "$1" ]; then
    error=$(gh api -X DELETE "repos/$repo/git/$ref" --silent 2>&1) && return 0
    # Si no existía, también vale; si falla por otra cosa, se reintenta en la próxima.
    case $error in *"HTTP 404"* | *"HTTP 422"*) return 0 ;; esac
    return 1
  fi
  sha=$(gh api "repos/$repo/git/blobs" -f content="$1" --jq .sha 2>/dev/null) || return 1
  gh api -X PATCH "repos/$repo/git/$ref" -f sha="$sha" -F force=true --silent 2>/dev/null ||
    gh api "repos/$repo/git/refs" -f ref="$ref" -f sha="$sha" --silent 2>/dev/null
}

while :; do
  ultima=$(leer publicado)
  hace=$(($(date +%s) - ${ultima:-0}))
  actual=$(entradas)
  # Igual que lo publicado: solo se refresca la hora, y como mucho cada diez minutos.
  if [ "$(printf '%s\n' "$actual" | sin_hora)" = "$(leer ultimo)" ] && { [ -z "$actual" ] || [ "$hace" -lt $((espera * 10)) ]; }; then
    break
  fi
  if [ "$hace" -lt "$espera" ]; then
    sleep $((espera - hace))
    actual=$(entradas)
  fi
  publicar "$actual" || break
  guardar publicado "$(date +%s)"
  printf '%s\n' "$actual" | sin_hora > "$dir/ultimo"
done
# Sin el candado, que listar tarda y otro puede tener algo que publicar.
rmdir "$candado" 2>/dev/null
trap - EXIT
listar
