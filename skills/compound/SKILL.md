---
name: compound
description: Capitalise après une issue livrée ou un incident — écrit l'apprentissage réutilisable et propose une remontée vers la forge si la leçon est générique.
argument-hint: "<numéro d'issue>"
---
Pour l'issue $ARGUMENTS :

1. Relis l'issue, ses commentaires, la PR (revues, retouches demandées par l'humain, échecs de CI).
2. Identifie au plus 3 apprentissages qui auraient évité une erreur, une retouche ou du temps. Ignore ce qui est déjà dans le CLAUDE.md ou `docs/learnings/`.
3. Écris `docs/learnings/<AAAA-MM-JJ>-<slug>.md` : contexte en 2 lignes, la règle à appliquer, comment la vérifier. Si la règle doit s'appliquer à chaque session, propose plutôt l'ajout d'une ligne au CLAUDE.md ou à la doc de domaine concernée.
4. Si l'apprentissage vaut pour tout projet (process, agent, hook, piège d'outillage), ajoute-le à `.forge/forge-feedback.md` avec le préfixe `[GÉNÉRIQUE]` : la rétro hebdomadaire le remontera vers le dépôt de la forge.
