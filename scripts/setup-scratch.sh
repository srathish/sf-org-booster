#!/usr/bin/env bash
#
# Create a fresh scratch org, deploy the Org Booster metadata, assign the
# permission set, generate demo data, and open it.
#
# Usage: ./scripts/setup-scratch.sh [alias] [days]
#
set -euo pipefail

ALIAS="${1:-org-booster}"
DAYS="${2:-7}"

echo "▶ Creating scratch org '$ALIAS' (${DAYS}-day)…"
sf org create scratch \
  --definition-file config/project-scratch-def.json \
  --alias "$ALIAS" \
  --duration-days "$DAYS" \
  --set-default

echo "▶ Deploying metadata…"
sf project deploy start --target-org "$ALIAS"

echo "▶ Assigning permission set…"
sf org assign permset --name Org_Booster_Access --target-org "$ALIAS"

# If the schema generator was run, grant access to those objects too.
if [ -f force-app/main/default/permissionsets/Generated_Objects_Access.permissionset-meta.xml ]; then
  echo "▶ Assigning generated-objects permission set…"
  sf org assign permset --name Generated_Objects_Access --target-org "$ALIAS"
fi

echo "▶ Generating demo data…"
sf apex run --file scripts/apex/generate-data.apex --target-org "$ALIAS"

echo "▶ Opening org…"
sf org open --target-org "$ALIAS"

echo "✅ Done. Scratch org '$ALIAS' is ready."
