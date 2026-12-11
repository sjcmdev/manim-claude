# Graf wiedzy o Manimie

Baza 532 reguł o Manimie (jak działają animacje, updatery, timing, czym różni się CE od GL).
Zadajesz pytanie, dostajesz listę reguł.

## 1. Uruchom

Potrzebny jest tylko Docker Desktop (włączony).

```sh
cd knowledge-graph
./init.sh
```

## 2. Pytaj

```sh
./ask.sh                                          # lista gotowych pytań
./ask.sh concept '{"concept": "ValueTracker"}'    # wszystkie reguły o danym API
./ask.sh rule '{"id": "R-TL-028"}'                # jedna reguła ze szczegółami
```

Albo w przeglądarce: <http://127.0.0.1:7474> (bez logowania).

## 3. Zatrzymaj

```sh
docker compose down
```

## Gdy coś nie działa

- **„Docker nie działa”**: włącz Docker Desktop.
- **Port zajęty** (np. działa graf z `manim_test`):
  `KG_HTTP_PORT=7475 KG_BOLT_PORT=7688 ./init.sh`

## Skąd są dane

`seed.cypher` to kopia `informant/rules.cypher` z repozytorium `manim_test` (commit `ac922c8`).
Aktualizacja: skopiuj nowszy plik na miejsce `seed.cypher`, potem `docker compose down` i
`./init.sh`.
