#!/usr/bin/env bash
set -u
set -o pipefail

RG_NAME="rg-panganwatch-dev"
ADF_NAME="adf-panganwatch"
PIPELINE_NAME="PL_IngestHargaHarian"
AML_WS_NAME="aml-panganwatch"
AML_CLUSTER_NAME="cpu-cluster-sm"
ANOMALY_DETECTOR_NAME="anomdet-panganwatch"
KEYVAULT_NAME="kv-panganwatch"
FUNCTION_APP_NAME="func-panganwatch-api"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
REPORT_FILE="${SCRIPT_DIR}/validation_report.md"
TMP_DIR="$(mktemp -d)"

RG_EXISTS=false
STORAGE_ACCOUNT_NAME=""
STORAGE_CONNECTION_STRING=""
SUBSCRIPTION_ID=""
CHECK_1_STATUS="FAIL"
CHECK_2_STATUS="FAIL"
CHECK_3_STATUS="FAIL"
CHECK_4_STATUS="FAIL"
CHECK_5_STATUS="FAIL"
CHECK_6_STATUS="FAIL"

OK_COUNT=0
WARN_COUNT=0
FAIL_COUNT=0

ACTION_ITEMS=()

cleanup() {
  rm -rf "${TMP_DIR}" >/dev/null 2>&1 || true
}
trap cleanup EXIT

log() {
  local msg="$1"
  echo -e "${msg}" | tee -a "${REPORT_FILE}"
}

add_action_item() {
  local item="$1"
  local exists="false"
  local current
  for current in "${ACTION_ITEMS[@]:-}"; do
    if [[ "${current}" == "${item}" ]]; then
      exists="true"
      break
    fi
  done
  if [[ "${exists}" == "false" ]]; then
    ACTION_ITEMS+=("${item}")
  fi
}

set_check_status() {
  local check_number="$1"
  local status="$2"

  case "${check_number}" in
    1) CHECK_1_STATUS="${status}" ;;
    2) CHECK_2_STATUS="${status}" ;;
    3) CHECK_3_STATUS="${status}" ;;
    4) CHECK_4_STATUS="${status}" ;;
    5) CHECK_5_STATUS="${status}" ;;
    6) CHECK_6_STATUS="${status}" ;;
  esac
}

count_final_statuses() {
  OK_COUNT=0
  WARN_COUNT=0
  FAIL_COUNT=0

  local s
  for s in "${CHECK_1_STATUS}" "${CHECK_2_STATUS}" "${CHECK_3_STATUS}" "${CHECK_4_STATUS}" "${CHECK_5_STATUS}" "${CHECK_6_STATUS}"; do
    case "${s}" in
      OK) OK_COUNT=$((OK_COUNT + 1)) ;;
      WARN) WARN_COUNT=$((WARN_COUNT + 1)) ;;
      FAIL) FAIL_COUNT=$((FAIL_COUNT + 1)) ;;
    esac
  done
}

mask_subscription() {
  local sid="$1"
  local len="${#sid}"
  if [[ "${len}" -ge 4 ]]; then
    echo "xxxx-xxxx-xxxx-${sid:len-4:4}"
  else
    echo "xxxx-xxxx-xxxx-????"
  fi
}

ensure_prerequisites() {
  : > "${REPORT_FILE}"
  log "# Validation Report - PanganWatch ID"
  log ""
  log "Generated at: $(date '+%Y-%m-%d %H:%M:%S %Z')"
  log ""

  if ! command -v az >/dev/null 2>&1; then
    log "[FAIL] Precheck CLI — Azure CLI tidak ditemukan."
    log "       Next action:"
    log "       1. Install Azure CLI: https://aka.ms/installazurecli"
    log "       2. Jalankan ulang script: ./infra/validate.sh"
    exit 1
  fi

  if ! command -v jq >/dev/null 2>&1; then
    log "[FAIL] Precheck CLI — jq tidak ditemukan."
    log "       Next action:"
    log "       1. Install jq (macOS): brew install jq"
    log "       2. Jalankan ulang script: ./infra/validate.sh"
    exit 1
  fi

  if ! command -v python3 >/dev/null 2>&1; then
    log "[FAIL] Precheck CLI — python3 tidak ditemukan."
    log "       Next action:"
    log "       1. Install Python 3"
    log "       2. Jalankan ulang script: ./infra/validate.sh"
    exit 1
  fi

  if ! az account show >/dev/null 2>&1; then
    log "[FAIL] Precheck Azure Login — Anda belum login ke Azure CLI."
    log "       Next action:"
    log "       1. Jalankan: az login"
    log "       2. Pilih subscription yang benar: az account set --subscription <SUBSCRIPTION_ID>"
    log "       3. Jalankan ulang: ./infra/validate.sh"
    exit 1
  fi

  az config set extension.use_dynamic_install=yes_without_prompt >/dev/null 2>&1 || true
  az config set extension.dynamic_install_allow_preview=false >/dev/null 2>&1 || true

  SUBSCRIPTION_ID="$(az account show --query id -o tsv 2>/dev/null || echo "")"
}

