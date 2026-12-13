#!/usr/bin/env bash
# PreToolUse-Hook fuer Bash: prueft vor "git commit" auf Secrets und fuehrt Lint aus.
# Exit 2 = blockiert den Commit (Meldung geht an Claude). Ohne Android-SDK wird Lint uebersprungen.
cmd=$(jq -r '.tool_input.command // ""' 2>/dev/null)
case "$cmd" in *"git commit"*) ;; *) exit 0 ;; esac
cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0

bad=$(git diff --cached --name-only | grep -Ei '(^|/)(keystore\.properties|local\.properties)$|\.(jks|keystore)$|service-account.*\.json$')
if [ -n "$bad" ]; then
  echo "Commit blockiert: Secret-Dateien sind gestaged:" >&2
  echo "$bad" >&2
  exit 2
fi

if [ -n "$ANDROID_HOME$ANDROID_SDK_ROOT" ] || [ -f local.properties ]; then
  if ! out=$(bash gradlew lintDebug -q 2>&1); then
    echo "Commit blockiert: lintDebug fehlgeschlagen:" >&2
    echo "$out" | tail -40 >&2
    exit 2
  fi
fi
exit 0
