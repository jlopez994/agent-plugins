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
antes=$(date +%s); s=$(AVISOS_IA_ESPERA=6 hook "$tmp/repo" lento); despues=$(date +%s)
if [ $((despues - antes)) -lt 4 ]; then echo "ok   el hook no espera a que se publique"; else echo "MAL  el hook ha tardado $((despues - antes)) s"; fallos=1; fi
sleep 5
calla "al acabar el turno no dice nada" "$(hook "$tmp/repo" p1 Stop)"
publica "pero actualiza su referencia" "PATCH repos/acme/web/git/refs/avisos-ia/ana/"
dice "con lo nuevo" "$(cat "$CUERPO")" "src/tercero.ts"
sleep 1.2; nuevo_repo "$tmp/repo2"; hook "$tmp/repo2" p2 >/dev/null; sleep 0.8
dice "junta las carpetas de la misma máquina" "$(grep -c 'fix/login' "$CUERPO")" "2"
no_dice "sin publicar dónde están" "$(cat "$CUERPO")" "$(basename "$tmp")"
sleep 1.2; rm "$tmp/repo2/src/nuevo año.ts"; git -C "$tmp/repo2" switch -q --detach origin/main; hook "$tmp/repo2" p2b >/dev/null; sleep 0.8
dice "y quita la que ya no tiene nada, aunque lo diga otra sesión" "$(grep -c 'fix/login' "$CUERPO")" "1"
sleep 1.2; nuevo_repo "$tmp/repo3"; hook "$tmp/repo3" p10 >/dev/null; sleep 0.8
dice "otra carpeta más" "$(grep -c 'fix/login' "$CUERPO")" "2"
sleep 1.2; rm -rf "$tmp/repo3"; echo w > "$tmp/repo/src/sexto.ts"; hook "$tmp/repo" p1 >/dev/null; sleep 0.8
dice "deja de contar si se borra" "$(grep -c 'fix/login' "$CUERPO")" "1"
maquina=$CLAUDE_PLUGIN_DATA/en-curso/maquina; antes=$(cat "$maquina"); touch -t 202001010000 "$maquina"
hook "$tmp/repo" p5 >/dev/null
dice "la limpieza no cambia de máquina" "$(cat "$maquina" 2>/dev/null)" "$antes"
sleep 1.2; git -C "$tmp/repo" config avisos-ia.en-curso no; : > "$LLAMADAS"; touch "$RESPUESTA.sin-red"
hook "$tmp/repo" p1 >/dev/null
publica "si lo desactivas, borra lo de todas sus sesiones" "DELETE repos/acme/web/git/refs/avisos-ia/ana/"
no_dice "y no publica más" "$(cat "$LLAMADAS")" "git/blobs"
sleep 1.2; rm "$RESPUESTA.sin-red"; : > "$LLAMADAS"
hook "$tmp/repo" p1 >/dev/null
publica "si no se pudo borrar, lo reintenta" "DELETE repos/acme/web/git/refs/avisos-ia/ana/"
git -C "$tmp/repo" config --unset avisos-ia.en-curso
sleep 1.2; : > "$LLAMADAS"; hook "$tmp/repo" p6 >/dev/null
publica "vuelve a publicar si lo activas" "git/blobs"
sleep 1.2; privado=false; respuesta; : > "$LLAMADAS"; echo z > "$tmp/repo/src/quinto.ts"; touch "$RESPUESTA.sin-red"
hook "$tmp/repo" p3 >/dev/null
publica "si el repo pasa a público, retira lo suyo" "DELETE repos/acme/web/git/refs/avisos-ia/ana/"
sleep 1.2; rm "$RESPUESTA.sin-red"; : > "$LLAMADAS"; hook "$tmp/repo" p3 >/dev/null
publica "y lo reintenta hasta que conste" "DELETE repos/acme/web/git/refs/avisos-ia/ana/"
sleep 1.2; privado=true; respuesta; hook "$tmp/repo" p7 >/dev/null; sleep 0.8
permiso=READ; respuesta; hook "$tmp/repo" p9 >/dev/null
dice "sin permiso no olvida quién soy" "$(cat "$CLAUDE_PLUGIN_DATA/en-curso/acme-web/yo")" "ana"
sleep 1.2; permiso=WRITE equipo=$para_ana; respuesta; : > "$LLAMADAS"; touch "$RESPUESTA.sin-red"; hook "$tmp/repo" p8 >/dev/null
publica "también si se queda sin nadie más" "DELETE repos/acme/web/git/refs/avisos-ia/ana/"
calla "y borra lo apuntado, aunque aún no se haya podido retirar" "$(ls "$CLAUDE_PLUGIN_DATA/en-curso/acme-web/entradas")"
sleep 1.2; rm "$RESPUESTA.sin-red"; : > "$LLAMADAS"; hook "$tmp/repo" p8 >/dev/null
publica "y la misma sesión lo reintenta" "DELETE repos/acme/web/git/refs/avisos-ia/ana/"
equipo='[{"login":"ana"},{"login":"luis"}]' privado=false; respuesta
sleep 1.2; : > "$LLAMADAS"; hook "$tmp/repo" p3 >/dev/null; sleep 0.8
no_dice "y ya no comparte nada" "$(cat "$LLAMADAS")" "git/"
exit "$fallos"
