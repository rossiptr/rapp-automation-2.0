#!/bin/bash

echo "🧹 Starting SME Cleanup Process..."
echo "=================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to check if command succeeded
check_status() {
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ $1 completed successfully${NC}"
    else
        echo -e "${RED}❌ $1 failed${NC}"
        exit 1
    fi
}

# Function to wait for pods to be running
wait_for_pods() {
    local label=$1
    local namespace=$2
    echo -e "${YELLOW}⏳ Waiting for pods with label $label to be running...${NC}"

    while true; do
        if kubectl get pods -l "$label" -n "$namespace" --no-headers | grep -q "Running"; then
            echo -e "${GREEN}✅ Pods are running${NC}"
            break
        else
            echo "Pods still not ready, waiting 10 seconds..."
            sleep 10
        fi
    done
}

echo "🔍 Step 1: Finding ServiceManager pod..."
SERVICEMANAGER_POD=$(kubectl get pods -o custom-columns=NAME:.metadata.name -l app.kubernetes.io/name=servicemanager --no-headers -n nonrtric)

if [[ -n $SERVICEMANAGER_POD ]]; then
    echo -e "${GREEN}Found ServiceManager pod: $SERVICEMANAGER_POD${NC}"

    echo "🗑️ Step 2: Executing Kong cleanup..."
    kubectl exec $SERVICEMANAGER_POD -n nonrtric -- ./kongclearup
    check_status "Kong cleanup"
else
    echo -e "${RED}❌ Error - ServiceManager pod not found, didn't delete Kong routes and services for ServiceManager.${NC}"
    exit 1
fi

echo "🔄 Step 3: Restarting pods..."
echo "Deleting ServiceManager pods..."
kubectl delete pod -l app.kubernetes.io/name=servicemanager -n nonrtric
check_status "ServiceManager pod deletion"

echo "Deleting RappManager pods..."
kubectl delete pod -l app.kubernetes.io/name=rappmanager -n nonrtric
check_status "RappManager pod deletion"

echo "Deleting CapifCore pods..."
kubectl delete pod -l app.kubernetes.io/name=capifcore -n nonrtric
check_status "CapifCore pod deletion"

echo "⏳ Step 4: Waiting for pods to restart..."
wait_for_pods "app.kubernetes.io/name=servicemanager" "nonrtric"
wait_for_pods "app.kubernetes.io/name=rappmanager" "nonrtric"
wait_for_pods "app.kubernetes.io/name=capifcore" "nonrtric"

echo "✅ Step 5: All pods are running again!"

echo "📋 Pod status:"
kubectl get pods -l app.kubernetes.io/name=servicemanager -n nonrtric
kubectl get pods -l app.kubernetes.io/name=rappmanager -n nonrtric
kubectl get pods -l app.kubernetes.io/name=capifcore -n nonrtric

echo ""
echo -e "${GREEN}🎉 SME Cleanup completed successfully!${NC}"
echo ""
echo -e "${YELLOW}📝 Next steps:${NC}"
echo "1. Navigate to it/dep repository"
echo "2. Go to nonrtric/servicemanager-preload directory"
echo "3. Run: ./servicemanager-preload.sh config-nonrtric.yaml"
echo "4. Run: ./servicemanager-preload.sh config-smo.yaml"
echo "5. Attempt to redeploy the rApp"
echo ""
echo -e "${GREEN}SME Cleanup Process Complete! 🚀${NC}"
