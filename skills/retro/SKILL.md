---
name: retro
description: Rétrospective hebdomadaire de la forge — métriques, apprentissages, propositions de promotion/rétrogradation d'autonomie et de modifications de la forge.
disable-model-invocation: true
---
1. Lis `.forge/ledger.csv` (date, issue, classe, résultat), `.forge/forge-feedback.md`, les apprentissages de la semaine, et `gh run list --limit 50` (échecs).
2. Calcule par classe de risque, sur les 10 derniers éléments : validés sans retouche, retouches, reverts, incidents.
3. **Autonomie** (règles dans `.forge/config.yml` → `promotion`) : propose une promotion d'un niveau si au moins 9/10 validés sans retouche, 0 revert, 0 incident. Rétrograde immédiatement d'un niveau toute classe avec un revert ou un incident imputable. Les plafonds (critique ≤ N1, élevé ≤ N2) ne se franchissent jamais. Applique les changements dans `config.yml` sur une branche et ouvre une PR : c'est l'humain qui valide.
4. **Forge** : pour chaque entrée `[GÉNÉRIQUE]`, rédige la modification proposée (agent, skill, hook, règle de risque) et indique le cas du benchmark qui la justifie. Ne modifie pas le dépôt de la forge toi-même : produis un résumé prêt à coller dans une issue de `jfjouannais17/forge`.
5. Rapport final : 10 lignes maximum — ce qui a été livré, ce qui a coincé, les décisions à prendre.
