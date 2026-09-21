# Graf wiedzy o Manimie

Neo4j z 532 regułami o Manimie (ManimCE, ManimGL): jak działają animacje, updatery, timing,
co zmieniło nazwę między wersjami, co czemu przeczy. Zamiast przeszukiwać markdown grepem,
pytasz graf i dostajesz identyfikatory reguł z jednozdaniowym opisem.

Graf nie jest budowany w tym repozytorium. `seed.cypher` to kopia `informant/rules.cypher`
z repozytorium `manim_test` (commit `ac922c8`, 2026-09-18): wyciąg samej wiedzy, bez źródeł,
dowodów i cytatów z kodu.

## Wymagania

Docker z Compose v2 (`docker compose version`). Nic więcej: `cypher-shell` działa w kontenerze.

## Start

```sh
cd knowledge-graph
docker compose up -d --wait     # uruchamia Neo4j, ładuje seed.cypher, wraca po załadowaniu (~15 s)
./ask.sh                        # lista gotowych zapytań
./ask.sh concept '{"concept": "ValueTracker"}'
```

Przeglądarka Neo4j: <http://127.0.0.1:7474>, bez logowania (w polu połączenia
`bolt://127.0.0.1:7687`, uwierzytelnianie „No authentication”).

Zatrzymanie: `docker compose down`. Każde `up` po `down` czyści bazę i ładuje seed od nowa, więc
zmiany wprowadzone ręcznie w bazie nie przetrwają restartu.

Jeśli porty 7474/7687 są zajęte (np. przez graf z `manim_test`, który używa tych samych),
podaj inne:

```sh
KG_HTTP_PORT=7475 KG_BOLT_PORT=7688 docker compose up -d --wait
```

## Pytanie grafu

`./ask.sh <nazwa>` uruchamia zapytanie z `queries.cypher` z jego domyślnymi parametrami,
`./ask.sh <nazwa> '<json>'` z własnymi:

```sh
./ask.sh rule '{"id": "R-TL-028"}'                         # jedna reguła ze wszystkimi powiązaniami
./ask.sh concept '{"concept": "LaggedStart"}'              # wszystkie reguły o danym API
./ask.sh renamed-showcreation '{"old": "ShowCreation"}'    # łańcuch zmian nazw
./ask.sh lag-ratio-by-flavor '{"concept": "run_time"}'     # CE kontra GL dla jednego pojęcia
```

Nowe zapytanie to nowy blok w `queries.cypher` z nagłówkami `// name:`, `// question:` i
`// params:`, zakończony średnikiem. Jednorazowe zapytanie bez zapisywania:

```sh
docker compose exec -T neo4j cypher-shell --format plain \
  "MATCH (r:Divergence) RETURN r.id, r.statement LIMIT 5"
```

Z Pythona: sterownik `neo4j`, adres `bolt://127.0.0.1:7687`, `auth=None`.

## Schemat

Węzły:

- `(:Rule {id, statement, kind, verified, lessons})`: `id` w postaci `R-TL-028`;
  `kind` to `practice`, `recipe` albo brak; `verified` to notatka z weryfikacji albo brak
  (19 reguł ma `audit`). Reguła opisująca różnicę CE/GL ma dodatkowo etykietę `:Divergence`.
- `(:Concept {name, leaf})`: API albo pojęcie, np. `name: "Mobject.add_updater"`,
  `leaf: "add_updater"`. Szukaj po `leaf`.
- `(:Flavor {name})`: `ManimCE`, `ManimGL`, `manimlib-cairo`, `plugin`.
- `(:Meta {key: "informant-rules", digest})`: znacznik, że seed załadował się do końca.

Relacje:

| relacja | znaczenie |
|---|---|
| `(Rule)-[:APPLIES_TO {min_v, max_v}]->(Flavor)` | wersje jako liczby: 0.21.0 = 2100, `null` = bez ograniczenia |
| `(Rule)-[:MENTIONS {in_title}]->(Concept)` | `in_title: true`, gdy pojęcie jest w tytule reguły |
| `(Rule)-[:SUPERSEDES]->(Rule)` | nowsza reguła zastępuje starszą |
| `(Rule)-[:SUPERSEDED_BY]->(Concept)` | opisane API zastąpiono innym |
| `(Concept)-[:RENAMED_TO]->(Concept)` | zmiana nazwy, np. `ShowCreation` → `Create` |
| `(Rule)-[:DUPLICATES]->(Rule)` | ta sama treść, wystarczy przeczytać jedną |
| `(Rule)-[:CONTRADICTS {winner}]->(Rule)` | sprzeczność; `winner` wskazuje regułę, która obowiązuje |

## Aktualizacja seeda

Źródło reguł jest utrzymywane w `manim_test`. Nowa wersja to ponowne skopiowanie pliku
i przeładowanie:

```sh
cp ../../manim_test/informant/rules.cypher seed.cypher
docker compose up -d --wait --force-recreate seed
./ask.sh divergence-succession   # szybki test, że graf odpowiada
```

Zaktualizuj też commit źródłowy w drugim akapicie tego pliku.
