# Forge agentique — Architecture v0.1

*Rédigé le 5 décembre 2026. Premier projet : coach_pilote. Compte GitHub : jfjouannais17.*

## 1. Décisions et contraintes

- **Build en local** sur le Mac (Claude Code). **Run dans le cloud** (surveillance 24h/24, rapport hebdomadaire).
- **Hébergement** : Vercel (front) + Supabase (base, auth, stockage), région UE.
- **Alertes** par email.
- **Budget IA** : abonnement Claude Pro uniquement, sans dépassement. C'est la contrainte principale du système, avant les minutes GitHub Actions.
- **Cible d'autonomie** : merge et déploiement en prod automatiques pour le risque faible, puis moyen. L'humain n'intervient que sur le risque élevé ou critique. Même chose en run : alerte → correctif → déploiement automatique quand le niveau de maturité est atteint.

## 1 bis. État des lieux de coach_pilote (audit du 5 déc. 2026)

- **Le projet est déjà mûr et en production** sur coachpilote.online : environ 35 000 lignes TypeScript, 32 fichiers de tests de logique pure, une trentaine de PR livrées via des sessions Claude Code. La forge doit donc s'appuyer sur cette pratique, pas repartir de zéro.
- **Stack réelle** : Next.js 15 (App Router) avec server actions et Prisma. SQLite en développement ; en production, Postgres Supabase utilisé comme simple base. L'API Data de Supabase est condamnée (RLS sur toutes les tables, privilèges anon/authenticated révoqués par `scripts/secure-postgres.mjs`). Hébergement Vercel Hobby, région Dublin, 2 crons Vercel ; les autres crons passent par GitHub Actions.
- **Incident en cours, invisible jusqu'ici** : les workflows planifiés « Synchro FFHB week-end » et « Convocations hebdo entraînements » échouent tous en 401 depuis au moins le 22 novembre, car le secret de dépôt `CRON_SECRET` est vide. La sollicitation hebdomadaire du dimanche n'est donc pas partie depuis plusieurs semaines. Aucune alerte n'est remontée : c'est exactement ce que la boucle run doit couvrir.
- **Retards des crons GitHub** : les exécutions planifiées partent avec plusieurs heures de retard (constaté : 5 à 6 h). GitHub Actions n'est pas fiable pour les envois à heure fixe.
- **Branche `staging` prête depuis le 30 novembre, non mergée** : elle apporte la séparation main = prod / staging = recette, la CI (typecheck + tests), le garde-fou d'environnement et un message explicite sur le secret manquant.
- **Le `CLAUDE.md` fait 46 Ko**, soit environ 11 à 12 000 tokens rechargés au début de chaque session. C'est le premier poste d'économie sur le quota Pro.
- **Pas de lint ni de tests E2E** ; les tests couvrent la logique pure, et c'est un bon socle.

## 2. Principes directeurs

