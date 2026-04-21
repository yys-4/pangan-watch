# 01 Data Discovery — Sistem Prediksi & Stabilisasi Harga Komoditas Pangan Indonesia

## Ringkasan sumber data

| Dataset | Sumber | URL | Format | Rentang | Kota/Prov | Freq | Login? | Status |
|---|---|---|---|---|---|---|---|---|
| Harga Kemendag (API publik SP2KP) | Kemendag | https://api-sp2kp.kemendag.go.id/report/api/average-price/export-variant-daily-json | JSON (diubah ke CSV) | **Data tersedia 2024-2026** (permintaan 2022-2023 menghasilkan kosong) | Kab/Kota nasional (511 kab/kota pada 2024) | Harian | Tidak | **PARTIAL** |
| Panel Harga Pangan Kemendag (legacy) | Kemendag | https://panelharga.kemendag.go.id | - | - | - | - | - | **TIDAK_DITEMUKAN** (domain tidak ter-resolve dari environment ini) |
| Satu Data Perdagangan (harga pangan) | Kemendag | https://satudata.kemendag.go.id/katalog-data | HTML/portal | N/A | N/A | N/A | Sebagian fitur butuh login | **PARTIAL** |
| Data.go.id (query harga pangan harian/panel harga) | Portal SDI | https://data.go.id/dataset?q=harga+pangan | HTML | bervariasi | bervariasi | bervariasi | Campuran | **PARTIAL** |
| Curah hujan BMKG | BMKG | https://dataonline.bmkg.go.id | Web portal | 2022-2024 diminta | kota/stasiun | bervariasi | Ya/akses layanan | **PERLU_AKSES** |
| Curah hujan alternatif BMKG | Open-Meteo | https://archive-api.open-meteo.com/v1/archive | JSON (diubah ke CSV) | 2022-01 s.d. 2024-12 | 7 kota (Jakarta, Surabaya, Makassar, Medan, Bandung, Semarang, Yogyakarta) | Harian (diagregasi bulanan) | Tidak | **TERSEDIA** |
| Produksi padi BPS per provinsi (utama) | BPS | https://www.bps.go.id | - | 2020-2024 diminta | provinsi | tahunan | Tidak | **PERLU_AKSES** (Cloudflare challenge 403) |
| Produksi padi BPS (tautan publik yang bisa diunduh) | Data Aceh (BPS Aceh via data.go.id) | https://data.acehprov.go.id/dataset/9d871d6c-7467-4733-836a-462591cd1986/resource/3d2f4c75-f73e-4b8e-be1c-fda7fb4d8701/download/produksi-padi-dan-beras-provinsi-aceh.csv | CSV | 2018-2023 (berdasarkan file) | 1 provinsi (Aceh) | Tahunan | Tidak | **PARTIAL** |
| Impor beras/cabai/bawang bulanan BPS | BPS / data.go.id | https://www.bps.go.id, https://data.go.id/dataset/dataset/impor-beras | - | 2022-2024 diminta | nasional | bulanan | Campuran | **PERLU_AKSES** (BPS 403; link impor-beras yang terdeteksi tidak tersedia/404) |
| Harga produsen gabah (BPS) | BPS / data.go.id | https://www.bps.go.id, https://data.go.id/dataset/dataset/kasus-harga-gabah-di-bawah-harga-pembelian-pemerintah-hpp-bulanan | CSV (tautan internal terdeteksi) | historis multi-tahun | nasional | bulanan | Campuran | **PERLU_AKSES** (tautan resource BPS terdeteksi ke host internal `10.42.0.15`) |
| Kaggle fallback | Kaggle | https://www.kaggle.com/search?q=Indonesia+food+price | HTML (JS rendered) | - | - | - | Umumnya perlu login untuk download | **PARTIAL** (metadata hasil pencarian tidak dapat diekstrak tanpa rendering JS) |

## Struktur folder hasil

```text
./data/raw/
├── harga_pangan_kemendag_2022.csv
├── harga_pangan_kemendag_2023.csv
├── harga_pangan_kemendag_2024.csv
├── cuaca_bmkg_kota.csv
├── produksi_padi_bps.csv
├── impor_komoditas_bps.csv
└── kalender_musiman.csv
```

## Ringkasan file yang berhasil dibuat

### File: `harga_pangan_kemendag_2022.csv`
- Ukuran: 0.000 MB
- Jumlah baris: 0
- Kolom: `[tanggal, kode_kab_kota, nama_kab_kota, komoditas, variant_id, harga_rp_per_satuan, sumber, catatan]`
- Contoh 3 baris pertama: *(tidak ada data; hanya header)*

