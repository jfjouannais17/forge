#!/usr/bin/env bash
# Installe la forge dans le dépôt courant. Idempotent.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
git rev-parse --show-toplevel >/dev/null
cd "$(git rev-parse --show-toplevel)"

echo "== Labels GitHub"
label() { gh label create "$1" --color "$2" --description "$3" --force >/dev/null && echo "  $1"; }
label "etat:besoin"       "ededed" "Idée brute, pas encore spécifiée"
label "etat:spec-review"  "fbca04" "Spec à valider par l'humain"
label "etat:pret"         "0e8a16" "Spec validée, prête pour /forge:run"
label "etat:plan-review"  "fbca04" "Plan technique à valider"
label "etat:en-cours"     "1d76db" "Développement en cours"
label "etat:en-revue"     "5319e7" "Revue de code / sécurité"
label "etat:recette"      "c5def5" "Recette fonctionnelle"
label "etat:pret-a-livrer" "0052cc" "Validé, en attente de merge / mise en prod"
label "etat:livre"        "0e8a16" "Livré en production"
label "risque:faible"     "c2e0c6" "Classe de risque faible"
label "risque:moyen"      "fef2c0" "Classe de risque moyenne"
label "risque:eleve"      "f9d0c4" "Classe de risque élevée"
label "risque:critique"   "b60205" "Classe de risque critique"
label "type:evolution"    "a2eeef" "Nouvelle fonctionnalité ou amélioration"
label "type:bug"          "d73a4a" "Défaut"
label "incident"          "b60205" "Incident de production"
label "idee"              "d4c5f9" "Recommandation issue du run / analytics"
label "forge:auto"        "000000" "Autorise le traitement automatique (niveau N2+)"

echo "== Configuration .forge/"
mkdir -p .forge docs/learnings docs/specs
for f in config.yml risk.yml; do
  if [ -f ".forge/$f" ]; then echo "  .forge/$f existe déjà (conservé)"; else cp "$ROOT/templates/forge/$f" ".forge/$f"; echo "  .forge/$f créé"; fi
done
[ -f .forge/ledger.csv ] || { echo "date,issue,classe,resultat" > .forge/ledger.csv; echo "  .forge/ledger.csv créé"; }
[ -f .forge/forge-feedback.md ] || { printf "# Retours vers la forge\n\n" > .forge/forge-feedback.md; echo "  .forge/forge-feedback.md créé"; }
touch docs/learnings/.gitkeep

echo "== lefthook"
if [ -f lefthook.yml ]; then echo "  lefthook.yml existe déjà (conservé)"; else cp "$ROOT/templates/lefthook.yml" lefthook.yml; echo "  lefthook.yml créé — adapte les commandes au projet"; fi
if command -v lefthook >/dev/null; then lefthook install && echo "  hooks git installés"; else echo "  ⚠ lefthook absent : brew install lefthook && lefthook install"; fi

cat <<'MSG'

== Reste à faire à la main
1. Relire .forge/config.yml (commandes verify, branche d'intégration) et .forge/risk.yml.
2. brew install gitleaks semgrep   (scanners utilisés par l'agent sécurité)
3. Optionnel : GitHub Project → export FORGE_PROJECT_NUMBER=<n°> dans ~/.zshrc
4. Committer .forge/, lefthook.yml, docs/learnings/ via une PR.
MSG
