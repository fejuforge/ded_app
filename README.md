# Progetto 1

MVP Flutter per gestire una singola scheda personaggio D&D 3.5.

## Scopo

- una sola scheda personaggio persistente
- razze configurabili via JSON: `Umano`, `Orco`
- classi configurabili via JSON: `Guerriero`, `Ladro`
- abilita configurabili via JSON
- dati del personaggio salvati localmente in `character.json`

## Struttura

- `assets/config/races.json`
- `assets/config/classes.json`
- `assets/config/skills.json`
- `lib/models`
- `lib/repositories`
- `lib/services`
- `lib/screens`

## Note

Le configurazioni di razza, classe e abilita sono esterne al codice. La logica di calcolo resta nell'app.
