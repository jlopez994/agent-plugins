#!/usr/bin/env bash
# shellcheck source=comun.sh
. "$(dirname "$0")/comun.sh"

echo "== publicar en qué ando"
respuesta
hook "$tmp/repo" p1 >/dev/null
publica "crea la etiqueta" "label create en-curso-ia -R acme/web"
publica "y el issue, cerrado" "PATCH repos/acme/web/issues/31 -f state=closed"
publica "con un comentario propio" "repos/acme/web/issues/31/comments"
dice "que dice rama y ficheros" "$(cat "$CUERPO")" $'\tfix/login\tsrc/login.ts\tsrc/nuevo año.ts'
sleep 1.2; : > "$LLAMADAS"
hook "$tmp/repo" p1 >/dev/null; sleep 0.6
no_dice "si nada cambia, no publica" "$(cat "$LLAMADAS")" "repos/acme/web/issues"
echo x > "$tmp/repo/src/tercero.ts"
calla "al acabar el turno no dice nada" "$(hook "$tmp/repo" p1 Stop)"
publica "pero edita su comentario" "PATCH repos/acme/web/issues/comments/555"
dice "con lo nuevo" "$(cat "$CUERPO")" "src/tercero.ts"
sleep 1.2; nuevo_repo "$tmp/repo2"; hook "$tmp/repo2" p2 >/dev/null; sleep 0.8
dice "junta las sesiones de la misma máquina" "$(grep -c 'fix/login' "$CUERPO")" "2"
sleep 1.2; rm "$tmp/repo2/src/nuevo año.ts"; git -C "$tmp/repo2" switch -q --detach origin/main; hook "$tmp/repo2" p2 >/dev/null; sleep 0.8
dice "y quita la que ya no tiene nada" "$(grep -c 'fix/login' "$CUERPO")" "1"
echo "31/404" > "$CLAUDE_PLUGIN_DATA/en-curso/acme-web/comentario"; sleep 1.2; echo y > "$tmp/repo/src/cuarto.ts"; hook "$tmp/repo" p1 Stop; sleep 0.8
: > "$LLAMADAS"; hook "$tmp/repo" p1 >/dev/null
publica "si alguien borra el comentario, hace otro" "repos/acme/web/issues/31/comments"
sleep 1.2; privado=false; respuesta; : > "$LLAMADAS"; echo z > "$tmp/repo/src/quinto.ts"
hook "$tmp/repo" p3 >/dev/null; sleep 0.8
no_dice "en un repo público no publica" "$(cat "$LLAMADAS")" "repos/acme/web/issues"
privado=true; respuesta; git -C "$tmp/repo" config avisos-ia.en-curso no; : > "$LLAMADAS"
hook "$tmp/repo" p4 >/dev/null; sleep 0.8
no_dice "ni si lo has desactivado" "$(cat "$LLAMADAS")" "repos/acme/web/issues"
git -C "$tmp/repo" config --unset avisos-ia.en-curso
exit "$fallos"
