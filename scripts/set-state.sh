#!/usr/bin/env bash
# Usage : set-state.sh <issue> <etat>   (etat sans préfixe, ex. en-cours)
# Remplace le label etat:* de l'issue. Met aussi à jour le champ Status du
# GitHub Project si FORGE_PROJECT_NUMBER est défini (meilleur effort).
set -euo pipefail
issue="$1"; state="$2"
current="$(gh issue view "$issue" --json labels --jq '.labels[].name' | grep '^etat:' || true)"
args=()
for l in $current; do [ "$l" != "etat:$state" ] && args+=(--remove-label "$l"); done
gh issue edit "$issue" "${args[@]}" --add-label "etat:$state" >/dev/null
echo "Issue #$issue → etat:$state"

if [ -n "${FORGE_PROJECT_NUMBER:-}" ]; then
  owner="${FORGE_PROJECT_OWNER:-@me}"
  url="$(gh issue view "$issue" --json url --jq .url)"
  item="$(gh project item-add "$FORGE_PROJECT_NUMBER" --owner "$owner" --url "$url" --format json --jq .id 2>/dev/null || true)"
  pid="$(gh project view "$FORGE_PROJECT_NUMBER" --owner "$owner" --format json --jq .id 2>/dev/null || true)"
  field="$(gh project field-list "$FORGE_PROJECT_NUMBER" --owner "$owner" --format json 2>/dev/null \
    | python3 -c "import json,sys;d=json.load(sys.stdin);f=[x for x in d['fields'] if x['name']=='Status'];print(f[0]['id'] if f else '')" || true)"
  opt="$(gh project field-list "$FORGE_PROJECT_NUMBER" --owner "$owner" --format json 2>/dev/null \
    | python3 -c "import json,sys;d=json.load(sys.stdin);s='$state';f=[x for x in d['fields'] if x['name']=='Status'];o=[x for x in (f[0].get('options',[]) if f else []) if x['name']==s];print(o[0]['id'] if o else '')" || true)"
  if [ -n "$item" ] && [ -n "$pid" ] && [ -n "$field" ] && [ -n "$opt" ]; then
    gh project item-edit --id "$item" --project-id "$pid" --field-id "$field" --single-select-option-id "$opt" >/dev/null && echo "Project → Status: $state"
  else
    echo "(Project non mis à jour : vérifie qu'une option Status nommée « $state » existe)"
  fi
fi
