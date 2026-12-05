#!/usr/bin/env bash
# Usage : classify-risk.sh [base]   (défaut : integration_branch de .forge/config.yml)
# Classe le diff courant selon .forge/risk.yml : la classe la plus haute touchée gagne.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
base="${1:-origin/$(grep -E '^integration_branch:' .forge/config.yml | awk '{print $2}')}"
files="$(git diff --name-only "$base"...HEAD; git diff --name-only; git diff --name-only --cached; git ls-files --others --exclude-standard)"
[ -z "$files" ] && { echo "faible"; exit 0; }
rank() { case "$1" in critique) echo 4;; eleve) echo 3;; moyen) echo 2;; *) echo 1;; esac; }
best="faible"; why=""
while IFS= read -r f; do
  [ -z "$f" ] && continue
  cls="moyen"  # défaut : tout code non listé est moyen
  matched=""
  for c in critique eleve faible; do
    while IFS= read -r pat; do
      [ -z "$pat" ] && continue
      # shellcheck disable=SC2053
      if [[ "$f" == $pat ]]; then cls="$c"; matched="$pat"; break 2; fi
    done < <(awk -v c="$c" '$0 ~ "^"c":" {flag=1; next} /^[a-z]+:/ {flag=0} flag && /^[[:space:]]*-[[:space:]]/ {sub(/^[[:space:]]*-[[:space:]]*/,""); gsub(/"/,""); print}' .forge/risk.yml)
  done
  if [ "$(rank "$cls")" -gt "$(rank "$best")" ]; then best="$cls"; why="$f${matched:+ ($matched)}"; fi
done <<<"$(sort -u <<<"$files")"
echo "$best"
[ -n "$why" ] && echo "  déterminé par : $why" >&2
exit 0
