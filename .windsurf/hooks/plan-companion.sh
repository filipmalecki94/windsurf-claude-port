#!/bin/bash
# Windsurf post_write_code hook: when PLAN.md is written, auto-generate
# PROGRESS.md and PROGRESS-PROMPT.md next to it.
#
# Port skryptu z Claude Code (PostToolUse/Write). Różnice payloadu Windsurf:
#   .tool_name            -> .agent_action_name
#   .tool_input.file_path -> .tool_info.file_path
# Windsurf nie ma matchera w hooks.json — hook odpala się na KAŻDY write code,
# więc filtr "tylko PLAN.md" robimy w skrypcie poniżej.

INPUT=$(cat)

ACTION=$(echo "$INPUT" | jq -r '.agent_action_name // empty')
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_info.file_path // empty')

# Trigger only on post_write_code creating/editing a PLAN.md file
if [ "$ACTION" != "post_write_code" ] || [[ "$FILE_PATH" != */PLAN.md ]]; then
    exit 0
fi

DIR=$(dirname "$FILE_PATH")

# Create PROGRESS.md only if it doesn't already exist
if [ ! -f "$DIR/PROGRESS.md" ]; then
    cat > "$DIR/PROGRESS.md" << 'EOF'
# Progress

## ✅ Zrobione
<!-- Lista ukończonych etapów i zadań -->

## ⏭️ Pominięte
<!-- Lista pominiętych elementów wraz z uzasadnieniem -->

## 📋 Aktualny etap
Etap 1
EOF
fi

# Always regenerate PROGRESS-PROMPT.md when PLAN.md is (re)written
PLAN_CONTENT=$(cat "$FILE_PATH")

# Extract summary (first heading + paragraph) and Etap 1 section from plan
PLAN_SUMMARY=$(echo "$PLAN_CONTENT" | awk '/^# /{if(found) exit; found=1} found{print}' | head -20)
ETAP1_CONTENT=$(echo "$PLAN_CONTENT" | awk '/^## Etap 1/{found=1} found && /^## Etap [2-9]/{exit} found{print}')

cat > "$DIR/PROGRESS-PROMPT.md" << HEREDOC
# Prompt dla agenta — Etap 1

## Co robimy

$PLAN_SUMMARY

Pełny plan z opisem wszystkich etapów: \`PLAN.md\` (przeczytaj w razie potrzeby).

## Etap 1 — do zrealizowania teraz

$ETAP1_CONTENT

## Twoje zadanie

1. Zrealizuj **Etap 1** zgodnie z opisem powyżej.
2. Po ukończeniu edytuj plik \`PROGRESS.md\`:
   - **Zrobione** — co zostało zrealizowane w tym etapie
   - **Pominięte** — co pominąłeś i dlaczego
   - **Aktualny etap** — zmień na "Etap 2"
3. Nadpisz \`PROGRESS-PROMPT.md\` nowym promptem dla Etapu 2 (skopiuj ten szablon, zmień numer etapu i dostosuj opis zadania).

## Uwagi
- Trzymaj się zakresu etapu — nie rób z góry kolejnych kroków
- Jeśli coś jest niejasne w planie, zapytaj przed realizacją
HEREDOC

echo "✅ Utworzono PROGRESS.md i PROGRESS-PROMPT.md w $DIR" >&2
