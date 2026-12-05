---
name: init
description: Installe la forge dans le dépôt courant (labels GitHub, configuration .forge/, lefthook). À lancer une fois par projet.
disable-model-invocation: true
---
Initialise la forge dans le dépôt courant.

1. Vérifie `gh auth status` et que le dossier courant est un dépôt git avec un remote GitHub.
2. Exécute `bash "${CLAUDE_PLUGIN_ROOT}/scripts/init-project.sh"` et affiche sa sortie.
3. Ouvre `.forge/config.yml` : remplis `verify` avec les vraies commandes du projet (lis `package.json`), et `security_notes` à partir du CLAUDE.md. Montre le diff à l'utilisateur.
4. Ouvre `.forge/risk.yml` : propose des chemins `critique` / `eleve` adaptés au projet (authentification, permissions, schéma de base, scripts de déploiement, données de santé). Montre le diff.
5. Rappelle les étapes manuelles restantes affichées par le script.
