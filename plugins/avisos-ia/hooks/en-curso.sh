#!/usr/bin/env bash
# Publica en GitHub en qué andan las sesiones de esta máquina en un repo compartido: un comentario propio, que se va editando
# (editar no notifica a nadie), en un issue cerrado con la etiqueta en-curso-ia. Lo lanza avisos.sh en segundo plano.
# Uso: en-curso.sh <dueño/repo> <carpeta con las entradas> <segundos entre publicaciones>
repo=$1 dir=$2 espera=$3

# Un solo publicador por repo: el que espera su turno ya publicará lo último de todas las sesiones.
candado=$dir/candado
if ! mkdir "$candado" 2>/dev/null; then
  [ -n "$(find "$candado" -maxdepth 0 -mmin +5 2>/dev/null)" ] || exit 0
fi
trap 'rmdir "$candado" 2>/dev/null' EXIT

leer() { cat "$dir/$1" 2>/dev/null; }
guardar() { printf '%s\n' "$2" > "$dir/$1"; }
# Cada entrada es una línea: hora, rama y ficheros, separados por tabuladores.
entradas() { find "$dir/entradas" -type f -mmin -1440 -exec cat {} + 2>/dev/null | LC_ALL=C sort -r | head -20; }
sin_hora() { cut -f2- | LC_ALL=C sort; }

publicar() {
  local cuerpo numero comentario error
  cuerpo="Lo que tengo entre manos en este repo. Lo actualiza solo el plugin [avisos-ia](https://github.com/jlopez994/agent-plugins/tree/main/plugins/avisos-ia).
\`\`\`
${1:-(nada ahora mismo)}
\`\`\`"
  numero=$(leer numero)
  comentario=$(leer comentario)
  # El comentario es de un issue concreto: si el bueno es otro, hace falta uno nuevo.
  if [ -n "$comentario" ] && [ "$numero" = "${comentario%%/*}" ]; then
    error=$(gh api -X PATCH "repos/$repo/issues/comments/${comentario#*/}" -f body="$cuerpo" --silent 2>&1) && return 0
    case $error in *"HTTP 404"*) rm -f "$dir/comentario" ;; esac
    return 1
  fi
  [ -n "$1" ] || return 0
  if [ -z "$numero" ]; then
    gh label create en-curso-ia -R "$repo" --color C5DEF5 --description "En qué anda cada uno (plugin avisos-ia)" >/dev/null 2>&1
    numero=$(gh api "repos/$repo/issues" -f title="En curso (plugin avisos-ia)" -f "labels[]=en-curso-ia" --jq .number \
      -f body="Aquí apunta el plugin [avisos-ia](https://github.com/jlopez994/agent-plugins/tree/main/plugins/avisos-ia) en qué rama y qué ficheros está trabajando cada persona, para que su IA avise a las demás si tocan lo mismo. Está cerrado a propósito, para no molestar. No hace falta contestar.") || return 1
    gh api -X PATCH "repos/$repo/issues/$numero" -f state=closed --silent 2>/dev/null
    guardar numero "$numero"
  fi
  comentario=$(gh api "repos/$repo/issues/$numero/comments" -f body="$cuerpo" --jq .id) || return 1
  guardar comentario "$numero/$comentario"
}

while :; do
  ahora=$(date +%s)
  ultima=$(leer publicado)
  hace=$((ahora - ${ultima:-0}))
  actual=$(entradas)
  # Igual que lo publicado: solo se refresca la hora, y como mucho cada diez minutos.
  if [ "$(printf '%s\n' "$actual" | sin_hora)" = "$(leer ultimo)" ] && { [ -z "$actual" ] || [ "$hace" -lt $((espera * 10)) ]; }; then
    exit 0
  fi
  if [ "$hace" -lt "$espera" ]; then
    sleep $((espera - hace))
    actual=$(entradas)
  fi
  publicar "$actual" || exit 0
  guardar publicado "$(date +%s)"
  printf '%s\n' "$actual" | sin_hora > "$dir/ultimo"
done
