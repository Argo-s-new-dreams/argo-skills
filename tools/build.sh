#!/usr/bin/env bash
# Genera i pacchetti di release in dist/ a partire da skills/ e copilot/.
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT="$PWD"; DIST="$ROOT/dist"; TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
rm -rf "$DIST"; mkdir -p "$DIST"

# Controllo: niente indirizzi reali (ammessi solo loopback, 0.0.0.0 e 192.0.2.x di documentazione)
if grep -rnoE '\b[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\b' skills copilot \
   | grep -vE ':(127\.0\.0\.1|0\.0\.0\.0|192\.0\.2\.[0-9]+)$'; then
  echo "ERRORE: trovato un indirizzo IP non segnaposto (vedi sopra)" >&2; exit 1
fi

for SK in skills/*/; do
  N="$(basename "$SK")"
  [ -f "$SK/SKILL.md" ] || { echo "ERRORE: $SK senza SKILL.md" >&2; exit 1; }
  # Ogni .ps1 deve avere la copia .ps1.txt identica
  for P in "$SK"scripts/*.ps1; do
    [ -e "$P" ] || continue
    cmp -s "$P" "$P.txt" || { echo "ERRORE: $P e $P.txt sono diversi" >&2; exit 1; }
  done
  # 1) Claude: la cartella della skill così com'è
  (cd skills && zip -q -r -X "$DIST/$N-skill.zip" "$N" -x '*.DS_Store')
  # 2) Copilot Studio: SKILL.md alla radice, senza .ps1 (resta il .ps1.txt)
  (cd "$SK" && zip -q -r -X "$DIST/$N-copilot-studio.zip" . -x '*.ps1' -x '*.DS_Store')
done

# 3) Agenti dichiarativi: guida + appPackage con dentro le skill citate dal manifest
for AG in copilot/*/; do
  A="$(basename "$AG")"; W="$TMP/$A"; mkdir -p "$W"
  cp -r "$AG"appPackage "$W/appPackage"
  cp "$AG"LEGGIMI.md "$W/LEGGIMI-copilot.md"
  mkdir -p "$W/appPackage/skills"
  for F in $(grep -oE '"folder": *"\./skills/[^"]+"' "$W/appPackage/declarativeAgent.json" | sed -E 's/.*skills\/([^"]+)"/\1/'); do
    [ -d "skills/$F" ] || { echo "ERRORE: il manifest di $A cita la skill $F, che non esiste" >&2; exit 1; }
    cp -r "skills/$F" "$W/appPackage/skills/$F"
  done
  (cd "$W" && zip -q -r -X "$DIST/$A-copilot.zip" . -x '*.DS_Store')
done

ls -l "$DIST"
