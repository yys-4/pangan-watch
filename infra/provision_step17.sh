#!/usr/bin/env bash
set -euo pipefail

RG_NAME="rg-panganwatch-dev"
LOCATION="southeastasia"
STATIC_LOCATION="eastasia"
ADF_NAME="adf-panganwatch"
AML_WS_NAME="aml-panganwatch"
AML_CLUSTER_NAME="cpu-cluster-sm"
AML_COMPUTE_INSTANCE_NAME="ci-dev-notebook"
ANOMALY_DETECTOR_NAME="anomdet-panganwatch"
ANOMALY_SKU="F0"
FUNCTION_APP_NAME="func-panganwatch-api"
APPINSIGHTS_NAME="appi-panganwatch"
KEYVAULT_NAME="kv-panganwatch"

TAGS=("project=panganwatch" "env=dev" "competition=datathon2026")
SUBSCRIPTION_ID="$(az account show --query id -o tsv)"
EXISTING_STORAGE_ACCOUNT_NAME="$(az storage account list --resource-group "$RG_NAME" --query "[?starts_with(name, 'stpanganwatch')].name | [0]" -o tsv 2>/dev/null || true)"

if [[ -n "${EXISTING_STORAGE_ACCOUNT_NAME}" ]]; then
  STORAGE_ACCOUNT_NAME="${EXISTING_STORAGE_ACCOUNT_NAME}"
else
  SUFFIX="$(uuidgen | tr '[:upper:]' '[:lower:]' | tr -d '-' | cut -c1-5)"
  STORAGE_ACCOUNT_NAME="stpanganwatch${SUFFIX}"
fi
KEMENDAG_URL="https://ews.kemendag.go.id"

TMP_DIR="$(mktemp -d)"
cleanup() { rm -rf "$TMP_DIR"; }
trap cleanup EXIT

echo "[DEPLOY] Subscription: ${SUBSCRIPTION_ID}"
echo "[DEPLOY] Resource Group: ${RG_NAME}"
echo "[DEPLOY] Storage Account: ${STORAGE_ACCOUNT_NAME}"

az config set extension.use_dynamic_install=yes_without_prompt >/dev/null
az config set extension.dynamic_install_allow_preview=false >/dev/null
az provider register --namespace Microsoft.CognitiveServices --wait >/dev/null

az group create --name "$RG_NAME" --location "$LOCATION" --tags "${TAGS[@]}" >/dev/null
echo "[DEPLOY] Step 1 selesai"

if az storage account show --name "$STORAGE_ACCOUNT_NAME" --resource-group "$RG_NAME" >/dev/null 2>&1; then
  echo "[DEPLOY] Step 2: pakai storage account existing ${STORAGE_ACCOUNT_NAME}"
else
  az storage account create \
    --name "$STORAGE_ACCOUNT_NAME" \
    --resource-group "$RG_NAME" \
    --location "$LOCATION" \
    --sku Standard_LRS \
    --access-tier Hot \
    --allow-blob-public-access true \
    --tags "${TAGS[@]}" >/dev/null
fi

STORAGE_CONNECTION_STRING="$(az storage account show-connection-string --name "$STORAGE_ACCOUNT_NAME" --resource-group "$RG_NAME" --query connectionString -o tsv)"
STORAGE_ACCOUNT_ID="$(az storage account show --name "$STORAGE_ACCOUNT_NAME" --resource-group "$RG_NAME" --query id -o tsv)"

for c in raw-data processed-data model-artifacts predictions web-exports; do
  if [[ "$c" == "web-exports" ]]; then
    az storage container create --name "$c" --public-access blob --connection-string "$STORAGE_CONNECTION_STRING" >/dev/null
  else
    az storage container create --name "$c" --public-access off --connection-string "$STORAGE_CONNECTION_STRING" >/dev/null
  fi
done

cat > "$TMP_DIR/lifecycle-policy.json" <<'JSON'
{
  "rules": [
    {
      "name": "delete-raw-data-after-180-days",
      "enabled": true,
      "type": "Lifecycle",
      "definition": {
        "filters": {
          "blobTypes": ["blockBlob"],
          "prefixMatch": ["raw-data/"]
        },
        "actions": {
          "baseBlob": {
            "delete": {
              "daysAfterModificationGreaterThan": 180
            }
          }
        }
      }
    },
    {
      "name": "delete-predictions-after-30-days",
      "enabled": true,
      "type": "Lifecycle",
      "definition": {
        "filters": {
          "blobTypes": ["blockBlob"],
          "prefixMatch": ["predictions/"]
        },
        "actions": {
          "baseBlob": {
            "delete": {
              "daysAfterModificationGreaterThan": 30
            }
          }
        }
      }
    }
  ]
}
JSON

