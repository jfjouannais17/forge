# Benchmark de la forge

Chaque cas est un bug réel déjà corrigé, rejoué pour vérifier qu'un changement d'agent,
de prompt ou de modèle n'a pas dégradé la qualité (approche uReview d'Uber).

Format d'un cas : `cas/<id>/` avec `contexte.md` (dépôt, commit parent, symptôme),
`attendu.md` (ce que la revue ou le diagnostic doit trouver) et `notes.md`.

Cas à constituer à partir de coach_pilote :
- dérive de fuseau horaire des créneaux (PR #18, #24)
- clics bloqués par le flux du routeur Next 15.5 (PR #35)
- secret CRON_SECRET vide → crons en 401 silencieux (déc. 2026)
- hook semgrep sur branche sans upstream : scan de tout le dépôt et push bloqué (coach_pilote PR #45, déc. 2026)