find_storage_account() {
  if [[ "${RG_EXISTS}" != "true" ]]; then
    return 1
  fi

  STORAGE_ACCOUNT_NAME="$(az storage account list \
    --resource-group "${RG_NAME}" \
    --query "[?starts_with(name, 'stpanganwatch')].name | [0]" \
    -o tsv 2>/dev/null || true)"

  if [[ -z "${STORAGE_ACCOUNT_NAME}" ]]; then
    STORAGE_ACCOUNT_NAME="$(az storage account list \
      --resource-group "${RG_NAME}" \
      --query "[0].name" \
      -o tsv 2>/dev/null || true)"
  fi

  if [[ -z "${STORAGE_ACCOUNT_NAME}" ]]; then
    return 1
  fi

  STORAGE_CONNECTION_STRING="$(az storage account show-connection-string \
    --name "${STORAGE_ACCOUNT_NAME}" \
    --resource-group "${RG_NAME}" \
    --query connectionString \
    -o tsv 2>/dev/null || true)"

  if [[ -z "${STORAGE_CONNECTION_STRING}" ]]; then
    return 1
  fi

  return 0
}

wait_for_pipeline_status() {
  local run_id="$1"
  local final_status="Unknown"
  local max_attempts=18
  local i

  for ((i = 1; i <= max_attempts; i++)); do
    final_status="$(az datafactory pipeline-run show \
      --factory-name "${ADF_NAME}" \
      --resource-group "${RG_NAME}" \
      --run-id "${run_id}" \
      --query status \
      -o tsv 2>/dev/null || echo "Unknown")"

    if [[ "${final_status}" == "Succeeded" || "${final_status}" == "Failed" || "${final_status}" == "Cancelled" ]]; then
      echo "${final_status}"
      return 0
    fi

    sleep 10
  done

  echo "${final_status}"
  return 1
}

check_1_resource_group() {
  log "## CEK 1 — Resource Group"

  local state
  local err

  if state="$(az group show --name "${RG_NAME}" --query "properties.provisioningState" -o tsv 2>"${TMP_DIR}/cek1.err")"; then
    RG_EXISTS=true
    if [[ "${state}" == "Succeeded" ]]; then
      log "[OK] CEK 1 — Resource Group provisioningState=${state}"
      set_check_status 1 OK
    else
      log "[FAIL] CEK 1 — Resource Group ditemukan tapi provisioningState=${state} (expected: Succeeded)"
      log "       Next action:"
      log "       1. Jalankan ulang deployment Step 1 pada ./infra/deploy.sh"
      log "       2. Verifikasi status RG: az group show --name ${RG_NAME} --query properties.provisioningState"
      log "       3. Ulangi validasi: ./infra/validate.sh"
      add_action_item "Perbaiki provisioning Resource Group ${RG_NAME} hingga status Succeeded."
      set_check_status 1 FAIL
    fi
  else
    RG_EXISTS=false
    err="$(cat "${TMP_DIR}/cek1.err" 2>/dev/null || true)"
    log "[FAIL] CEK 1 — Resource Group ${RG_NAME} tidak ditemukan. Error: ${err}"
    log "       Next action:"
    log "       1. Pastikan subscription benar: az account show"
    log "       2. Jalankan ulang ./infra/deploy.sh (minimal Step 1)"
    log "       3. Ulangi validasi: ./infra/validate.sh"
    add_action_item "Pastikan RG ${RG_NAME} dibuat di subscription yang benar dengan menjalankan ./infra/deploy.sh Step 1."
    set_check_status 1 FAIL
  fi

  log ""
}

check_2_storage_and_containers() {
  log "## CEK 2 — Storage Account & Containers"

  if [[ "${RG_EXISTS}" != "true" ]]; then
    log "[FAIL] CEK 2 — Skip: Resource Group belum tersedia."
    log "       Next action:"
    log "       1. Bereskan CEK 1 dulu"
    log "       2. Setelah RG ada, jalankan ulang ./infra/validate.sh"
    add_action_item "Selesaikan CEK 1 agar validasi storage dapat dijalankan."
    set_check_status 2 FAIL
    log ""
    return
  fi

  if ! find_storage_account; then
    log "[FAIL] CEK 2 — Storage Account atau connection string tidak ditemukan di ${RG_NAME}."
    log "       Next action:"
    log "       1. Jalankan ulang ./infra/deploy.sh Step 2"
    log "       2. Verifikasi storage account: az storage account list -g ${RG_NAME}"
    log "       3. Jalankan ulang: ./infra/validate.sh"
    add_action_item "Perbaiki deployment Step 2 (Storage Account + containers)."
    set_check_status 2 FAIL
    log ""
    return
  fi

  local base_file="${TMP_DIR}/test.txt"
  local downloaded_file="${TMP_DIR}/test_downloaded.txt"
  local stamp
  stamp="$(date +%Y%m%d%H%M%S)"

  echo "panganwatch-smoke-test-${stamp}" > "${base_file}"

  local containers=("raw-data" "processed-data" "model-artifacts" "predictions" "web-exports")
  local failed=0
  local container

  for container in "${containers[@]}"; do
    local blob_name="smoke-test/test-${container}-${stamp}.txt"

    if ! az storage blob upload \
      --connection-string "${STORAGE_CONNECTION_STRING}" \
      --container-name "${container}" \
      --name "${blob_name}" \
      --file "${base_file}" \
      --overwrite true >/dev/null 2>&1; then
      log "      - ${container}: gagal saat upload"
      failed=1
      continue
    fi

    local listed_name
    listed_name="$(az storage blob list \
      --connection-string "${STORAGE_CONNECTION_STRING}" \
      --container-name "${container}" \
      --prefix "${blob_name}" \
      --query "[?name=='${blob_name}'].name | [0]" \
      -o tsv 2>/dev/null || true)"

    if [[ "${listed_name}" != "${blob_name}" ]]; then
      log "      - ${container}: gagal verifikasi list container"
      az storage blob delete --connection-string "${STORAGE_CONNECTION_STRING}" --container-name "${container}" --name "${blob_name}" >/dev/null 2>&1 || true
      failed=1
      continue
    fi

    if ! az storage blob download \
      --connection-string "${STORAGE_CONNECTION_STRING}" \
      --container-name "${container}" \
      --name "${blob_name}" \
      --file "${downloaded_file}" \
      --overwrite true >/dev/null 2>&1; then
      log "      - ${container}: gagal saat download"
      az storage blob delete --connection-string "${STORAGE_CONNECTION_STRING}" --container-name "${container}" --name "${blob_name}" >/dev/null 2>&1 || true
      failed=1
      continue
    fi

    if ! diff -q "${base_file}" "${downloaded_file}" >/dev/null 2>&1; then
      log "      - ${container}: gagal: file hasil download tidak identik"
      az storage blob delete --connection-string "${STORAGE_CONNECTION_STRING}" --container-name "${container}" --name "${blob_name}" >/dev/null 2>&1 || true
      failed=1
      continue
    fi

    az storage blob delete \
      --connection-string "${STORAGE_CONNECTION_STRING}" \
      --container-name "${container}" \
      --name "${blob_name}" >/dev/null 2>&1 || true

    log "      - ${container}: upload/list/download/diff/delete OK"
  done

  if [[ "${failed}" -eq 0 ]]; then
    log "[OK] CEK 2 — Semua 5 container lolos smoke test data plane."
    set_check_status 2 OK
  else
    log "[FAIL] CEK 2 — Ada container yang gagal pada smoke test upload/download/delete."
    log "       Next action:"
    log "       1. Cek permission storage data plane (Storage Blob Data Contributor)"
    log "       2. Verifikasi lifecycle policy dan ACL container tidak mengganggu path smoke-test/"
    log "       3. Jalankan ulang: ./infra/validate.sh"
    add_action_item "Perbaiki akses data plane Storage (upload/download blob) untuk semua container wajib."
    set_check_status 2 FAIL
  fi

  log ""
}

