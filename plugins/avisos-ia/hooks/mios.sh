# shellcheck shell=bash
# Qué está cambiando esta sesión que los demás aún no tienen. Lo carga avisos.sh, que pone raiz, curso y estado.

g() { git -C "$raiz" -c core.quotePath=false -c diff.autoRefreshIndex=false "$@" 2>/dev/null; }
existe() { g rev-parse --verify -q "$1" >/dev/null; }

cabeza=$(g rev-parse --verify -q HEAD)
rama=$(g branch --show-current)
rama=${rama:-${cabeza:0:7}}
# Con qué nombre se sube, que casi siempre es el mismo.
remota=$(g rev-parse --abbrev-ref '@{push}')
case $remota in origin/*) remota=${remota#origin/} ;; *) remota=$rama ;; esac
# La rama a la que va mi PR, si hay uno abierto y solo lleva commits míos. Lo dice GitHub en cada consulta.
pr=$curso/pr-${remota//\//_}
# Con qué correo firma git mis commits, entre < y >. Puede no estar en user.email; y sin user.name, git no lo dice.
firma=$(g var GIT_COMMITTER_IDENT) || firma="<$(g config user.email)>"
firma=${firma#*<}
firma="<${firma%%>*}>"

# Deja en referencia la rama de la que sale mi trabajo y en ajeno lo que ya tienen los demás. Con un PR mío abierto, todo lo que lleva
# es mío hasta que se fusione. Sin él, la rama puede ser de todos (main, Testing…): solo es mío lo que he hecho yo y no he subido.
situar() {
  local sigue
  referencia=$(cat "$pr" 2>/dev/null)
  if [ -n "$referencia" ] && existe "origin/$referencia"; then
    ajeno=("origin/$referencia") hechos_por=()
    return
  fi
  ajeno=(--remotes=origin) hechos_por=(--fixed-strings "--committer=$firma")
  sigue=$(g rev-parse --abbrev-ref '@{upstream}')
  for referencia in "$remota" "${sigue#origin/}" "$(g rev-parse --abbrev-ref origin/HEAD | sed 's#^origin/##')" main master ''; do
    [ -z "$referencia" ] || ! existe "origin/$referencia" || break
  done
}

# Tras fusionar un PR con squash, lo suyo ya está en la otra rama aunque sus commits no.
fusionada=$(cat "$estado/fusionada" 2>/dev/null)
[ -z "$fusionada" ] || g merge-base --is-ancestor "$fusionada" HEAD || fusionada=

mis_ficheros() {
  situar
  {
    g diff --name-only HEAD
    g ls-files --others --exclude-standard
    # Sin ninguna rama subida que conocer, sería toda la historia.
    [ -z "$referencia" ] || g log --no-merges ${hechos_por[@]+"${hechos_por[@]}"} --name-only --format= HEAD --not ${fusionada:+"$fusionada"} "${ajeno[@]}"
  } | sed '/^$/d' | LC_ALL=C sort -u | head -60
}
