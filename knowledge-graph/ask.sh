#!/bin/sh
# Uruchamia nazwane zapytanie z queries.cypher na działającym grafie.
#   ./ask.sh                 lista zapytań
#   ./ask.sh <nazwa>         zapytanie z domyślnymi parametrami
#   ./ask.sh <nazwa> '<json>' zapytanie z własnymi parametrami, np. '{"concept": "Transform"}'
set -eu
cd "$(dirname "$0")"

if [ $# -eq 0 ]; then
  awk '/^\/\/ name:/ {n=$3} /^\/\/ question:/ {sub(/^\/\/ question: /, ""); printf "%-32s %s\n", n, $0}' queries.cypher
  exit 0
fi

block=$(awk -v n="$1" '
  /^\/\/ name:/ {on = ($3 == n)}
  on && !/^\/\// && NF {print}
  on && /;$/ {exit}' queries.cypher)
[ -n "$block" ] || { echo "nie ma zapytania: $1 (./ask.sh wypisuje listę)" >&2; exit 1; }

params=${2:-$(awk -v n="$1" '/^\/\/ name:/ {on = ($3 == n)} on && /^\/\/ params:/ {sub(/^\/\/ params: /, ""); print; exit}' queries.cypher)}
# JSON -> mapa Cypher: klucze bez cudzysłowów.
params=$(printf '%s' "$params" | sed -E 's/"([A-Za-z_][A-Za-z0-9_]*)"[[:space:]]*:/\1:/g')

printf ':param %s\n%s\n' "$params" "$block" |
  docker compose exec -T neo4j cypher-shell --format plain
