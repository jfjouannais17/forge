#!/usr/bin/env bash
# Interdit à l'agent de lire ou modifier les fichiers de secrets.
input="$(cat)"
if grep -Eq '"file_path"[[:space:]]*:[[:space:]]*"[^"]*/\.env(\.[a-z]+)?"' <<<"$input" \
  && ! grep -Eq '"file_path"[[:space:]]*:[[:space:]]*"[^"]*/\.env\.example"' <<<"$input"; then
  echo "Forge : accès refusé aux fichiers .env (seul .env.example est autorisé)." >&2
  exit 2
fi
if grep -Eq '"file_path"[[:space:]]*:[[:space:]]*"[^"]*\.(pem|key|p12)"' <<<"$input"; then
  echo "Forge : accès refusé aux clés privées." >&2
  exit 2
fi
exit 0
