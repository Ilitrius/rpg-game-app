#!/usr/bin/env bash
# Postet Release Notes (de + en) in den Discord-Kanal #releases per Webhook.
# Nutzung:  tools/discord-release.sh <App> <Version> <notes.de.txt> <notes.en.txt> [--send]
# Ohne --send nur Vorschau (Trockenlauf). Die Webhook-URL kommt aus der Umgebungsvariable
# DISCORD_WEBHOOK_URL und wird NIE ins Repository eingecheckt.
set -euo pipefail
[ $# -ge 4 ] || { sed -n 2,6p "$0"; exit 1; }
app=$1; ver=$2; de=$3; en=$4; send=${5:-}
for f in "$de" "$en"; do [ -s "$f" ] || { echo "Datei fehlt oder leer: $f" >&2; exit 1; }; done

# Discord erlaubt 2000 Zeichen je Nachricht: Kopf + Notes, bei Bedarf gekuerzt.
build() { # $1 Titel, $2 Datei, $3 Hinweiszeile
  local head body
  head="# 🚀 $app $ver"
  body=$(sed -E 's/^(Neu|New|Verbessert|Improved|Korrigiert|Fixed)$/**\1**/' "$2")
  local msg="$head"$'\n\n'"$body"$'\n\n'"$3"
  if [ ${#msg} -gt 1990 ]; then
    local keep=$(( 1990 - ${#head} - ${#3} - 8 ))
    local cut="${body:0:$keep}"; cut="${cut%$'\n'*}"   # an der letzten Zeilengrenze kuerzen
    msg="$head"$'\n\n'"$cut"$'\n…\n\n'"$3"
  fi
  printf '%s' "$msg"
}
m_de=$(build de "$de" "📲 Update über Google Play. Fehler bitte im Bug-Kanal melden.")
m_en=$(build en "$en" "📲 Update via Google Play. Please report bugs in the bug channel.")

post() { # $1 Text
  local payload; payload=$(jq -n --arg c "$1" '{content:$c, allowed_mentions:{parse:[]}}')
  if [ "$send" = "--send" ]; then
    : "${DISCORD_WEBHOOK_URL:?DISCORD_WEBHOOK_URL ist nicht gesetzt}"
    curl -fsS -H 'Content-Type: application/json' -d "$payload" "$DISCORD_WEBHOOK_URL" >/dev/null
    echo "Gesendet (${#1} Zeichen)."
  else
    echo "--- Vorschau (${#1} Zeichen) ---"; printf '%s\n' "$1"
  fi
}
post "$m_de"; post "$m_en"
[ "$send" = "--send" ] || echo "(Trockenlauf. Zum Senden --send anhängen.)"
