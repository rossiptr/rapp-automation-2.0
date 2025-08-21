#!/bin/bash
# rapp-deploy.sh
# 🚀 Script to delete, prime, and deploy an rApp

RAPP_NAME="at-rapp-automation"
CSAR_FILE="rapp-automation.csar"
BASE_URL="http://localhost:8081/rapps"

echo "🧹 Step 1: Deleting existing rApp: $RAPP_NAME"
curl -s -X DELETE "$BASE_URL/$RAPP_NAME"
echo -e "\n✅ Delete complete"

echo "📦 Step 2: Uploading CSAR: $CSAR_FILE"
curl -s -X POST "$BASE_URL/$RAPP_NAME" \
  -H "Content-Type: multipart/form-data" \
  -F "file=@$CSAR_FILE"
echo -e "\n✅ Upload complete"

echo "⚙️ Step 3: Priming rApp"
curl -s -X PUT "$BASE_URL/$RAPP_NAME" \
  -H "Content-Type: application/json" \
  -d '{"primeOrder":"PRIME"}'
echo -e "\n✅ Prime complete"

echo "🆕 Step 4: Creating rApp Instance"
INSTANCE_RESPONSE=$(curl -s -X POST "$BASE_URL/$RAPP_NAME/instance" \
  -H "Content-Type: application/json" \
  -d '{
        "acm": { "instance": "at-rapp-instance" },
        "sme": { "invokers": "invoker-influxdb" },
        "dme": {
          "infoTypesProducer": ["type"],
          "infoProducers": ["at-rapp-automation-producer"],
          "infoConsumers": ["at-rapp-automation-consumer"]
        }
      }')

echo "📥 Instance creation response: $INSTANCE_RESPONSE"

# Extract instanceId from JSON response
INSTANCE_ID=$(echo $INSTANCE_RESPONSE | grep -oP '(?<="instanceId":")[^"]+')

if [ -z "$INSTANCE_ID" ]; then
  echo "❌ Failed to get instanceId. Check the response above."
  exit 1
fi

echo "🔑 Extracted instanceId: $INSTANCE_ID"

echo "🚀 Step 5: Deploying rApp Instance"
curl -i -X PUT "$BASE_URL/$RAPP_NAME/instance/$INSTANCE_ID" \
  -H "Content-Type: application/json" \
  -d '{"deployOrder":"DEPLOY"}'

echo -e "\n✅ Deployment complete"