check_3_adf_blob_e2e() {
  log "## CEK 3 — Azure Data Factory Koneksi ke Storage (End-to-End)"

  az extension add --name datafactory --yes >/dev/null 2>&1 || true

  if [[ "${RG_EXISTS}" != "true" ]]; then
    log "[FAIL] CEK 3 — Skip: Resource Group belum tersedia."
    log "       Next action:"
    log "       1. Bereskan CEK 1 dulu"
    log "       2. Setelah RG ada, jalankan ulang ./infra/validate.sh"
    add_action_item "Selesaikan CEK 1 agar validasi ADF dapat dijalankan."
    set_check_status 3 FAIL
    log ""
    return
  fi

  if [[ -z "${STORAGE_CONNECTION_STRING}" ]]; then
    find_storage_account >/dev/null 2>&1 || true
  fi

  local ls_show
  if ! ls_show="$(az datafactory linked-service show \
    --factory-name "${ADF_NAME}" \
    --resource-group "${RG_NAME}" \
    --name LS_BlobStorage \
    -o json 2>&1)"; then
    log "[FAIL] CEK 3 — Linked Service LS_BlobStorage tidak bisa diakses. Error: ${ls_show}"
    log "       Next action:"
    log "       1. Jalankan ulang ./infra/deploy.sh Step 3"
    log "       2. Verifikasi linked service: az datafactory linked-service list --factory-name ${ADF_NAME} -g ${RG_NAME}"
    log "       3. Jalankan ulang: ./infra/validate.sh"
    add_action_item "Perbaiki konfigurasi LS_BlobStorage pada Data Factory."
    set_check_status 3 FAIL
    log ""
    return
  fi

  log "      - LS_BlobStorage: terlihat di Data Factory"

  local dry_run_id
  local dry_run_status
  local dry_run_ok=true

  dry_run_id="$(az datafactory pipeline create-run \
    --factory-name "${ADF_NAME}" \
    --resource-group "${RG_NAME}" \
    --name "${PIPELINE_NAME}" \
    --query runId \
    -o tsv 2>/dev/null || true)"

  if [[ -z "${dry_run_id}" ]]; then
    log "      - Dry run pipeline stub: FAIL (runId tidak didapat)"
    dry_run_ok=false
  else
    dry_run_status="$(wait_for_pipeline_status "${dry_run_id}")"
    if [[ "${dry_run_status}" == "Succeeded" || "${dry_run_status}" == "Cancelled" ]]; then
      log "      - Dry run pipeline stub (${PIPELINE_NAME}): ${dry_run_status}"
    elif [[ "${dry_run_status}" == "Failed" ]]; then
      dry_run_ok=false
      log "      - Dry run pipeline stub (${PIPELINE_NAME}): Failed"
      log "      - Query activity run untuk error..."
      az datafactory activity-run query-by-pipeline-run \
        --factory-name "${ADF_NAME}" \
        --resource-group "${RG_NAME}" \
        --run-id "${dry_run_id}" \
        --last-updated-after "2024-01-01T00:00:00Z" \
        --last-updated-before "2026-12-31T23:59:59Z" \
        -o json > "${TMP_DIR}/dryrun_activity.json" 2>/dev/null || true
      local dry_err
      dry_err="$(jq -r '.value[0].error.message // .value[0].error // "(error detail tidak tersedia)"' "${TMP_DIR}/dryrun_activity.json" 2>/dev/null || echo "(error detail tidak tersedia)")"
      log "      - Error message: ${dry_err}"
    else
      log "      - Dry run pipeline stub masih status ${dry_run_status} setelah 3 menit"
      dry_run_ok=false
    fi
  fi

  local e2e_ok=true
  local run_suffix
  run_suffix="$(date +%H%M%S)"
  local src_blob="smoke-test/adf-e2e-source-${run_suffix}.txt"
  local sink_blob="smoke-test/adf-e2e-output-${run_suffix}.txt"
  local source_file="${TMP_DIR}/adf_e2e_source.txt"
  local downloaded_file="${TMP_DIR}/adf_e2e_downloaded.txt"
  local src_ds="DSValidateBlobSrc${run_suffix}"
  local sink_ds="DSValidateBlobSink${run_suffix}"
  local temp_pipeline="PLValidateBlobE2E${run_suffix}"
  local src_ds_file="${TMP_DIR}/src_dataset.json"
  local sink_ds_file="${TMP_DIR}/sink_dataset.json"
  local pipe_file="${TMP_DIR}/temp_pipeline.json"
  local e2e_run_id=""
  local e2e_status=""

  if [[ -z "${STORAGE_CONNECTION_STRING}" ]]; then
    e2e_ok=false
    log "      - E2E copy test: FAIL (connection string storage tidak tersedia)"
  else
    echo "panganwatch-adf-e2e-${run_suffix}" > "${source_file}"

    if ! az storage blob upload \
      --connection-string "${STORAGE_CONNECTION_STRING}" \
      --container-name raw-data \
      --name "${src_blob}" \
      --file "${source_file}" \
      --overwrite true >/dev/null 2>&1; then
      e2e_ok=false
      log "      - E2E copy test: gagal saat upload source blob"
    fi

    cat > "${src_ds_file}" <<JSON
{
  "linkedServiceName": {
    "referenceName": "LS_BlobStorage",
    "type": "LinkedServiceReference"
  },
  "type": "Binary",
  "typeProperties": {
    "location": {
      "type": "AzureBlobStorageLocation",
      "container": "raw-data",
      "folderPath": "smoke-test",
      "fileName": "adf-e2e-source-${run_suffix}.txt"
    }
  }
}
JSON

    cat > "${sink_ds_file}" <<JSON
{
  "linkedServiceName": {
    "referenceName": "LS_BlobStorage",
    "type": "LinkedServiceReference"
  },
  "type": "Binary",
  "typeProperties": {
    "location": {
      "type": "AzureBlobStorageLocation",
      "container": "predictions",
      "folderPath": "smoke-test",
      "fileName": "adf-e2e-output-${run_suffix}.txt"
    }
  }
}
JSON

    cat > "${pipe_file}" <<JSON
{
  "activities": [
    {
      "name": "CopyBlobToBlob",
      "type": "Copy",
      "dependsOn": [],
      "policy": {
        "timeout": "0.00:30:00",
        "retry": 1,
        "retryIntervalInSeconds": 15,
        "secureOutput": false,
        "secureInput": false
      },
      "typeProperties": {
        "source": {
          "type": "BinarySource"
        },
        "sink": {
          "type": "BinarySink"
        },
        "enableStaging": false
      },
      "inputs": [
        {
          "referenceName": "${src_ds}",
          "type": "DatasetReference"
        }
      ],
      "outputs": [
        {
          "referenceName": "${sink_ds}",
          "type": "DatasetReference"
        }
      ]
    }
  ]
}
JSON

    if [[ "${e2e_ok}" == "true" ]]; then
      if ! az datafactory dataset create \
        --factory-name "${ADF_NAME}" \
        --resource-group "${RG_NAME}" \
        --name "${src_ds}" \
        --properties @"${src_ds_file}" >/dev/null 2>&1; then
        e2e_ok=false
        log "      - E2E copy test: gagal create dataset source"
      fi
    fi

    if [[ "${e2e_ok}" == "true" ]]; then
      if ! az datafactory dataset create \
        --factory-name "${ADF_NAME}" \
        --resource-group "${RG_NAME}" \
        --name "${sink_ds}" \
        --properties @"${sink_ds_file}" >/dev/null 2>&1; then
        e2e_ok=false
        log "      - E2E copy test: gagal create dataset sink"
      fi
    fi

    if [[ "${e2e_ok}" == "true" ]]; then
      if ! az datafactory pipeline create \
        --factory-name "${ADF_NAME}" \
        --resource-group "${RG_NAME}" \
        --name "${temp_pipeline}" \
        --pipeline @"${pipe_file}" >/dev/null 2>&1; then
        e2e_ok=false
        log "      - E2E copy test: gagal create temporary pipeline"
      fi
    fi

    if [[ "${e2e_ok}" == "true" ]]; then
      e2e_run_id="$(az datafactory pipeline create-run \
        --factory-name "${ADF_NAME}" \
        --resource-group "${RG_NAME}" \
        --name "${temp_pipeline}" \
        --query runId \
        -o tsv 2>/dev/null || true)"

      if [[ -z "${e2e_run_id}" ]]; then
        e2e_ok=false
        log "      - E2E copy test: gagal create-run temporary pipeline"
      else
        e2e_status="$(wait_for_pipeline_status "${e2e_run_id}")"
        if [[ "${e2e_status}" != "Succeeded" ]]; then
          e2e_ok=false
          log "      - E2E copy test: gagal, status pipeline ${e2e_status}"

          az datafactory activity-run query-by-pipeline-run \
            --factory-name "${ADF_NAME}" \
            --resource-group "${RG_NAME}" \
            --run-id "${e2e_run_id}" \
            --last-updated-after "2024-01-01T00:00:00Z" \
            --last-updated-before "2026-12-31T23:59:59Z" \
            -o json > "${TMP_DIR}/e2e_activity.json" 2>/dev/null || true

          local e2e_err
          e2e_err="$(jq -r '.value[0].error.message // .value[0].error // "(error detail tidak tersedia)"' "${TMP_DIR}/e2e_activity.json" 2>/dev/null || echo "(error detail tidak tersedia)")"
          log "      - E2E error: ${e2e_err}"
        fi
      fi
    fi

    if [[ "${e2e_ok}" == "true" ]]; then
      if ! az storage blob download \
        --connection-string "${STORAGE_CONNECTION_STRING}" \
        --container-name predictions \
        --name "${sink_blob}" \
        --file "${downloaded_file}" \
        --overwrite true >/dev/null 2>&1; then
        e2e_ok=false
        log "      - E2E copy test: gagal download sink blob"
      fi
    fi

    if [[ "${e2e_ok}" == "true" ]]; then
      if ! diff -q "${source_file}" "${downloaded_file}" >/dev/null 2>&1; then
        e2e_ok=false
        log "      - E2E copy test: gagal: sink blob tidak identik dengan source"
      fi
    fi

    az datafactory pipeline delete --factory-name "${ADF_NAME}" --resource-group "${RG_NAME}" --name "${temp_pipeline}" --yes >/dev/null 2>&1 || true
    az datafactory dataset delete --factory-name "${ADF_NAME}" --resource-group "${RG_NAME}" --name "${src_ds}" --yes >/dev/null 2>&1 || true
    az datafactory dataset delete --factory-name "${ADF_NAME}" --resource-group "${RG_NAME}" --name "${sink_ds}" --yes >/dev/null 2>&1 || true
    az storage blob delete --connection-string "${STORAGE_CONNECTION_STRING}" --container-name raw-data --name "${src_blob}" >/dev/null 2>&1 || true
    az storage blob delete --connection-string "${STORAGE_CONNECTION_STRING}" --container-name predictions --name "${sink_blob}" >/dev/null 2>&1 || true
  fi

  if [[ "${dry_run_ok}" == "true" && "${e2e_ok}" == "true" ]]; then
    log "[OK] CEK 3 — Dry run pipeline tidak gagal dan E2E copy ADF->Blob berhasil."
    set_check_status 3 OK
  else
    log "[FAIL] CEK 3 — Validasi ADF belum lolos penuh (dry run atau E2E copy gagal)."
    log "       Next action:"
    log "       1. Verifikasi linked service LS_BlobStorage memakai connection string storage yang valid"
    log "       2. Pastikan ADF punya akses ke Blob dan container raw-data/predictions tersedia"
    log "       3. Jalankan ulang: ./infra/validate.sh setelah perbaikan"
    add_action_item "Perbaiki Data Factory agar pipeline dapat copy blob end-to-end tanpa status Failed."
    set_check_status 3 FAIL
  fi

  log ""
}

