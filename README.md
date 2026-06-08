# windsurf-claude-port

Port wybranych skilli i hooków z [Claude Code](https://claude.com/claude-code) do **Windsurf / Devin Desktop** (Cascade).

## Zawartość

```
.windsurf/
├── hooks.json                  # rejestruje hook post_write_code
├── hooks/plan-companion.sh     # auto-generuje PROGRESS.md + PROGRESS-PROMPT.md gdy powstaje PLAN.md
└── workflows/
    ├── implement-plan.md       # /implement-plan — realizuje aktualny etap z PLAN.md/PROGRESS.md
    ├── just-do-it.md           # /just-do-it — wykonaj natychmiast bez planowania
    └── edit.md                 # /edit — zredaguj prompt, pokaż obie wersje, wykonaj wybraną
```

## Workflows

Wywoływane w Cascade przez `/<nazwa>`:

| Komenda | Opis |
|---------|------|
| `/implement-plan` | Wczytuje `PLAN.md` + `PROGRESS.md` + `PROGRESS-PROMPT.md`, realizuje aktualny etap, aktualizuje postęp |
| `/just-do-it <zadanie>` | Wykonuje natychmiast, bez trybu planowania |
| `/edit <prompt>` | Redaguje prompt na precyzyjniejszy, pokazuje oryginał vs wersję, wykonuje zaakceptowaną |

## Hook `plan-companion`

Podpięty pod `post_write_code`. Gdy agent zapisze plik kończący się na `PLAN.md`:

1. tworzy `PROGRESS.md` (szablon — tylko jeśli nie istnieje),
2. regeneruje `PROGRESS-PROMPT.md` z sekcji `## Etap 1` planu.

Filtr ścieżki jest w skrypcie (Windsurf nie ma matchera w `hooks.json`) — dla pozostałych plików hook kończy się natychmiast z kodem 0.

## Instalacja

1. Skopiuj katalog `.windsurf/` do roota swojego repo (poziom workspace).
2. Nadaj uprawnienia: `chmod +x .windsurf/hooks/plan-companion.sh`
3. Upewnij się, że `jq` jest w `PATH` (wymagane przez hook).

Dla instalacji globalnej (user-level) przenieś wpis do user-owego `hooks.json` Windsurf i użyj **ścieżki absolutnej** do skryptu.

## Uwagi o przenośności (Claude Code → Windsurf)

- **Skille → workflows**: prompt 1:1, ale Windsurf nie podstawia `$ARGUMENTS` — tekst po `/nazwa` trafia jako kontekst.
- **Hook payload**: `post_write_code` przekazuje JSON na stdin z polami `agent_action_name` i `tool_info.file_path` (odpowiedniki `tool_name` / `tool_input.file_path` z Claude Code).
- **`/edit` tylko ręcznie**: auto-redakcja każdego promptu jest niemożliwa — hook `pre_user_prompt` w Windsurf potrafi tylko **zablokować/obserwować** prompt, nie zmodyfikować go.

## Licencja

MIT
