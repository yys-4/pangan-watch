#!/usr/bin/env bash
set -u
set -o pipefail

RG_NAME="rg-panganwatch-dev"
LOCATION="southeastasia"
STATIC_LOCATION="eastasia"
ADF_NAME="adf-panganwatch"
AML_WS_NAME="aml-panganwatch"
AML_CLUSTER_NAME="cpu-cluster-sm"
AML_COMPUTE_INSTANCE_NAME="ci-dev-notebook"
ANOMALY_DETECTOR_NAME="anomdet-panganwatch"
FUNCTION_APP_NAME="func-panganwatch-api"
APPINSIGHTS_NAME="appi-panganwatch"
KEYVAULT_NAME="kv-panganwatch"
STATIC_WEB_APP_NAME="stapp-panganwatch"

TAGS=("project=panganwatch" "env=dev" "competition=datathon2026")

SUBSCRIPTION_ID=""
STORAGE_SUFFIX=""
STORAGE_ACCOUNT_NAME=""
STORAGE_CONNECTION_STRING=""
KEMENDAG_URL="https://ews.kemendag.go.id"
GITHUB_REPO_URL=""
FUNC_PRINCIPAL_ID=""
ANOMALY_KEY=""
ANOMALY_ENDPOINT=""
ANOMALY_LOCATION=""
STATIC_HOSTNAME=""

TMP_DIR=""

print_header() {
  echo "=============================================="
  echo "Deploy Infrastruktur Azure - PanganWatch ID"
  echo "=============================================="
}

cleanup() {
  if [[ -n "${TMP_DIR}" && -d "${TMP_DIR}" ]]; then
    rm -rf "${TMP_DIR}"
  fi
}

run_step() {
  local label="$1"
  local fn_name="$2"
  local output

  if output=$("${fn_name}" 2>&1); then
    echo "✓ ${label}"
  else
    echo "✗ Step gagal: ${label}"
    if [[ -n "${output}" ]]; then
      echo "${output}"
    fi
    exit 1
  fi
}

require_prerequisites() {
  if ! command -v az >/dev/null 2>&1; then
    echo "✗ Azure CLI belum ada. Install: https://aka.ms/installazurecli"
    exit 1
  fi

  if ! az account show >/dev/null 2>&1; then
    echo "✗ Azure CLI belum login. Jalankan: az login"
    exit 1
  fi

  az config set extension.use_dynamic_install=yes_without_prompt >/dev/null
  az config set extension.dynamic_install_allow_preview=false >/dev/null
  az provider register --namespace Microsoft.CognitiveServices --wait >/dev/null
}

ensure_extension() {
  local ext_name="$1"
  if ! az extension show --name "${ext_name}" >/dev/null 2>&1; then
    az extension add --name "${ext_name}" --yes >/dev/null
  else
    az extension update --name "${ext_name}" >/dev/null
  fi
}

