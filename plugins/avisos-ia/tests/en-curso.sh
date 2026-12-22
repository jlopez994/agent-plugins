#!/usr/bin/env bash
# shellcheck source=comun.sh
. "$(dirname "$0")/comun.sh"

echo "== publicar en qué ando"
respuesta
hook "$tmp/repo" p1 >/dev/null
publica "crea su referencia" "git/refs -f ref=refs/avisos-ia/ana/"
dice "que dice rama y ficheros" "$(cat "$CUERPO")" $'\tfix/login\tsrc/login.ts\tsrc/nuevo año.ts'
no_dice "sin crear issues" "$(cat "$LLAMADAS")" "issues -f"
sleep 1.2; : > "$LLAMADAS"
hook "$tmp/repo" p1 >/dev/null; sleep 0.6
no_dice "si nada cambia, no publica" "$(cat "$LLAMADAS")" "git/blobs"
echo x > "$tmp/repo/src/tercero.ts"
calla "al acabar el turno no dice nada" "$(hook "$tmp/repo" p1 Stop)"
publica "pero actualiza su referencia" "PATCH repos/acme/web/git/refs/avisos-ia/ana/"
dice "con lo nuevo" "$(cat "$CUERPO")" "src/tercero.ts"
sleep 1.2; nuevo_repo "$tmp/repo2"; hook "$tmp/repo2" p2 >/dev/null; sleep 0.8
dice "junta las sesiones de la misma máquina" "$(grep -c 'fix/login' "$CUERPO")" "2"
sleep 1.2; rm "$tmp/repo2/src/nuevo año.ts"; git -C "$tmp/repo2" switch -q --detach origin/main; hook "$tmp/repo2" p2 >/dev/null; sleep 0.8
dice "y quita la que ya no tiene nada" "$(grep -c 'fix/login' "$CUERPO")" "1"
sleep 1.2; git -C "$tmp/repo" config avisos-ia.en-curso no; : > "$LLAMADAS"
hook "$tmp/repo" p1 >/dev/null
publica "si lo desactivas, borra la suya" "DELETE repos/acme/web/git/refs/avisos-ia/ana/"
no_dice "y no publica más" "$(cat "$LLAMADAS")" "git/blobs"
git -C "$tmp/repo" config --unset avisos-ia.en-curso
sleep 1.2; privado=false; respuesta; : > "$LLAMADAS"; echo z > "$tmp/repo/src/quinto.ts"
hook "$tmp/repo" p3 >/dev/null; sleep 0.8
no_dice "en un repo público no publica" "$(cat "$LLAMADAS")" "git/"
exit "$fallos"
