#!/usr/bin/env bash
# Bloque les commandes destructrices ou qui contournent les garde-fous.
# Code de sortie 2 = commande refusée, le message stderr est renvoyé à Claude.
input="$(cat)"
deny() { echo "Forge : commande bloquée — $1. Demande à l'humain de l'exécuter lui-même si elle est vraiment nécessaire." >&2; exit 2; }

grep -Eq 'rm[[:space:]]+(-[a-zA-Z]*r[a-zA-Z]*f|-[a-zA-Z]*f[a-zA-Z]*r)[[:space:]]+(/|~|\$HOME|\.\.?)([[:space:]"]|$)' <<<"$input" && deny "suppression récursive d'un dossier racine"
grep -Eq 'git[[:space:]]+push[^"]*(--force|-f([[:space:]"]|$)|--force-with-lease)' <<<"$input" && deny "push forcé"
grep -Eq -- '--no-verify' <<<"$input" && deny "contournement des hooks git (--no-verify)"
grep -Eq 'git[[:space:]]+reset[[:space:]]+--hard[[:space:]]+origin' <<<"$input" && deny "reset --hard sur la branche distante"
grep -Eq 'git[[:space:]]+push[^"]*[[:space:]]origin[[:space:]]+(main|master)([[:space:]"]|$)' <<<"$input" && deny "push direct sur main (passe par une PR)"
grep -Eq '(prisma[[:space:]]+(db[[:space:]]+push|migrate[[:space:]]+reset)[^"]*--force-reset|db:reset)' <<<"$input" && grep -Eq '(DATABASE_URL=["]?postgres|supabase\.co|pooler\.supabase)' <<<"$input" && deny "réinitialisation d'une base distante"
grep -Eq '(cat|less|more|head|tail|bat)[[:space:]]+[^"|;]*\.env([^.a-z]|$|\.local|\.production)' <<<"$input" && deny "lecture d'un fichier .env"
grep -Eq '(printenv|env)([[:space:]"]|$)' <<<"$input" && grep -Eq '(SECRET|TOKEN|PASSWORD|KEY)' <<<"$input" && deny "affichage de secrets"
grep -Eq 'gh[[:space:]]+secret[[:space:]]+(set|delete)' <<<"$input" && deny "modification de secrets GitHub"
grep -Eq 'vercel[[:space:]]+(--prod|deploy[^"]*--prod|promote|env[[:space:]]+(rm|add|pull))' <<<"$input" && deny "action de production ou de variables Vercel"
exit 0