check_4_azure_ml() {
  log "## CEK 4 — Azure ML Workspace"

  az extension add --name ml --yes >/dev/null 2>&1 || true

  if [[ "${RG_EXISTS}" != "true" ]]; then
    log "[FAIL] CEK 4 — Skip: Resource Group belum tersedia."
    log "       Next action:"
    log "       1. Bereskan CEK 1 dulu"
    log "       2. Setelah RG ada, jalankan ulang ./infra/validate.sh"
    add_action_item "Selesaikan CEK 1 agar validasi Azure ML dapat dijalankan."
    set_check_status 4 FAIL
    log ""
    return
  fi

  local ws_json
  local ws_state
  local ws_state_arm
  local ws_ok=true

  if ws_json="$(az ml workspace show --name "${AML_WS_NAME}" --resource-group "${RG_NAME}" -o json 2>"${TMP_DIR}/cek4_ws.err")"; then
    ws_state="$(echo "${ws_json}" | jq -r '.provisioning_state // .provisioningState // "Unknown"')"
    if [[ "${ws_state}" == "Unknown" ]]; then
      ws_state_arm="$(az resource show \
        --resource-group "${RG_NAME}" \
        --resource-type Microsoft.MachineLearningServices/workspaces \
        --name "${AML_WS_NAME}" \
        --query "properties.provisioningState" \
        -o tsv 2>/dev/null || echo "Unknown")"
      if [[ -n "${ws_state_arm}" && "${ws_state_arm}" != "Unknown" ]]; then
        ws_state="${ws_state_arm}"
      fi
    fi
    if [[ "${ws_state}" == "Succeeded" ]]; then
      log "      - Workspace ${AML_WS_NAME}: provisioningState=${ws_state}"
    else
      ws_ok=false
      log "      - Workspace ${AML_WS_NAME}: FAIL provisioningState=${ws_state}"
    fi
  else
    ws_ok=false
    log "      - Workspace ${AML_WS_NAME}: FAIL $(cat "${TMP_DIR}/cek4_ws.err" 2>/dev/null || echo "workspace show gagal")"
  fi

  local cluster_json
  local cluster_state
  local cluster_prov
  local cluster_ok=true

  if cluster_json="$(az ml compute show --name "${AML_CLUSTER_NAME}" --workspace-name "${AML_WS_NAME}" --resource-group "${RG_NAME}" -o json 2>"${TMP_DIR}/cek4_cluster.err")"; then
    cluster_state="$(echo "${cluster_json}" | jq -r '.state // .properties.state // "Unknown"')"
    cluster_prov="$(echo "${cluster_json}" | jq -r '.provisioning_state // .provisioningState // "Unknown"')"
    if [[ "${cluster_prov}" == "Failed" || "${cluster_state}" == "Failed" ]]; then
      cluster_ok=false
      log "      - Compute ${AML_CLUSTER_NAME}: FAIL state=${cluster_state}, provisioning=${cluster_prov}"
    elif [[ "${cluster_prov}" == "Succeeded" ]]; then
      log "      - Compute ${AML_CLUSTER_NAME}: state=${cluster_state}, provisioning=${cluster_prov}"
    elif [[ "${cluster_state}" == "Unknown" && "${cluster_prov}" == "Unknown" ]]; then
      cluster_ok=false
      log "      - Compute ${AML_CLUSTER_NAME}: FAIL state/provisioning sama-sama Unknown"
    else
      log "      - Compute ${AML_CLUSTER_NAME}: state=${cluster_state}, provisioning=${cluster_prov}"
    fi
  else
    cluster_ok=false
    log "      - Compute ${AML_CLUSTER_NAME}: FAIL $(cat "${TMP_DIR}/cek4_cluster.err" 2>/dev/null || echo "compute show gagal")"
  fi

  local data_upload_ok=true
  local notebook_source="${REPO_ROOT}/notebooks/01_eda.ipynb"
  local notebook_tmp="${TMP_DIR}/test_notebook.ipynb"

  if [[ -f "${notebook_source}" ]]; then
    cp "${notebook_source}" "${notebook_tmp}"

    local upload_id
    if upload_id="$(az ml data create \
      --name smoke-test-data \
      --version 1 \
      --type uri_file \
      --path "${notebook_tmp}" \
      --workspace-name "${AML_WS_NAME}" \
      --resource-group "${RG_NAME}" \
      --query id \
      -o tsv 2>"${TMP_DIR}/cek4_data.err")"; then
      if [[ -n "${upload_id}" ]]; then
        log "      - Upload test notebook ke AML data asset: OK (smoke-test-data:1)"
      else
        log "      - Upload test notebook: WARN create command sukses tapi id kosong"
        data_upload_ok=false
      fi
    else
      if grep -qi "already exists" "${TMP_DIR}/cek4_data.err" 2>/dev/null; then
        local alt_version
        alt_version="$(date +%Y%m%d%H%M%S)"
        local upload_retry_id
        if upload_retry_id="$(az ml data create \
          --name smoke-test-data \
          --version "${alt_version}" \
          --type uri_file \
          --path "${notebook_tmp}" \
          --workspace-name "${AML_WS_NAME}" \
          --resource-group "${RG_NAME}" \
          --query id \
          -o tsv 2>"${TMP_DIR}/cek4_data_retry.err")"; then
          if [[ -n "${upload_retry_id}" ]]; then
            log "      - Upload test notebook: WARN version 1 sudah ada, sukses pakai version ${alt_version}"
            data_upload_ok=false
          else
            log "      - Upload test notebook: WARN retry sukses tapi id kosong"
            data_upload_ok=false
          fi
        else
          log "      - Upload test notebook: WARN gagal (detail: $(cat "${TMP_DIR}/cek4_data_retry.err" 2>/dev/null || echo "upload retry gagal"))"
          data_upload_ok=false
        fi
      else
        log "      - Upload test notebook: WARN gagal (detail: $(cat "${TMP_DIR}/cek4_data.err" 2>/dev/null || echo "upload gagal"))"
        data_upload_ok=false
      fi
    fi
  else
    log "      - Upload test notebook: WARN file ${notebook_source} tidak ditemukan"
    data_upload_ok=false
  fi

  if [[ "${ws_ok}" == "true" && "${cluster_ok}" == "true" && "${data_upload_ok}" == "true" ]]; then
    log "[OK] CEK 4 — Workspace AML, compute cluster, dan upload smoke data berhasil."
    set_check_status 4 OK
  elif [[ "${ws_ok}" == "true" && "${cluster_ok}" == "true" ]]; then
    log "[WARN] CEK 4 — Resource AML utama sehat, tetapi upload smoke data perlu perhatian."
    set_check_status 4 WARN
  else
    log "[FAIL] CEK 4 — Workspace/compute AML belum sehat."
    log "       Next action:"
    log "       1. Jalankan ulang ./infra/deploy.sh Step 4"
    log "       2. Cek kuota VM dan region untuk Standard_DS2_v2"
    log "       3. Jalankan ulang: ./infra/validate.sh"
    add_action_item "Perbaiki Azure ML workspace/compute agar tidak berada pada state Failed."
    set_check_status 4 FAIL
  fi

  log ""
}