collect_inputs() {
  read -r -p "Masukkan Azure Subscription ID: " SUBSCRIPTION_ID
  if [[ -z "${SUBSCRIPTION_ID}" ]]; then
    echo "✗ Input invalid: Subscription ID wajib diisi."
    exit 1
  fi

  while true; do
    read -r -p "Masukkan suffix 5 karakter untuk Storage Account (a-z0-9): " STORAGE_SUFFIX
    if [[ "${STORAGE_SUFFIX}" =~ ^[a-z0-9]{5}$ ]]; then
      break
    fi
    echo "Format tidak valid. Wajib 5 karakter [a-z0-9]."
  done

  while true; do
    read -r -p "Masukkan URL GitHub repo untuk Static Web Apps (https://github.com/user/repo): " GITHUB_REPO_URL
    if [[ "${GITHUB_REPO_URL}" =~ ^https://github\.com/.+/.+ ]]; then
      break
    fi
    echo "URL repo GitHub tidak valid."
  done

  read -r -p "URL Panel Harga Kemendag [default: ${KEMENDAG_URL}]: " user_kemendag_url
  if [[ -n "${user_kemendag_url:-}" ]]; then
    KEMENDAG_URL="${user_kemendag_url}"
  fi

  STORAGE_ACCOUNT_NAME="stpanganwatch${STORAGE_SUFFIX}"
}

set_subscription() {
  az account set --subscription "${SUBSCRIPTION_ID}" >/dev/null
}

step_1_resource_group() {
  az group create \
    --name "${RG_NAME}" \
    --location "${LOCATION}" \
    --tags "${TAGS[@]}" >/dev/null
}

step_2_storage() {
  local lifecycle_file

  az storage account create \
    --name "${STORAGE_ACCOUNT_NAME}" \
    --resource-group "${RG_NAME}" \
    --location "${LOCATION}" \
    --sku Standard_LRS \
    --access-tier Hot \
    --allow-blob-public-access true \
    --tags "${TAGS[@]}" >/dev/null

  STORAGE_CONNECTION_STRING=$(az storage account show-connection-string \
    --name "${STORAGE_ACCOUNT_NAME}" \
    --resource-group "${RG_NAME}" \
    --query connectionString \
    --output tsv)

  az storage container create --name raw-data --public-access off --connection-string "${STORAGE_CONNECTION_STRING}" >/dev/null
  az storage container create --name processed-data --public-access off --connection-string "${STORAGE_CONNECTION_STRING}" >/dev/null
  az storage container create --name model-artifacts --public-access off --connection-string "${STORAGE_CONNECTION_STRING}" >/dev/null
  az storage container create --name predictions --public-access off --connection-string "${STORAGE_CONNECTION_STRING}" >/dev/null
  az storage container create --name web-exports --public-access blob --connection-string "${STORAGE_CONNECTION_STRING}" >/dev/null

  lifecycle_file="${TMP_DIR}/lifecycle-policy.json"
  cat > "${lifecycle_file}" <<'JSON'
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

  az storage account management-policy create \
    --resource-group "${RG_NAME}" \
    --account-name "${STORAGE_ACCOUNT_NAME}" \
    --policy @"${lifecycle_file}" >/dev/null
}

step_3_data_factory() {
  local ls_blob_file
  local ls_http_file
  local pipeline_file
  local trigger_file
  local trigger_start_utc

  ensure_extension "datafactory"

  az datafactory create \
    --factory-name "${ADF_NAME}" \
    --resource-group "${RG_NAME}" \
    --location "${LOCATION}" \
    --tags "${TAGS[@]}" >/dev/null

  ls_blob_file="${TMP_DIR}/ls_blob.json"
  cat > "${ls_blob_file}" <<JSON
{
  "type": "AzureBlobStorage",
  "typeProperties": {
    "connectionString": "${STORAGE_CONNECTION_STRING}"
  }
}
JSON

  ls_http_file="${TMP_DIR}/ls_http.json"
  cat > "${ls_http_file}" <<JSON
{
  "type": "HttpServer",
  "typeProperties": {
    "url": "${KEMENDAG_URL}",
    "enableServerCertificateValidation": true,
    "authenticationType": "Anonymous"
  }
}
JSON

  az datafactory linked-service create \
    --factory-name "${ADF_NAME}" \
    --resource-group "${RG_NAME}" \
    --name LS_BlobStorage \
    --properties @"${ls_blob_file}" >/dev/null

  az datafactory linked-service create \
    --factory-name "${ADF_NAME}" \
    --resource-group "${RG_NAME}" \
    --name LS_HttpKemendag \
    --properties @"${ls_http_file}" >/dev/null

  pipeline_file="${TMP_DIR}/pipeline_stub.json"
  cat > "${pipeline_file}" <<'JSON'
{
  "activities": [],
  "annotations": [
    "Stub pipeline ingest harian harga pangan"
  ]
}
JSON

  az datafactory pipeline create \
    --factory-name "${ADF_NAME}" \
    --resource-group "${RG_NAME}" \
    --name PL_IngestHargaHarian \
    --pipeline @"${pipeline_file}" >/dev/null

  trigger_start_utc="$(date -u +"%Y-%m-%dT01:00:00Z")"
  trigger_file="${TMP_DIR}/trigger_daily.json"
  cat > "${trigger_file}" <<JSON
{
  "type": "ScheduleTrigger",
  "typeProperties": {
    "recurrence": {
      "frequency": "Day",
      "interval": 1,
      "startTime": "${trigger_start_utc}",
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

  az datafactory trigger create \
    --factory-name "${ADF_NAME}" \
    --resource-group "${RG_NAME}" \
    --name TR_Daily0800 \
    --properties @"${trigger_file}" >/dev/null

  az datafactory trigger start \
    --factory-name "${ADF_NAME}" \
    --resource-group "${RG_NAME}" \
    --name TR_Daily0800 >/dev/null
}

step_4_aml() {
  local aml_cluster_yaml
  local aml_ci_yaml

  ensure_extension "ml"

  az ml workspace create \
    --name "${AML_WS_NAME}" \
    --resource-group "${RG_NAME}" \
    --location "${LOCATION}" \
    --storage-account "${STORAGE_ACCOUNT_NAME}" \
    --tags "project=panganwatch" "env=dev" "competition=datathon2026" >/dev/null

  aml_cluster_yaml="${TMP_DIR}/aml_cluster.yml"
  cat > "${aml_cluster_yaml}" <<'YAML'
$schema: https://azuremlschemas.azureedge.net/latest/amlCompute.schema.json
name: cpu-cluster-sm
type: amlcompute
size: Standard_DS2_v2
min_instances: 0
max_instances: 2
idle_time_before_scale_down: 300
tier: dedicated
YAML

  az ml compute create \
    --file "${aml_cluster_yaml}" \
    --resource-group "${RG_NAME}" \
    --workspace-name "${AML_WS_NAME}" >/dev/null

  aml_ci_yaml="${TMP_DIR}/aml_ci.yml"
  cat > "${aml_ci_yaml}" <<'YAML'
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

  az ml compute create \
    --file "${aml_ci_yaml}" \
    --resource-group "${RG_NAME}" \
    --workspace-name "${AML_WS_NAME}" >/dev/null
}

step_5_anomaly_detector() {
  local anomaly_sku

  if az cognitiveservices account create \
    --name "${ANOMALY_DETECTOR_NAME}" \
    --resource-group "${RG_NAME}" \
    --kind AnomalyDetector \
    --sku F0 \
    --location "${LOCATION}" \
    --custom-domain "${ANOMALY_DETECTOR_NAME}" \
    --yes \
    --tags "${TAGS[@]}" >/dev/null 2>&1; then
    ANOMALY_LOCATION="${LOCATION}"
    anomaly_sku="F0"
  else
    if az cognitiveservices account create \
      --name "${ANOMALY_DETECTOR_NAME}" \
      --resource-group "${RG_NAME}" \
      --kind AnomalyDetector \
      --sku F0 \
      --location "${STATIC_LOCATION}" \
      --custom-domain "${ANOMALY_DETECTOR_NAME}" \
      --yes \
      --tags "${TAGS[@]}" >/dev/null 2>&1; then
      ANOMALY_LOCATION="${STATIC_LOCATION}"
      anomaly_sku="F0"
    else
      az cognitiveservices account create \
        --name "${ANOMALY_DETECTOR_NAME}" \
        --resource-group "${RG_NAME}" \
        --kind AnomalyDetector \
        --sku S0 \
        --location "${STATIC_LOCATION}" \
        --custom-domain "${ANOMALY_DETECTOR_NAME}" \
        --yes \
        --tags "${TAGS[@]}" >/dev/null
      ANOMALY_LOCATION="${STATIC_LOCATION}"
      anomaly_sku="S0"
      echo "[WARN] SKU F0 tidak tersedia. Fallback ke S0 supaya provisioning lanjut."
    fi
  fi

  ANOMALY_KEY=$(az cognitiveservices account keys list \
    --name "${ANOMALY_DETECTOR_NAME}" \
    --resource-group "${RG_NAME}" \
    --query key1 \
    --output tsv)

  ANOMALY_ENDPOINT=$(az cognitiveservices account show \
    --name "${ANOMALY_DETECTOR_NAME}" \
    --resource-group "${RG_NAME}" \
    --query properties.endpoint \
    --output tsv)

  if [[ -n "${anomaly_sku:-}" ]]; then
    echo "[INFO] Anomaly Detector SKU: ${anomaly_sku}"
  fi
}

step_6_function_app() {
  az monitor app-insights component create \
    --app "${APPINSIGHTS_NAME}" \
    --resource-group "${RG_NAME}" \
    --location "${LOCATION}" \
    --application-type web \
    --tags "${TAGS[@]}" >/dev/null

  az functionapp create \
    --name "${FUNCTION_APP_NAME}" \
    --resource-group "${RG_NAME}" \
    --storage-account "${STORAGE_ACCOUNT_NAME}" \
    --consumption-plan-location "${LOCATION}" \
    --runtime python \
    --runtime-version 3.11 \
    --functions-version 4 \
    --os-type Linux \
    --app-insights "${APPINSIGHTS_NAME}" \
    --https-only true \
    --tags "${TAGS[@]}" >/dev/null

  FUNC_PRINCIPAL_ID=$(az functionapp identity assign \
    --name "${FUNCTION_APP_NAME}" \
    --resource-group "${RG_NAME}" \
    --query principalId \
    --output tsv)

  az functionapp cors add \
    --name "${FUNCTION_APP_NAME}" \
    --resource-group "${RG_NAME}" \
    --allowed-origins "http://localhost:3000" >/dev/null

  az functionapp cors add \
    --name "${FUNCTION_APP_NAME}" \
    --resource-group "${RG_NAME}" \
    --allowed-origins "https://${STATIC_WEB_APP_NAME}.azurestaticapps.net" >/dev/null
}

step_7_key_vault() {
  az keyvault create \
    --name "${KEYVAULT_NAME}" \
    --resource-group "${RG_NAME}" \
    --location "${LOCATION}" \
    --sku standard \
    --retention-days 7 \
    --enable-rbac-authorization false \
    --tags "${TAGS[@]}" >/dev/null

  az keyvault set-policy \
    --name "${KEYVAULT_NAME}" \
    --resource-group "${RG_NAME}" \
    --object-id "${FUNC_PRINCIPAL_ID}" \
    --secret-permissions get list >/dev/null

  az keyvault secret set --vault-name "${KEYVAULT_NAME}" --name STORAGE-CONNECTION-STRING --value "${STORAGE_CONNECTION_STRING}" >/dev/null
  az keyvault secret set --vault-name "${KEYVAULT_NAME}" --name ANOMALY-DETECTOR-KEY --value "${ANOMALY_KEY}" >/dev/null
  az keyvault secret set --vault-name "${KEYVAULT_NAME}" --name ANOMALY-DETECTOR-ENDPOINT --value "${ANOMALY_ENDPOINT}" >/dev/null
  az keyvault secret set --vault-name "${KEYVAULT_NAME}" --name AML-SUBSCRIPTION-ID --value "${SUBSCRIPTION_ID}" >/dev/null
  az keyvault secret set --vault-name "${KEYVAULT_NAME}" --name AML-RESOURCE-GROUP --value "${RG_NAME}" >/dev/null
  az keyvault secret set --vault-name "${KEYVAULT_NAME}" --name AML-WORKSPACE-NAME --value "${AML_WS_NAME}" >/dev/null
}

step_8_static_web_app() {
  az staticwebapp create \
    --name "${STATIC_WEB_APP_NAME}" \
    --resource-group "${RG_NAME}" \
    --location "${STATIC_LOCATION}" \
    --sku Free \
    --source "${GITHUB_REPO_URL}" \
    --branch main \
    --app-location "/frontend" \
    --api-location "" \
    --output-location ".next" \
    --login-with-github \
    --tags "${TAGS[@]}" >/dev/null

  STATIC_HOSTNAME=$(az staticwebapp show \
    --name "${STATIC_WEB_APP_NAME}" \
    --resource-group "${RG_NAME}" \
    --query defaultHostname \
    --output tsv)

  if [[ -n "${STATIC_HOSTNAME}" ]]; then
    az functionapp cors add \
      --name "${FUNCTION_APP_NAME}" \
      --resource-group "${RG_NAME}" \
      --allowed-origins "https://${STATIC_HOSTNAME}" >/dev/null || true
  fi
}

print_summary() {
  local function_url

  function_url="https://${FUNCTION_APP_NAME}.azurewebsites.net"

  echo
  echo "=============================================="
  echo "Ringkasan Resource Terprovision"
  echo "=============================================="
  echo "Resource Group       : ${RG_NAME} (${LOCATION})"
  echo "Storage Account      : ${STORAGE_ACCOUNT_NAME}"
  echo "Data Factory         : ${ADF_NAME}"
  echo "AML Workspace        : ${AML_WS_NAME}"
  echo "AML Compute Cluster  : ${AML_CLUSTER_NAME}"
  echo "AML Compute Instance : ${AML_COMPUTE_INSTANCE_NAME} (auto-stop 18:00 WIB)"
  echo "Anomaly Detector     : ${ANOMALY_DETECTOR_NAME} (${ANOMALY_LOCATION})"
  echo "Anomaly Endpoint     : ${ANOMALY_ENDPOINT}"
  echo "Functions App        : ${FUNCTION_APP_NAME} (${function_url})"
  echo "Key Vault            : ${KEYVAULT_NAME}"
  echo "Static Web App       : ${STATIC_WEB_APP_NAME} (${STATIC_HOSTNAME:-belum tersedia})"
  echo
  echo "Daftar resource dalam RG:"
  az resource list --resource-group "${RG_NAME}" --query "[].{name:name,type:type,location:location}" --output table
  echo
  echo "=============================================="
  echo "Estimasi Biaya Bulanan (Mode Kompetisi)"
  echo "=============================================="
  echo "Estimasi: Rp 0 (asumsi pemakaian dalam kuota free tier, AML cluster min node 0, dan compute instance dimatikan otomatis)."
  echo "Catatan: Jika training AML sering berjalan lama, biaya bisa naik."
}

main() {
  trap cleanup EXIT
  TMP_DIR="$(mktemp -d)"

  print_header
  require_prerequisites
  collect_inputs
  set_subscription

  run_step "Step 1 - Resource Group dibuat" step_1_resource_group
  run_step "Step 2 - Storage Account, container, dan lifecycle policy dibuat" step_2_storage
  run_step "Step 3 - Azure Data Factory, linked service, pipeline, dan trigger dibuat" step_3_data_factory
  run_step "Step 4 - Azure ML Workspace dan compute dibuat" step_4_aml
  run_step "Step 5 - Azure Anomaly Detector dibuat" step_5_anomaly_detector
  run_step "Step 6 - Azure Functions App dibuat" step_6_function_app
  run_step "Step 7 - Azure Key Vault dan secrets dibuat" step_7_key_vault
  run_step "Step 8 - Azure Static Web Apps dibuat" step_8_static_web_app

  print_summary
}

main "$@"
