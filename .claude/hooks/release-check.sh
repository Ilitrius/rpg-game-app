#!/usr/bin/env bash
# PreToolUse-Hook fuer Bash: vor "bundleRelease" pruefen, ob die Version schon gebaut wurde (dist/) 
# Bereits gebaut -> Rueckfrage (ask); fehlende Release Notes -> blockiert (exit 2).
cmd=$(jq -r '.tool_input.command // ""' 2>/dev/null)
case "$cmd" in *bundleRelease*) ;; *) exit 0 ;; esac
cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0
f=app/build.gradle.kts
ask() { jq -n --arg r "$1" '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:"ask",permissionDecisionReason:$r}}'; exit 0; }
name=$(grep -oE 'appVersionName = "[^"]+"' $f | cut -d'"' -f2)
for l in de en; do
  n=app/src/main/assets/release-notes/$name.$l.txt
  [ -s $n ] || { echo "Build blockiert: Release Notes fehlen oder sind leer: $n" >&2; exit 2; }
done
ls dist/Idle-RPG-$name-release.* >/dev/null 2>&1 && ask "dist/ enthaelt schon $name. Vor jedem Upload Version erhoehen. Trotzdem bauen?"
exit 0