check_5_anomaly_detector() {
  log "## CEK 5 — Azure Anomaly Detector"

  if [[ "${RG_EXISTS}" != "true" ]]; then
    log "[FAIL] CEK 5 — Skip: Resource Group belum tersedia."
    log "       Next action:"
    log "       1. Bereskan CEK 1 dulu"
    log "       2. Setelah RG ada, jalankan ulang ./infra/validate.sh"
    add_action_item "Selesaikan CEK 1 agar validasi Anomaly Detector dapat dijalankan."
    set_check_status 5 FAIL
    log ""
    return
  fi

  local endpoint="${ANOMALY_DETECTOR_ENDPOINT:-}"
  local key="${ANOMALY_DETECTOR_KEY:-}"

  if [[ -z "${endpoint}" ]]; then
    endpoint="$(az keyvault secret show --vault-name "${KEYVAULT_NAME}" --name ANOMALY-DETECTOR-ENDPOINT --query value -o tsv 2>/dev/null || true)"
  fi

  if [[ -z "${key}" ]]; then
    key="$(az keyvault secret show --vault-name "${KEYVAULT_NAME}" --name ANOMALY-DETECTOR-KEY --query value -o tsv 2>/dev/null || true)"
  fi

  if [[ -z "${endpoint}" || -z "${key}" ]]; then
    log "[FAIL] CEK 5 — Endpoint/key Anomaly Detector tidak tersedia (env var & Key Vault gagal)."
    log "       Next action:"
    log "       1. Verifikasi secret ANOMALY-DETECTOR-KEY dan ANOMALY-DETECTOR-ENDPOINT di Key Vault"
    log "       2. Jika kosong, isi ulang secret setelah deploy Step 5 dan Step 7"
    log "       3. Jalankan ulang: ./infra/validate.sh"
    add_action_item "Perbaiki secret Anomaly Detector di Key Vault agar endpoint dan key tidak kosong."
    set_check_status 5 FAIL
    log ""
    return
  fi

  local py_out
  local py_code

  py_out="$(ANOMALY_DETECTOR_ENDPOINT="${endpoint}" ANOMALY_DETECTOR_KEY="${key}" python3 <<'PY'
import datetime
import json
import os
import sys
import urllib.error
import urllib.request

endpoint = os.environ.get("ANOMALY_DETECTOR_ENDPOINT", "").rstrip("/")
key = os.environ.get("ANOMALY_DETECTOR_KEY", "")

if not endpoint or not key:
    print("[FAIL] endpoint/key kosong")
    sys.exit(1)

base_date = datetime.datetime(2024, 1, 1)
series = []
for i in range(28):
    series.append(
        {
            "timestamp": (base_date + datetime.timedelta(days=i)).isoformat(),
            "value": 13000 + i * 100 + (500 if i % 7 == 0 else 0),
        }
    )
series.append(
    {
        "timestamp": (base_date + datetime.timedelta(days=28)).isoformat(),
        "value": 25000,
    }
)
series.append(
    {
        "timestamp": (base_date + datetime.timedelta(days=29)).isoformat(),
        "value": 26000,
    }
)

body = {"series": series, "granularity": "daily"}
url = f"{endpoint}/anomalydetector/v1.0/timeseries/entire/detect"
req = urllib.request.Request(
    url,
    data=json.dumps(body).encode("utf-8"),
    headers={
        "Ocp-Apim-Subscription-Key": key,
        "Content-Type": "application/json",
    },
    method="POST",
)

try:
    with urllib.request.urlopen(req, timeout=60) as resp:
        payload = json.loads(resp.read().decode("utf-8"))
except urllib.error.HTTPError as e:
    detail = e.read().decode("utf-8", errors="replace")
    print(f"[FAIL] Status {e.code}: {detail}")
    sys.exit(1)
except Exception as e:
    print(f"[FAIL] Request error: {e}")
    sys.exit(1)

flags = payload.get("isAnomaly", [])
anomalies = [idx for idx, flag in enumerate(flags) if flag]

if 28 in anomalies and 29 in anomalies:
    print(f"[OK] Anomaly Detector — ditemukan {len(anomalies)} anomali di index: {anomalies}")
    print("     Expected: index 28 dan 29 masuk anomali")
    sys.exit(0)

print(f"[WARN] Endpoint aktif, namun anomali terdeteksi pada index: {anomalies}")
print("       Expected: index 28 dan 29 seharusnya terdeteksi")
sys.exit(2)
PY
)"
  py_code=$?

  if [[ "${py_code}" -eq 0 ]]; then
    log "${py_out}"
    log "[OK] CEK 5 — API Anomaly Detector merespons 200 dan mendeteksi anomali utama."
    set_check_status 5 OK
  elif [[ "${py_code}" -eq 2 ]]; then
    log "${py_out}"
    log "[WARN] CEK 5 — Endpoint Anomaly Detector aktif, tetapi hasil deteksi perlu review."
    set_check_status 5 WARN
  else
    log "${py_out}"
    log "[FAIL] CEK 5 — Request ke Anomaly Detector gagal."
    log "       Next action:"
    log "       1. Verifikasi key/endpoint dari resource anomdet-panganwatch"
    log "       2. Cek network/firewall dan kuota F0"
    log "       3. Jalankan ulang: ./infra/validate.sh"
    add_action_item "Perbaiki koneksi atau kredensial Azure Anomaly Detector hingga request detect berhasil (HTTP 200)."
    set_check_status 5 FAIL
  fi

  log ""
}

