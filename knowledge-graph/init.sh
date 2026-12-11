#!/bin/sh
# Uruchamia graf wiedzy: Neo4j w Dockerze, załadowany z seed.cypher.
set -eu
cd "$(dirname "$0")"

command -v docker >/dev/null || { echo "Brak Dockera. Zainstaluj Docker Desktop." >&2; exit 1; }
docker info >/dev/null 2>&1 || { echo "Docker nie działa. Uruchom Docker Desktop i spróbuj ponownie." >&2; exit 1; }

echo "Uruchamiam Neo4j i ładuję reguły..."
docker compose up -d --wait

rules=$(docker compose exec -T neo4j cypher-shell --format plain "MATCH (r:Rule) RETURN count(r)" | tail -1)
echo
echo "Gotowe: $rules reguł w grafie."
echo "Przeglądarka:  http://127.0.0.1:${KG_HTTP_PORT:-7474}"
echo "Zapytania:     ./ask.sh"
echo "Zatrzymanie:   docker compose down"
