#!/usr/bin/env bash
set -euo pipefail

TICKET_NAME="anomdet-feature-enable-$(date +%Y%m%d%H%M%S)"
PROBLEM_CLASSIFICATION="/providers/Microsoft.Support/services/3c9e9005-bd01-4331-8483-68c4c0a9c1b9/problemClassifications/b2d5e1ec-2053-e4a3-7c49-634e4b970bff"

az support in-subscription tickets create \
  --ticket-name "$TICKET_NAME" \
  --title "Enable quota/feature for Azure Anomaly Detector in subscription" \
  --description "Requesting enablement for Anomaly Detector feature/quota in subscription 1aa5688f-8a54-4118-b26e-fd4bf7187c76. Current create attempts fail for F0 and S0 with SpecialFeatureOrQuotaIdRequired. Features AllowExceptions-F0-AnomalyDetector-Preview, AllowExceptions-F0-AnomalyDetector, and AllowExceptions-S0-AnomalyDetector are Pending. Please enable required backend feature/quota so Cognitive Services AnomalyDetector account can be created in East Asia or Southeast Asia." \
  --problem-classification "$PROBLEM_CLASSIFICATION" \
  --severity minimal \
  --advanced-diagnostic-consent Yes \
  --contact-first-name Muhammad \
  --contact-last-name Ayyas \
  --contact-email muhammadayyas1003@gmail.com \
  --contact-method email \
  --contact-country IDN \
  --contact-language en-us \
  --contact-timezone "SE Asia Standard Time" \
  -o json