az storage account management-policy create --resource-group "$RG_NAME" --account-name "$STORAGE_ACCOUNT_NAME" --policy @"$TMP_DIR/lifecycle-policy.json" >/dev/null
echo "[DEPLOY] Step 2 selesai"

az extension add --name datafactory --yes >/dev/null 2>&1 || true
if az datafactory show --factory-name "$ADF_NAME" --resource-group "$RG_NAME" >/dev/null 2>&1; then
  echo "[DEPLOY] Step 3: pakai data factory existing ${ADF_NAME}"
else
  az datafactory create --factory-name "$ADF_NAME" --resource-group "$RG_NAME" --location "$LOCATION" --tags "${TAGS[@]}" >/dev/null
fi

cat > "$TMP_DIR/ls_blob.json" <<JSON
{
  "type": "AzureBlobStorage",
  "typeProperties": {
    "connectionString": "${STORAGE_CONNECTION_STRING}"
  }
}
JSON

cat > "$TMP_DIR/ls_http.json" <<JSON
{
  "type": "HttpServer",
  "typeProperties": {
    "url": "${KEMENDAG_URL}",
    "enableServerCertificateValidation": true,
    "authenticationType": "Anonymous"
  }
}
JSON

az datafactory linked-service create --factory-name "$ADF_NAME" --resource-group "$RG_NAME" --name LS_BlobStorage --properties @"$TMP_DIR/ls_blob.json" >/dev/null
az datafactory linked-service create --factory-name "$ADF_NAME" --resource-group "$RG_NAME" --name LS_HttpKemendag --properties @"$TMP_DIR/ls_http.json" >/dev/null

cat > "$TMP_DIR/pipeline_stub.json" <<'JSON'
{
  "activities": [],
  "annotations": ["Stub pipeline ingest harian harga pangan"]
}
JSON

az datafactory pipeline create --factory-name "$ADF_NAME" --resource-group "$RG_NAME" --name PL_IngestHargaHarian --pipeline @"$TMP_DIR/pipeline_stub.json" >/dev/null

TRIGGER_START_UTC="$(date -u +"%Y-%m-%dT01:00:00Z")"
cat > "$TMP_DIR/trigger_daily.json" <<JSON
{
  "type": "ScheduleTrigger",
  "typeProperties": {
    "recurrence": {
      "frequency": "Day",
      "interval": 1,
      "startTime": "${TRIGGER_START_UTC}",
      "timeZone": "UTC",
      "schedule": {
        "hours": [1],
        "minutes": [0]
      }
    }
  },
  "pipelines": [
    {
      "pipelineReference": {
        "referenceName": "PL_IngestHargaHarian",
        "type": "PipelineReference"
      },
      "parameters": {}
    }
  ]
}
JSON

az datafactory trigger create --factory-name "$ADF_NAME" --resource-group "$RG_NAME" --name TR_Daily0800 --properties @"$TMP_DIR/trigger_daily.json" >/dev/null
az datafactory trigger start --factory-name "$ADF_NAME" --resource-group "$RG_NAME" --name TR_Daily0800 >/dev/null
echo "[DEPLOY] Step 3 selesai"

az extension add --name ml --yes >/dev/null 2>&1 || true
if az ml workspace show --name "$AML_WS_NAME" --resource-group "$RG_NAME" >/dev/null 2>&1; then
  echo "[DEPLOY] Step 4: pakai AML workspace existing ${AML_WS_NAME}"
else
  az ml workspace create \
    --name "$AML_WS_NAME" \
    --resource-group "$RG_NAME" \
    --location "$LOCATION" \
    --storage-account "$STORAGE_ACCOUNT_ID" \
    --tags "${TAGS[@]}" >/dev/null
fi

