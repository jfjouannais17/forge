# Forge

Plugin Claude Code qui porte l'équipe d'agents de développement de Jean-François :
besoin → spec → plan → dev → revue (+ sécurité) → recette → livraison → compound,
avec une autonomie qui se gagne par classe de risque. Architecture : [`docs/architecture.md`](docs/architecture.md).

## Installation (une fois, sur le Mac)

```bash
brew install gh lefthook gitleaks semgrep
gh auth login
claude            # dans n'importe quel dossier
/plugin marketplace add jfjouannais17/forge
/plugin install forge@jfj-forge
```

Puis dans chaque projet : `cd <projet> && claude` → `/forge:init`.

Mise à jour du plugin après une évolution de la forge : `/plugin marketplace update jfj-forge`
(incrémenter `version` dans `.claude-plugin/plugin.json` à chaque release).

## Usage au quotidien

| Je veux… | Où | Commande |
|---|---|---|
| Déposer une idée | GitHub (mobile ou web), ou session Claude | issue avec label `etat:besoin`, ou `/forge:besoin <texte>` |
| Faire spécifier une idée | Claude Code, dans le projet | `/forge:besoin <texte>` |
| Faire réaliser une issue | **Nouvelle session** Claude Code, dans le projet | `/forge:run <n°>` |
| Capitaliser | automatique en fin de `run` | `/forge:compound <n°>` |
| Rétro hebdomadaire | Claude Code, dans le projet | `/forge:retro` |

Une issue = une session : le contexte reste petit (quota Pro) et chaque livraison est traçable.

## Contenu

- `agents/` — product-owner (Opus), architecte (Opus), developpeur (Sonnet), reviewer (Opus), securite (Sonnet), qa-recette (Sonnet), ops-insights (Sonnet), explorateur (Haiku)
- `skills/` — init, besoin, run (chef de projet), compound, retro
- `hooks/` — garde-fous : commandes destructrices, push forcé/sur main, `--no-verify`, `.env`, secrets, actions de prod
- `scripts/` — init-project, set-state, classify-risk, record-outcome
- `templates/` — `.forge/config.yml`, `.forge/risk.yml`, `lefthook.yml`, workflow de revue automatique (désactivé)
- `benchmark/` — bugs réels rejoués avant toute modification d'agent

## Faire évoluer la forge

Uniquement par PR sur ce dépôt, justifiée par un cas du benchmark ou une entrée `[GÉNÉRIQUE]`
remontée par `/forge:retro`. Valider avec `claude plugin validate .` avant de merger.
