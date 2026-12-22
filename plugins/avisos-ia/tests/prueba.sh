#!/usr/bin/env bash
# Todas las pruebas del plugin, a la vez.
cd "$(dirname "$0")" || exit 1
bash avisos.sh & uno=$!
bash en-curso.sh & dos=$!
fallos=0
wait "$uno" || fallos=1
wait "$dos" || fallos=1
[ "$fallos" = 0 ] && echo "Todo bien."
exit "$fallos"