cat > "$TMP_DIR/aml_cluster.yml" <<'YAML'
$schema: https://azuremlschemas.azureedge.net/latest/amlCompute.schema.json
name: cpu-cluster-sm
type: amlcompute
size: Standard_DS2_v2
min_instances: 0
max_instances: 2
idle_time_before_scale_down: 300
tier: dedicated
YAML

if az ml compute show --name "$AML_CLUSTER_NAME" --resource-group "$RG_NAME" --workspace-name "$AML_WS_NAME" >/dev/null 2>&1; then
  echo "[DEPLOY] Step 4: pakai AML compute existing ${AML_CLUSTER_NAME}"
else
  az ml compute create --file "$TMP_DIR/aml_cluster.yml" --resource-group "$RG_NAME" --workspace-name "$AML_WS_NAME" >/dev/null
fi

cat > "$TMP_DIR/aml_ci.yml" <<'YAML'
$schema: https://azuremlschemas.azureedge.net/latest/computeInstance.schema.json
name: ci-dev-notebook
type: computeinstance
size: Standard_DS1_v2
schedules:
  compute_start_stop:
    - trigger:
        type: cron
        expression: "0 11 * * *"
        start_time: "2026-01-01T11:00:00"
        time_zone: UTC
      action: stop
      state: enabled
YAML

if az ml compute show --name "$AML_COMPUTE_INSTANCE_NAME" --resource-group "$RG_NAME" --workspace-name "$AML_WS_NAME" >/dev/null 2>&1; then
  echo "[DEPLOY] Step 4: pakai AML compute instance existing ${AML_COMPUTE_INSTANCE_NAME}"
else
  az ml compute create --file "$TMP_DIR/aml_ci.yml" --resource-group "$RG_NAME" --workspace-name "$AML_WS_NAME" >/dev/null
fi
echo "[DEPLOY] Step 4 selesai"

if az cognitiveservices account show --name "$ANOMALY_DETECTOR_NAME" --resource-group "$RG_NAME" >/dev/null 2>&1; then
  ANOMALY_LOCATION="$(az cognitiveservices account show --name "$ANOMALY_DETECTOR_NAME" --resource-group "$RG_NAME" --query location -o tsv)"
  ANOMALY_SKU="$(az cognitiveservices account show --name "$ANOMALY_DETECTOR_NAME" --resource-group "$RG_NAME" --query sku.name -o tsv)"
  echo "[DEPLOY] Step 5: pakai Anomaly Detector existing ${ANOMALY_DETECTOR_NAME}"
else
  if az cognitiveservices account create \
    --name "$ANOMALY_DETECTOR_NAME" \
    --resource-group "$RG_NAME" \
    --kind AnomalyDetector \
    --sku F0 \
    --location "$LOCATION" \
    --custom-domain "$ANOMALY_DETECTOR_NAME" \
    --yes \
    --tags "${TAGS[@]}" >/dev/null 2>&1; then
    ANOMALY_LOCATION="$LOCATION"
    ANOMALY_SKU="F0"
  else
    if az cognitiveservices account create \
      --name "$ANOMALY_DETECTOR_NAME" \
      --resource-group "$RG_NAME" \
      --kind AnomalyDetector \
      --sku F0 \
      --location "$STATIC_LOCATION" \
      --custom-domain "$ANOMALY_DETECTOR_NAME" \
      --yes \
      --tags "${TAGS[@]}" >/dev/null 2>&1; then
      ANOMALY_LOCATION="$STATIC_LOCATION"
      ANOMALY_SKU="F0"
    else
      az cognitiveservices account create \
        --name "$ANOMALY_DETECTOR_NAME" \
        --resource-group "$RG_NAME" \
        --kind AnomalyDetector \
        --sku S0 \
        --location "$STATIC_LOCATION" \
        --custom-domain "$ANOMALY_DETECTOR_NAME" \
        --yes \
        --tags "${TAGS[@]}" >/dev/null
      ANOMALY_LOCATION="$STATIC_LOCATION"
      ANOMALY_SKU="S0"
      echo "[DEPLOY][WARN] SKU F0 tidak tersedia, fallback ke S0 supaya provisioning lanjut."
    fi
  fi
fi

ANOMALY_KEY="$(az cognitiveservices account keys list --name "$ANOMALY_DETECTOR_NAME" --resource-group "$RG_NAME" --query key1 -o tsv)"
ANOMALY_ENDPOINT="$(az cognitiveservices account show --name "$ANOMALY_DETECTOR_NAME" --resource-group "$RG_NAME" --query properties.endpoint -o tsv)"
echo "[DEPLOY] Step 5 selesai (${ANOMALY_LOCATION}, sku=${ANOMALY_SKU})"

