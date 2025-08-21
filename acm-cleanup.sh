#!/bin/bash
# acm-cleanup.sh
# 🧹 Cleanup script for ACM database in ONAP Postgres

# Variables
POD_NAME=$(kubectl get pods -n onap -l app=onap-policy-postgres-primary -o jsonpath="{.items[0].metadata.name}")
NAMESPACE="onap"
DB_USER="policy-user"
DB_NAME="clampacm"

echo "🔎 Found Postgres pod: $POD_NAME"
echo "🚀 Starting ACM cleanup on database: $DB_NAME"

# Run cleanup SQL inside the pod
kubectl exec -it $POD_NAME -n $NAMESPACE -- bash -c "
psql -U $DB_USER -d $DB_NAME <<EOF
DELETE FROM nodetemplatestate;
DELETE FROM automationcompositionelement;
DELETE FROM automationcomposition;
DELETE FROM automationcompositiondefinition;
EOF
"

echo "✅ ACM cleanup completed."
