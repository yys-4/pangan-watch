#!/usr/bin/env bash
set -euo pipefail

RG_NAME="rg-panganwatch-dev"
LOCATION="southeastasia"
FUNCTION_APP_NAME="func-panganwatch-api"
APPINSIGHTS_NAME="appi-panganwatch"
KEYVAULT_NAME="kv-panganwatch"

STORAGE_ACCOUNT_NAME="$(az storage account list -g "$RG_NAME" --query "[?starts_with(name,'stpanganwatch')].name | [0]" -o tsv)"
STORAGE_CONNECTION_STRING="$(az storage account show-connection-string --name "$STORAGE_ACCOUNT_NAME" --resource-group "$RG_NAME" --query connectionString -o tsv)"

if az monitor app-insights component show --app "$APPINSIGHTS_NAME" --resource-group "$RG_NAME" >/dev/null 2>&1; then
  echo "[DEPLOY] Pakai App Insights existing $APPINSIGHTS_NAME"
else
  az monitor app-insights component create --app "$APPINSIGHTS_NAME" --resource-group "$RG_NAME" --location "$LOCATION" --application-type web >/dev/null
  echo "[DEPLOY] App Insights berhasil dibuat"
fi

if az functionapp show --name "$FUNCTION_APP_NAME" --resource-group "$RG_NAME" >/dev/null 2>&1; then
  echo "[DEPLOY] Pakai Function App existing $FUNCTION_APP_NAME"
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
    --https-only true >/dev/null
  echo "[DEPLOY] Function App berhasil dibuat"
fi

FUNC_PRINCIPAL_ID="$(az functionapp identity assign --name "$FUNCTION_APP_NAME" --resource-group "$RG_NAME" --query principalId -o tsv)"
az functionapp cors add --name "$FUNCTION_APP_NAME" --resource-group "$RG_NAME" --allowed-origins "http://localhost:3000" >/dev/null || true
az functionapp cors add --name "$FUNCTION_APP_NAME" --resource-group "$RG_NAME" --allowed-origins "https://stapp-panganwatch.azurestaticapps.net" >/dev/null || true

if az keyvault show --name "$KEYVAULT_NAME" --resource-group "$RG_NAME" >/dev/null 2>&1; then
  echo "[DEPLOY] Pakai Key Vault existing $KEYVAULT_NAME"
else
  az keyvault create --name "$KEYVAULT_NAME" --resource-group "$RG_NAME" --location "$LOCATION" --sku standard --retention-days 7 --enable-rbac-authorization false >/dev/null
  echo "[DEPLOY] Key Vault berhasil dibuat"
fi

az keyvault set-policy --name "$KEYVAULT_NAME" --resource-group "$RG_NAME" --object-id "$FUNC_PRINCIPAL_ID" --secret-permissions get list >/dev/null

SUBSCRIPTION_ID="$(az account show --query id -o tsv)"
az keyvault secret set --vault-name "$KEYVAULT_NAME" --name STORAGE-CONNECTION-STRING --value "$STORAGE_CONNECTION_STRING" --content-type text/plain >/dev/null
az keyvault secret set --vault-name "$KEYVAULT_NAME" --name ANOMALY-DETECTOR-KEY --value "placeholder-unavailable-in-subscription" --content-type text/plain >/dev/null
az keyvault secret set --vault-name "$KEYVAULT_NAME" --name ANOMALY-DETECTOR-ENDPOINT --value "https://placeholder.invalid" --content-type text/plain >/dev/null
az keyvault secret set --vault-name "$KEYVAULT_NAME" --name AML-SUBSCRIPTION-ID --value "$SUBSCRIPTION_ID" --content-type text/plain >/dev/null
az keyvault secret set --vault-name "$KEYVAULT_NAME" --name AML-RESOURCE-GROUP --value "$RG_NAME" --content-type text/plain >/dev/null
az keyvault secret set --vault-name "$KEYVAULT_NAME" --name AML-WORKSPACE-NAME --value "aml-panganwatch" --content-type text/plain >/dev/null

echo "DEPLOY_STEP6_7_DONE"
echo "STORAGE_ACCOUNT=$STORAGE_ACCOUNT_NAME"