if az monitor app-insights component show --app "$APPINSIGHTS_NAME" --resource-group "$RG_NAME" >/dev/null 2>&1; then
  echo "[DEPLOY] Step 6: pakai App Insights existing ${APPINSIGHTS_NAME}"
else
  az monitor app-insights component create \
    --app "$APPINSIGHTS_NAME" \
    --resource-group "$RG_NAME" \
    --location "$LOCATION" \
    --application-type web \
    --tags "${TAGS[@]}" >/dev/null
fi

if az functionapp show --name "$FUNCTION_APP_NAME" --resource-group "$RG_NAME" >/dev/null 2>&1; then
  echo "[DEPLOY] Step 6: pakai Function App existing ${FUNCTION_APP_NAME}"
else
  az functionapp create \
    --name "$FUNCTION_APP_NAME" \
    --resource-group "$RG_NAME" \
    --storage-account "$STORAGE_ACCOUNT_NAME" \
    --consumption-plan-location "$LOCATION" \
    --runtime python \
    --runtime-version 3.11 \
    --functions-version 4 \
    --os-type Linux \
    --app-insights "$APPINSIGHTS_NAME" \
    --https-only true \
    --tags "${TAGS[@]}" >/dev/null
fi

FUNC_PRINCIPAL_ID="$(az functionapp identity assign --name "$FUNCTION_APP_NAME" --resource-group "$RG_NAME" --query principalId -o tsv)"
az functionapp cors add --name "$FUNCTION_APP_NAME" --resource-group "$RG_NAME" --allowed-origins "http://localhost:3000" >/dev/null
az functionapp cors add --name "$FUNCTION_APP_NAME" --resource-group "$RG_NAME" --allowed-origins "https://stapp-panganwatch.azurestaticapps.net" >/dev/null || true
echo "[DEPLOY] Step 6 selesai"

if az keyvault show --name "$KEYVAULT_NAME" --resource-group "$RG_NAME" >/dev/null 2>&1; then
  echo "[DEPLOY] Step 7: pakai Key Vault existing ${KEYVAULT_NAME}"
else
  az keyvault create \
    --name "$KEYVAULT_NAME" \
    --resource-group "$RG_NAME" \
    --location "$LOCATION" \
    --sku standard \
    --retention-days 7 \
    --enable-rbac-authorization false \
    --tags "${TAGS[@]}" >/dev/null
fi

az keyvault set-policy \
  --name "$KEYVAULT_NAME" \
  --resource-group "$RG_NAME" \
  --object-id "$FUNC_PRINCIPAL_ID" \
  --secret-permissions get list >/dev/null

az keyvault secret set --vault-name "$KEYVAULT_NAME" --name STORAGE-CONNECTION-STRING --value "$STORAGE_CONNECTION_STRING" --content-type text/plain >/dev/null
az keyvault secret set --vault-name "$KEYVAULT_NAME" --name ANOMALY-DETECTOR-KEY --value "$ANOMALY_KEY" --content-type text/plain >/dev/null
az keyvault secret set --vault-name "$KEYVAULT_NAME" --name ANOMALY-DETECTOR-ENDPOINT --value "$ANOMALY_ENDPOINT" --content-type text/plain >/dev/null
az keyvault secret set --vault-name "$KEYVAULT_NAME" --name AML-SUBSCRIPTION-ID --value "$SUBSCRIPTION_ID" --content-type text/plain >/dev/null
az keyvault secret set --vault-name "$KEYVAULT_NAME" --name AML-RESOURCE-GROUP --value "$RG_NAME" --content-type text/plain >/dev/null
az keyvault secret set --vault-name "$KEYVAULT_NAME" --name AML-WORKSPACE-NAME --value "$AML_WS_NAME" --content-type text/plain >/dev/null
echo "[DEPLOY] Step 7 selesai"

echo "DEPLOY_DONE"
echo "RG=${RG_NAME}"
echo "STORAGE_ACCOUNT_NAME=${STORAGE_ACCOUNT_NAME}"
echo "ANOMALY_ENDPOINT=${ANOMALY_ENDPOINT}"
