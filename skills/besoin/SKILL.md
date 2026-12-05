---
name: besoin
description: Transforme un besoin exprimé en langage libre en issue GitHub prête à valider (spec du Product Owner).
disable-model-invocation: true
argument-hint: "<besoin en langage libre>"
---
Besoin : $ARGUMENTS

1. Délègue au sous-agent `product-owner` la rédaction de la spec à partir de ce besoin.
2. Si la spec contient des « Questions ouvertes », pose-les à l'utilisateur avant de continuer et intègre ses réponses.
3. Crée l'issue : `gh issue create --title "<titre court>" --body-file <fichier spec> --label "etat:spec-review"` (+ `type:evolution` ou `type:bug`).
4. Si `FORGE_PROJECT_NUMBER` est défini, ajoute l'issue au GitHub Project : `gh project item-add $FORGE_PROJECT_NUMBER --owner @me --url <url issue>`.
5. Affiche l'URL de l'issue et rappelle : « Valide la spec en commentant ou en passant le label à `etat:pret`, puis lance `/forge:run <n°>` dans une nouvelle session. »