check_6_keyvault() {
  log "## CEK 6 — Key Vault"

  if [[ "${RG_EXISTS}" != "true" ]]; then
    log "[FAIL] CEK 6 — Skip: Resource Group belum tersedia."
    log "       Next action:"
    log "       1. Bereskan CEK 1 dulu"
    log "       2. Setelah RG ada, jalankan ulang ./infra/validate.sh"
    add_action_item "Selesaikan CEK 1 agar validasi Key Vault dapat dijalankan."
    set_check_status 6 FAIL
    log ""
    return
  fi

  local secret_json
  local secret_value
  local secret_content_type
  local read_ok=true

  secret_json="$(az keyvault secret show --vault-name "${KEYVAULT_NAME}" --name ANOMALY-DETECTOR-KEY -o json 2>&1)"

  if echo "${secret_json}" | jq . >/dev/null 2>&1; then
    secret_value="$(echo "${secret_json}" | jq -r '.value // ""')"
    secret_content_type="$(echo "${secret_json}" | jq -r '.contentType // ""')"

    if [[ -z "${secret_value}" ]]; then
      read_ok=false
      log "      - Secret ANOMALY-DETECTOR-KEY: FAIL value kosong"
    else
      if [[ -n "${secret_content_type}" ]]; then
        log "      - Secret ANOMALY-DETECTOR-KEY: value ada, contentType='${secret_content_type}'"
      else
        log "      - Secret ANOMALY-DETECTOR-KEY: value ada, contentType belum diisi"
      fi
    fi
  else
    read_ok=false
    log "      - Secret ANOMALY-DETECTOR-KEY: FAIL ${secret_json}"
  fi

  local func_principal_id
  local policy_secret_get
  local mi_policy_ok=false
  local list_cmd_ok=false

  func_principal_id="$(az functionapp identity show --name "${FUNCTION_APP_NAME}" --resource-group "${RG_NAME}" --query principalId -o tsv 2>/dev/null || true)"

  if [[ -n "${func_principal_id}" ]]; then
    policy_secret_get="$(az keyvault show \
      --name "${KEYVAULT_NAME}" \
      --query "contains(join(',', properties.accessPolicies[?objectId=='${func_principal_id}'].permissions.secrets | [0]), 'get')" \
      -o tsv 2>/dev/null || echo "false")"

    if [[ "${policy_secret_get}" == "true" ]]; then
      mi_policy_ok=true
      log "      - Access policy MI Functions: GET secret terkonfigurasi"
    else
      log "      - Access policy MI Functions: FAIL GET secret belum terlihat"
    fi
  else
    log "      - Access policy MI Functions: FAIL principalId tidak ditemukan"
  fi

  if az keyvault secret list --vault-name "${KEYVAULT_NAME}" --maxresults 5 -o json >/dev/null 2>&1; then
    list_cmd_ok=true
    log "      - az keyvault secret list: berhasil dengan credential user CLI saat ini"
  else
    log "      - az keyvault secret list: gagal dengan credential user CLI saat ini"
  fi

  if [[ "${read_ok}" == "true" && "${mi_policy_ok}" == "true" ]]; then
    if [[ -n "${secret_content_type}" ]]; then
      if [[ "${list_cmd_ok}" == "true" ]]; then
        log "[WARN] CEK 6 — Secret dapat dibaca dan policy MI Functions terpasang, namun test langsung memakai identity Functions tidak bisa dieksekusi dari host lokal."
      else
        log "[WARN] CEK 6 — Policy MI Functions terpasang, tapi listing secret dengan user saat ini gagal."
      fi
      set_check_status 6 WARN
    else
      log "[WARN] CEK 6 — Value secret ada, tapi contentType belum diisi dan test runtime MI belum bisa dilakukan langsung dari host lokal."
      set_check_status 6 WARN
    fi
  else
    log "[FAIL] CEK 6 — Validasi Key Vault/managed identity belum lolos."
    log "       Next action:"
    log "       1. Jalankan ulang ./infra/deploy.sh Step 7 untuk reset policy dan secret"
    log "       2. Pastikan principalId Functions App ada di access policy dengan permission get"
    log "       3. Jalankan ulang: ./infra/validate.sh"
    add_action_item "Perbaiki Key Vault secret dan access policy untuk managed identity Functions App."
    set_check_status 6 FAIL
  fi

  log ""
}