### File: `harga_pangan_kemendag_2023.csv`
- Ukuran: 0.000 MB
- Jumlah baris: 0
- Kolom: `[tanggal, kode_kab_kota, nama_kab_kota, komoditas, variant_id, harga_rp_per_satuan, sumber, catatan]`
- Contoh 3 baris pertama: *(tidak ada data; hanya header)*

### File: `harga_pangan_kemendag_2024.csv`
- Ukuran: 112.660 MB
- Jumlah baris: 1,149,394
- Kolom: `[tanggal, kode_kab_kota, nama_kab_kota, komoditas, variant_id, harga_rp_per_satuan, sumber, catatan]`
- Contoh 3 baris pertama:
  1. `2024-01-01,1101,Kab. Aceh Selatan,Beras Medium,52,0,api-sp2kp.kemendag.go.id,level=2 (kab/kota)`
  2. `2024-01-02,1101,Kab. Aceh Selatan,Beras Medium,52,0,api-sp2kp.kemendag.go.id,level=2 (kab/kota)`
  3. `2024-01-03,1101,Kab. Aceh Selatan,Beras Medium,52,0,api-sp2kp.kemendag.go.id,level=2 (kab/kota)`

### File: `cuaca_bmkg_kota.csv`
- Ukuran: 0.016 MB
- Jumlah baris: 252
- Kolom: `[kota, latitude, longitude, bulan, curah_hujan_mm, sumber]`
- Contoh 3 baris pertama:
  1. `Jakarta,-6.2088,106.8456,2022-01,232.9,open-meteo (alternatif BMKG)`
  2. `Jakarta,-6.2088,106.8456,2022-02,208.5,open-meteo (alternatif BMKG)`
  3. `Jakarta,-6.2088,106.8456,2022-03,266.1,open-meteo (alternatif BMKG)`

### File: `produksi_padi_bps.csv`
- Ukuran: 0.015 MB
- Jumlah baris: 276
- Kolom: `[bps_kode_provinsi, bps_nama_provinsi, bps_kode_kabupaten_kota, bps_nama_kabupaten_kota, tahun, jenis_produksi, jumlah_produksi, satuan]`
- Contoh 3 baris pertama:
  1. `11,Aceh,1101,Kabupaten Simeulue,2018,Padi,20200.91,Ton`
  2. `11,Aceh,1102,Kabupaten Aceh Singkil,2018,Padi,5430.41,Ton`
  3. `11,Aceh,1103,Kabupaten Aceh Selatan,2018,Padi,57573.07,Ton`

### File: `impor_komoditas_bps.csv`
- Ukuran: 0.000 MB
- Jumlah baris: 3
- Kolom: `[komoditas, tahun, bulan, volume, unit, sumber_url, status, catatan]`
- Contoh 3 baris pertama:
  1. `Beras,,,,ton,https://data.go.id/dataset/dataset/impor-beras,PERLU_AKSES,Link resource yang terdeteksi mengarah ke https://data.padangpanjang.go.id/download/2354 dan tidak tersedia (404) dari environment ini.`
  2. `Cabai,,,,ton,https://www.bps.go.id,PERLU_AKSES,Akses bps.go.id terblokir Cloudflare challenge (HTTP 403) dari environment ini.`
  3. `Bawang,,,,ton,https://www.bps.go.id,PERLU_AKSES,Akses bps.go.id terblokir Cloudflare challenge (HTTP 403) dari environment ini.`

### File: `kalender_musiman.csv`
- Ukuran: 0.002 MB
- Jumlah baris: 21
- Kolom: `[tanggal_mulai, tanggal_selesai, nama_event, tipe_event, dampak_harga]`
- Contoh 3 baris pertama:
  1. `2022-04-02,2022-05-01,Ramadan 1443 H,Keagamaan,Naik (permintaan pangan meningkat)`
  2. `2023-03-23,2023-04-21,Ramadan 1444 H,Keagamaan,Naik (permintaan pangan meningkat)`
  3. `2024-03-12,2024-04-09,Ramadan 1445 H,Keagamaan,Naik (permintaan pangan meningkat)`

## Catatan endpoint/API penting yang ditemukan

- Endpoint harga harian publik (SP2KP):
  - `POST https://api-sp2kp.kemendag.go.id/report/api/average-price/export-variant-daily-json`
  - Parameter penting: `start_date`, `end_date`, `level`, `variant_id`, `kode_provinsi`, `kode_kab_kota`, `skip_sat_sun`.
- Endpoint token Tableau publik:
  - `GET https://api-sp2kp.kemendag.go.id/report/api/tableau/token-harga-public`
- Endpoint master wilayah/komoditas:
  - `GET https://api-sp2kp.kemendag.go.id/master/api/wilayah/provinsi?take=100`
  - `GET https://api-sp2kp.kemendag.go.id/master/api/variant?take=5000&is_public=1`