1. **Le déterministe d'abord, le LLM ensuite.** Tout ce qu'un outil classique sait faire (lint, typage, tests, scan de secrets, SAST, audit de dépendances, détection d'erreurs en prod) ne consomme aucun token. Le LLM n'intervient que là où il faut du jugement : spec, plan, revue, diagnostic, correctif.
2. **Le contexte vit dans le repo**, pas dans les conversations : product.md, tech-stack.md, specs et plans par issue, apprentissages (approche Conductor / compound engineering).
3. **Une équipe, deux boucles.** Build (déclenché par une spec) et run (déclenché par un événement) partagent la même mémoire. Tout incident finit en issue avec un test de non-régression.
4. **L'autonomie se gagne avec des métriques** : elle est accordée par classe de risque, jamais globalement, et elle se perd automatiquement.
5. **La forge ne s'auto-modifie que par PR** : tout changement d'agent, de skill ou de prompt passe par une PR revue et validée par un benchmark.

## 3. Organisation des repos

- **`jfjouannais17/forge`** : plugin Claude Code versionné. Il contient les agents, skills, hooks, commandes, modèles de workflows GitHub, la grille de risque, le benchmark et le registre d'autonomie. Il peut être public, ce qui rend les minutes Actions gratuites : il ne contient aucun secret ni aucune donnée.
- **`jfjouannais17/coach_pilote`** (privé) : il installe le plugin forge avec une version figée et porte son propre contexte :
  - `CLAUDE.md` court (moins de 150 lignes)
  - `docs/product.md`, `docs/tech-stack.md`
  - `docs/specs/<issue>/spec.md` et `plan.md`
  - `docs/learnings/` pour les apprentissages propres au projet
- **Remontée des apprentissages** : l'étape « compound » écrit dans `docs/learnings/` du projet. La rétro hebdomadaire identifie les leçons génériques et ouvre une PR sur la forge. Un futur projet hérite de ces leçons en mettant à jour sa version du plugin.

## 4. Équipe et modèles

Le choix du modèle se fait par rôle, dans le frontmatter `model:` de chaque agent. Sur Pro, les modèles Fable ne sont pas inclus dans les limites du plan (ils passent par des usage credits) : la forge n'en dépend donc pas.

| Agent | Rôle | Modèle | Pourquoi |
|---|---|---|---|
| Chef de projet (orchestrateur) | Fait avancer l'issue dans la machine à états, délègue, ne code pas | Sonnet | Volume élevé, jugement modéré |
| Product Owner | Besoin → spec, critères d'acceptation, questions | Opus | Peu d'appels, une erreur ici coûte cher en aval |
| Architecte / Designer | Plan, ADR, maquette UX, classe de risque proposée | Opus | Idem |
| Développeur | TDD dans un worktree isolé | Sonnet | Gros volume de tokens |
| Reviewer | Revue en contexte vierge : conformité spec/plan, simplicité, bugs | Opus (risque moyen et plus) / Sonnet (risque faible) | Garde-fou principal |
| QA / Recette | Playwright sur la preview Vercel, vérification de chaque critère | Sonnet | Exécution plutôt que réflexion |
| Sécurité | Interprète les sorties gitleaks, Semgrep, npm audit, advisors Supabase ; RLS, RGPD | Sonnet, Opus si migration ou RLS | Les outils font le scan, l'agent juge |
| Ops & Insights | Tri des alertes, diagnostic, rapport d'usage hebdomadaire | Haiku pour trier, Sonnet pour diagnostiquer | Volume et coût |
| Sous-agents d'exploration | Lecture de code, logs, docs | Haiku | Isole le contexte, coût minimal |

Effort de raisonnement : moyen par défaut, élevé seulement pour le PO, l'architecte et le reviewer sur les risques élevés.

## 5. Boucle build (en local)

États de l'issue GitHub, portés par des labels :
`needs-spec` → `spec-review`* → `ready` → `in-progress` → `in-review` → `recette`* → `ready-to-deploy`* → `done` → `compound`

\* = point de validation humain au niveau d'autonomie N0. Ils disparaissent à mesure que la classe de risque monte de niveau.

Garde-fous déterministes, gratuits et locaux :

- **Hooks git (lefthook)** : avant chaque commit, lint, typage et tests unitaires sur les fichiers modifiés ; avant chaque push, la suite complète, gitleaks et Semgrep.
- **Hooks Claude Code** : interdiction des commandes destructrices (`rm -rf`, `git push --force`, `supabase db reset` sur un projet distant…) ; aucune lecture de `.env` ; lancement des tests après chaque modification de code par l'agent.
- **Base locale** : SQLite de développement (`db:reset`). Le passage Postgres est vérifié par la génération du schéma de production en CI et par la recette sur la preview `staging` (second projet Supabase).
- **Preview** : Vercel construit une preview par PR (le build ne consomme pas de minutes GitHub).

## 6. Boucle run (dans le cloud)

**Détection, à zéro token :**
- Sentry (offre gratuite) pour les erreurs front et edge functions, avec alerte email à chaque nouvelle erreur ;
- un moniteur de disponibilité avec alerte email ;
- les advisors sécurité et performance de Supabase.

**Prise en charge :**
1. Une erreur Sentry crée une issue GitHub (intégration Sentry → GitHub) avec le label `incident`.
2. Un workflow GitHub Actions lance Claude Code (claude-code-action, authentifié avec le jeton de l'abonnement) pour trier : sévérité, classe de risque, reproduction. Coût : quelques minutes Actions et un appel Haiku ou Sonnet.
3. Selon le niveau d'autonomie de la classe concernée :
   - **N0/N1** : diagnostic et proposition de correctif en PR, email à Jean-François.
   - **N3** : correctif avec test de reproduction (rouge avant, vert après), merge, déploiement, surveillance du taux d'erreur pendant 30 minutes, rollback automatique Vercel s'il se dégrade. Email récapitulatif.

**Crons métier à heure fixe** (sollicitation du dimanche 18 h, synchros FFHB du week-end) : les sortir de GitHub Actions, qui part avec des heures de retard, et les confier à `pg_cron` + `pg_net` dans Supabase. C'est gratuit, ponctuel, et sans effet sur l'API Data verrouillée. Chaque exécution journalise son résultat, et un échec déclenche une alerte email.

**Rapports planifiés** (tâches planifiées Claude dans le cloud, notification par email, aucune minute GitHub) :
- un bilan santé quotidien, court ;
- le rapport hebdomadaire Ops & Insights : incidents, tendances d'usage (PostHog UE ou Vercel Analytics), recommandations transformées en issues `idea`, et coût de la forge.

## 7. Niveaux d'autonomie

### Classes de risque

La classe est calculée de façon déterministe à partir du diff (chemins touchés, mots-clés). L'architecte peut la relever, jamais l'abaisser.

| Classe | Exemples |
|---|---|
| Faible | Textes UI, styles, docs, ajout de tests, refacto sans changement de comportement |
| Moyen | Fonctionnalité dans un module existant, sans migration ni changement d'auth |
| Élevé | Migration SQL, policies RLS, auth/rôles, nouvelle dépendance, configuration infra |
| Critique | Données de santé (blessures), suppression de données, secrets, permissions super-admin |

### Niveaux, par classe

| Niveau | Ce que la forge fait seule |
|---|---|
| N0 | Elle propose : spec, plan et PR sont validés par toi |
| N1 | Tu valides la spec, la forge va jusqu'à la PR prête ; tu valides le merge |
| N2 | Merge automatique et déploiement en preview ; tu valides la mise en prod |
| N3 | Merge et prod automatiques, avec rollback automatique ; tu es notifié |

Le critique reste plafonné à N1, l'élevé à N2.

### Promotion et rétrogradation

Un registre `forge/autonomy.yml` comptabilise par classe : les validations sans demande de modification, les retouches, les reverts et les incidents prod rattachés.

- **Promotion proposée** par la rétro, sous forme de PR que tu valides, quand sur les 10 derniers éléments de la classe : au moins 9 sont validés sans modification, aucun revert, aucun incident prod rattaché, et le benchmark de l'agent concerné est stable ou en progrès.
- **Rétrogradation automatique** d'un niveau dès le premier revert ou incident prod imputable à la classe.

## 8. Budget et consommation

**Claude Pro.** L'usage est partagé entre Claude, Claude Code, `claude -p` et la GitHub Action, avec une limite par session de 5 h et une limite hebdomadaire. Conséquences :

- Viser un débit réaliste : quelques issues par semaine, pas un flux continu multi-projets.
- Les agents planifiés et le run doivent rester sobres : Haiku pour trier, et le LLM ne se déclenche que sur un événement réel, jamais en scrutation permanente.
- Suivi via `/usage` et ccusage (local), plus un indicateur « coût par issue livrée » dans le rapport hebdomadaire.
- Si la forge devient le goulot, l'arbitrage sera Max 5x ou moins d'autonomie. On le tranchera avec les mesures, pas à l'aveugle.

**GitHub Actions.** L'offre Free donne 2 000 min/mois sur les repos privés. Les repos publics et les runners auto-hébergés sont gratuits. Règles pour rester bien en dessous :

- La CI de PR se limite à rejouer les vérifications rapides (lint, typage, unitaires, Semgrep) ;
- E2E Playwright en local contre la preview Vercel ; en CI, seulement un smoke test avant la prod ;
- `paths-ignore` pour la doc, `concurrency` avec `cancel-in-progress`, cache npm ;
- `timeout-minutes` sur chaque job ;
- backup Supabase nocturne d'environ 1 min/jour, tant que le projet est en Free.

Estimation : 30 PR × 4 min + 30 sauvegardes + incidents ≈ 200 à 300 min/mois.

**Infra.**
- Supabase Free met le projet en pause après une semaine d'inactivité et n'a ni sauvegardes ni branching. C'est acceptable en développement. Pour la prod avec de vrais joueurs et des données de blessures, passer en Supabase Pro (25 $/mois) pour les sauvegardes quotidiennes et l'absence de pause, en région UE.
- Vercel : vérifier que l'usage reste compatible avec l'offre gratuite (usage non commercial).

## 9. Optimisation des tokens et du contexte

- `CLAUDE.md` court ; le savoir-faire va dans des skills chargés à la demande (divulgation progressive). Pour coach_pilote : ramener les 46 Ko à environ 150 lignes (commandes, principes transverses, pièges, index des domaines) et déplacer chaque domaine dans `docs/domains/<domaine>.md`, lu seulement quand l'issue le touche : convocations, credi, stats live, import FFHB, championnat, qualité des données, perf/prod. Gain estimé : environ 10 000 tokens par session et par sous-agent.
- Sous-agents Haiku pour l'exploration et la lecture de logs : seul le résumé revient dans le contexte principal.
- CLI plutôt que MCP quand c'est équivalent (`gh`, `supabase`, `vercel`), et pas plus de 3 ou 4 MCP actifs par projet. Retenus : les MCP officiels Supabase et Vercel, en lecture seule en prod.
- Serena (open source, local, s'appuie sur les serveurs de langage) quand la base de code grossira : navigation sémantique au lieu de relire des fichiers entiers.
- Context7 pour la documentation à jour des librairies (service externe, n'envoie que des requêtes de doc, pas de code).
- Une session par issue, `/clear` entre deux issues, compaction guidée ; `/context` et `/usage` en revue hebdomadaire.
- Benchmark : 10 à 20 vrais bugs de coach_pilote rejoués pour comparer les modèles et prompts avant tout changement.

## 10. Sécurité et RGPD

- Les blessures sont des données de santé : minimisation, RLS stricte, accès journalisés, mention dans la politique de confidentialité, hébergement UE.
- Les secrets restent dans Vercel, Supabase et les secrets GitHub ; jamais dans le repo ni dans le contexte de l'agent.
- Modèle de sécurité de coach_pilote : toutes les autorisations sont dans l'application. `requireUser`, `requireStaff` et `requireAdmin` s'appliquent dans chaque server action, avec `permissions.ts`. L'API Data Supabase est fermée. L'agent Sécurité vérifie donc à chaque PR : garde présente dans toute nouvelle action, absence d'IDOR (identifiant reçu du client revérifié côté serveur), nouvelles tables bien passées par `secure-postgres.mjs`, et aucune data URI ni donnée sensible dans les props client.
- Les agents en CI ont des permissions GitHub minimales et des outils autorisés explicitement (`--allowedTools`).

## 11. Métriques de la forge

Taux de PR validées sans retouche, taux de revert, bugs échappés en prod, MTTR, coût par issue livrée (part du quota Pro), minutes Actions consommées. Toutes sont publiées dans le rapport hebdomadaire et servent aux promotions d'autonomie.

## 12. Feuille de route

0. **Tout de suite (hors forge)** — Renseigner le secret `CRON_SECRET` du dépôt (action humaine), relancer à la main la sollicitation hebdo, faire la recette de `staging` et la merger dans `main`.
1. **Semaine 1** — Créer le repo `forge` avec un squelette de plugin : 8 agents, hooks, lefthook, grille de risque. Dans coach_pilote : découper le `CLAUDE.md`, ajouter `docs/product.md`, un lint, et des alertes email sur l'échec de tout workflow planifié. Tout en N0.
2. **Semaines 2 à 4** — Faire passer les prochaines évolutions de coach_pilote par la forge, en commençant par le déplacement des crons vers `pg_cron`, qui est un bon premier cas « risque élevé ». Faire une rétro après chaque issue et constituer le benchmark à partir des bugs réels (dérive de fuseau horaire, clics bloqués, secret manquant…).
3. **Mois 2** — Boucle run complète sur la prod existante : Sentry, moniteur de disponibilité, intégration Sentry → GitHub, triage en Action, rapport hebdomadaire planifié. Vérifier l'offre Supabase de la base de prod (sauvegardes).
4. **Mois 3 et au-delà** — Premières promotions (faible → N2 puis N3), auto-fix en run sur la classe faible, deuxième projet branché sur la forge.

## 13. Questions ouvertes

- La base Supabase de production est-elle en Free (pas de sauvegarde automatique) ou en Pro ?
- Outil d'analytics produit : PostHog UE ou Vercel Analytics, plus simple ?