print_summary() {
  count_final_statuses

  local masked_sub
  masked_sub="$(mask_subscription "${SUBSCRIPTION_ID}")"

  log "════════════════════════════════"
  log " SMOKE TEST SUMMARY — PanganWatch ID"
  log " Waktu       : $(date '+%Y-%m-%d %H:%M:%S %Z')"
  log " Subscription: ${masked_sub}"
  log "════════════════════════════════"
  log " OK   : ${OK_COUNT} / 6"
  log " WARN : ${WARN_COUNT} / 6"
  log " FAIL : ${FAIL_COUNT} / 6"
  log ""

  if [[ "${FAIL_COUNT}" -gt 0 ]]; then
    log "Action items sebelum development bisa dimulai:"
    local i=1
    local item
    for item in "${ACTION_ITEMS[@]:-}"; do
      log "${i}. ${item}"
      i=$((i + 1))
    done
    if [[ "${#ACTION_ITEMS[@]}" -eq 0 ]]; then
      log "1. Tinjau detail [FAIL] di atas dan perbaiki resource terkait."
    fi
  fi

  log ""
  log "Report saved: ${REPORT_FILE}"
}

main() {
  ensure_prerequisites
  check_1_resource_group
  check_2_storage_and_containers
  check_3_adf_blob_e2e
  check_4_azure_ml
  check_5_anomaly_detector
  check_6_keyvault
  print_summary
}

main "$@"
