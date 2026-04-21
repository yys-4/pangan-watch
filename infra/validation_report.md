# Validation Report - PanganWatch ID

Generated at: 2026-04-21 08:53:39 WIB

## CEK 1 — Resource Group
[OK] CEK 1 — Resource Group provisioningState=Succeeded

## CEK 2 — Storage Account & Containers
      - raw-data: upload/list/download/diff/delete OK
      - processed-data: upload/list/download/diff/delete OK
      - model-artifacts: upload/list/download/diff/delete OK
      - predictions: upload/list/download/diff/delete OK
      - web-exports: upload/list/download/diff/delete OK
[OK] CEK 2 — Semua 5 container lolos smoke test data plane.

## CEK 3 — Azure Data Factory Koneksi ke Storage (End-to-End)
      - LS_BlobStorage: terlihat di Data Factory
      - Dry run pipeline stub (PL_IngestHargaHarian): Succeeded
[OK] CEK 3 — Dry run pipeline tidak gagal dan E2E copy ADF->Blob berhasil.

## CEK 4 — Azure ML Workspace
      - Workspace aml-panganwatch: provisioningState=Succeeded
      - Compute cpu-cluster-sm: state=Unknown, provisioning=Succeeded
      - Upload test notebook: WARN version 1 sudah ada, sukses pakai version 20260421085537
[WARN] CEK 4 — Resource AML utama sehat, tetapi upload smoke data perlu perhatian.

## CEK 5 — Azure Anomaly Detector
[FAIL] Request error: <urlopen error [Errno 8] nodename nor servname provided, or not known>
[FAIL] CEK 5 — Request ke Anomaly Detector gagal.
       Cara fix:
       1. Verifikasi key/endpoint dari resource anomdet-panganwatch
       2. Cek network/firewall dan kuota F0
       3. Jalankan ulang ./infra/validate.sh

## CEK 6 — Key Vault
      - Secret ANOMALY-DETECTOR-KEY: value ada, contentType='text/plain'
      - Access policy MI Functions: GET secret terkonfigurasi
      - az keyvault secret list: berhasil dengan credential user CLI saat ini
[WARN] CEK 6 — Secret dapat dibaca dan policy MI Functions terpasang, namun test langsung memakai identity Functions tidak bisa dieksekusi dari host lokal.

════════════════════════════════
 SMOKE TEST SUMMARY — PanganWatch ID
 Waktu       : 2026-04-21 08:55:48 WIB
 Subscription: xxxx-xxxx-xxxx-7c76
════════════════════════════════
 OK   : 3 / 6
 WARN : 2 / 6
 FAIL : 1 / 6

Action items sebelum development bisa dimulai:
1. Perbaiki koneksi atau kredensial Azure Anomaly Detector hingga request detect berhasil (HTTP 200).

Report saved: /Users/muhammadayyas/Documents/prediksi-pangan/infra/validation_report.md
