#!/usr/bin/env bash
# Usage : record-outcome.sh <issue> <classe> <valide|retouche|revert|incident>
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
case "$3" in valide|retouche|revert|incident) ;; *) echo "résultat inconnu : $3" >&2; exit 1;; esac
echo "$(date +%F),$1,$2,$3" >> .forge/ledger.csv
echo "Consigné : #$1 $2 $3"
