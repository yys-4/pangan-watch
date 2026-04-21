# Infrastruktur Azure - PanganWatch ID

Panduan ini untuk setup infrastruktur Azure proyek PanganWatch ID (prediksi harga pangan berbasis ML) lewat dua jalur:
- Script CLI: `infra/deploy.sh`
- IaC Bicep: `infra/main.bicep`

Target konfigurasi: environment dev kompetisi datathon dengan biaya serendah mungkin (prioritas free tier).

## 1) Prerequisite

1. Install Azure CLI (macOS):

```bash
brew update && brew install azure-cli
```

2. Login ke Azure:

```bash
az login
```

3. Set subscription aktif:

```bash
az account set --subscription <SUBSCRIPTION_ID>
```

4. Validasi konteks akun:

```bash
az account show --output table
```

5. Pastikan role minimal `Contributor` di subscription/resource group target.

## 2) Deploy Cepat via `deploy.sh`

`infra/deploy.sh` mengeksekusi step end-to-end berikut:
1. Resource Group
2. Storage account, container, lifecycle policy
3. Data Factory, linked service, pipeline, trigger
4. Azure ML workspace + compute
5. Anomaly Detector (otomatis fallback region jika perlu)
6. Function App + App Insights + CORS
7. Key Vault + secret + access policy
8. Static Web App (source GitHub)

### Eksekusi

1. Beri execute permission:

```bash
chmod +x ./infra/deploy.sh
```

2. Jalankan:

```bash
./infra/deploy.sh
```

3. Input runtime yang diminta:
- Subscription ID
- Suffix 5 karakter untuk storage account (contoh: `a1b2c`)
- URL repo GitHub Static Web App (contoh: `https://github.com/username/panganwatch-id`)
- URL Kemendag (opsional, default sudah diset)

4. Format status output script:
- `✓ Step X ...` untuk step yang sukses
- `✗ Step gagal: ...` untuk step yang gagal
- `[WARN] ...` untuk fallback/non-blocking issue (contoh fallback Anomaly SKU)

5. Di akhir run, script menampilkan:
- Ringkasan resource terprovision
- Endpoint penting
- Estimasi biaya mode kompetisi

## 3) Deploy via Bicep

`main.bicep` bekerja di scope resource group. Jadi RG harus ada dulu.

1. Buat RG:

```bash
az group create \
  --name rg-panganwatch-dev \
  --location southeastasia \
  --tags project=panganwatch env=dev competition=datathon2026
```

2. Deploy template utama:

```bash
az deployment group create \
  --resource-group rg-panganwatch-dev \
  --template-file ./infra/main.bicep \
  --parameters storageNameSuffix=XXXXX
```

3. Jika mau sekalian hubungkan Static Web App ke repo GitHub:

```bash
az deployment group create \
  --resource-group rg-panganwatch-dev \
  --template-file ./infra/main.bicep \
  --parameters storageNameSuffix=XXXXX \
               staticWebAppSourceUrl=https://github.com/username/panganwatch-id \
               staticWebAppBranch=main
```

4. Jika Anomaly Detector F0 tidak available di `southeastasia`, override ke `eastasia`:

```bash
az deployment group create \
  --resource-group rg-panganwatch-dev \
  --template-file ./infra/main.bicep \
  --parameters storageNameSuffix=XXXXX anomalyDetectorLocation=eastasia
```

## 4) Validasi Setelah Deploy

Jalankan smoke validation:

```bash
chmod +x ./infra/validate.sh
./infra/validate.sh
```

Output report ada di:
- `infra/validation_report.md`

`validate.sh` memakai format status `[OK]`, `[WARN]`, `[FAIL]` per cek dan menyertakan `Next action` saat ada kegagalan.

## 5) Checklist Resource

Pastikan resource inti berikut tersedia:

1. Resource Group
- `rg-panganwatch-dev`

2. Storage
- `stpanganwatchXXXXX`
- Container: `raw-data`, `processed-data`, `model-artifacts`, `predictions`, `web-exports`

3. Data Factory
- `adf-panganwatch`
- Linked service: `LS_BlobStorage`, `LS_HttpKemendag`
- Pipeline: `PL_IngestHargaHarian`
- Trigger: `TR_Daily0800` (Started)

4. Azure ML
- Workspace: `aml-panganwatch`
- Compute cluster: `cpu-cluster-sm` (`min_instances=0`, `max_instances=2`)
- Compute instance: `ci-dev-notebook` (auto-stop 18:00 WIB)

5. Cognitive Services
- `anomdet-panganwatch` (prefer `F0`, fallback `S0` jika region/kuota memaksa)

6. Function App
- `func-panganwatch-api`
- Runtime Python 3.11 (Linux Consumption)
- CORS untuk localhost + domain SWA

7. Key Vault
- `kv-panganwatch`
- Secret minimum:
  - `STORAGE-CONNECTION-STRING`
  - `ANOMALY-DETECTOR-KEY`
  - `ANOMALY-DETECTOR-ENDPOINT`
  - `AML-SUBSCRIPTION-ID`
  - `AML-RESOURCE-GROUP`
  - `AML-WORKSPACE-NAME`

8. Static Web App
- `stapp-panganwatch`
- Region `eastasia`
- Build config: app `/frontend`, output `.next`

Quick check dari CLI:

```bash
az resource list -g rg-panganwatch-dev --output table
```

## 6) Troubleshooting Cepat

### A. `StorageAccountAlreadyTaken`
Root cause: nama storage account global bentrok.

Next action:
- Rerun deploy dengan suffix baru 5 karakter (contoh `k9m2q`).

### B. Command `az datafactory` / `az ml` tidak dikenali
Root cause: extension belum terpasang.

Next action:

```bash
az extension add --name datafactory --yes
az extension add --name ml --yes
```

- Jalankan ulang deployment atau validasi.

### C. Static Web App gagal saat login GitHub
Root cause: otorisasi GitHub belum valid.

Next action:
- Pastikan browser login ke GitHub.
- Pastikan repo bisa diakses akun saat ini.
- Jika repo organisasi, minta admin approve Azure CLI GitHub App.

### D. Nama Function App/Key Vault bentrok (`NameNotAvailable`)
Root cause: nama resource harus unik global.

Next action:
- Ubah nama di script/template IaC untuk environment baru, atau deploy di subscription/tenant lain.

### E. Kuota/region tidak tersedia (AML VM atau Anomaly F0)
Root cause: kapasitas SKU/region terbatas.

Next action:
- Anomaly Detector: pindah ke `eastasia`.
- AML compute: ganti VM size yang tersedia di region.
- Turunkan kapasitas atau ajukan quota increase.

---

## 7) Guardrail Biaya

Agar biaya tetap rendah di mode kompetisi:
- AML cluster tetap `min_instances=0`
- Compute instance dipakai seperlunya dan auto-stop aktif
- Tetap di kuota free tier untuk Functions, SWA, dan Anomaly Detector (jika `F0` tersedia)

Target realistis operasional kompetisi: mendekati Rp 0.
