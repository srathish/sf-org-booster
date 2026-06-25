#!/usr/bin/env bash
#
# Deploy Org Booster into an ALREADY-AUTHORIZED org (e.g. a Developer org or
# sandbox) and generate demo data. Does NOT create a scratch org.
#
# First authorize once:  sf org login web --alias my-dev-org
# Then:                  ./scripts/setup-org.sh my-dev-org
#
set -euo pipefail

ALIAS="${1:?Usage: ./scripts/setup-org.sh <org-alias>}"

echo "▶ Deploying metadata to '$ALIAS'…"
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

echo "✅ Done. Open with:  sf org open --target-org $ALIAS"
