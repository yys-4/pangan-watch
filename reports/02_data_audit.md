# 02 Data Audit - Temporal Data Quality

Tanggal audit: 2026-04-20

## Ringkasan Eksekutif

- File 2022 dan 2023 tidak memiliki baris data (hanya header), sehingga coverage rentang 2022-sekarang menjadi sangat rendah.
- File 2024 berisi data harian skala nasional dan menjadi satu-satunya sumber numerik untuk audit ini.
- Karena rentang audit diwajibkan 2022-01-01 hingga hari ini, mayoritas kombinasi (komoditas, kota) masuk kategori KRITIS untuk missing date.

## A. Struktur dan Skema

### A1. Skema Kolom Per File

| file | jumlah_baris | kolom_tanggal | format_tanggal | kolom_harga | satuan_harga | kolom_kota | kolom_komoditas | model_komoditas |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| harga_pangan_kemendag_2022.csv | 0 | tanggal | N/A (tanpa data) | harga_rp_per_satuan | Rupiah per satuan komoditas (kg/liter tidak eksplisit) | nama_kab_kota | komoditas | Long format: 1 baris = 1 kota x 1 komoditas x 1 tanggal |
| harga_pangan_kemendag_2023.csv | 0 | tanggal | N/A (tanpa data) | harga_rp_per_satuan | Rupiah per satuan komoditas (kg/liter tidak eksplisit) | nama_kab_kota | komoditas | Long format: 1 baris = 1 kota x 1 komoditas x 1 tanggal |
| harga_pangan_kemendag_2024.csv | 1149394 | tanggal | YYYY-MM-DD | harga_rp_per_satuan | Rupiah per satuan komoditas (kg/liter tidak eksplisit) | nama_kab_kota | komoditas | Long format: 1 baris = 1 kota x 1 komoditas x 1 tanggal |

Konsistensi skema antar 2022-2024: KONSISTEN

### A2. Konsistensi Nama Kota

| tahun_file | jumlah_kota_unik | jumlah_komoditas_unik |
| --- | --- | --- |
| 2022 | 0 | 0 |
| 2023 | 0 | 0 |
| 2024 | 511 | 9 |

Jumlah kode kota dengan nama berbeda antar tahun (hanya kode yang muncul >=2 tahun): 0
Catatan: tidak ada basis pembanding 2022-2023 karena kedua file kosong, sehingga cross-year city naming check praktis terbatas ke data 2024.

Contoh mapping nama_asli -> nama_standar (20 baris pertama):

| nama_asli | nama_standar |
| --- | --- |
| Kab Pegunungan Bintang | Kabupaten Pegunungan Bintang |
| Kab Timor Tengah Selatan | Kabupaten Timor Tengah Selatan |
| Kab. Aceh Barat | Kabupaten Aceh Barat |
| Kab. Aceh Barat Daya | Kabupaten Aceh Barat Daya |
| Kab. Aceh Besar | Kabupaten Aceh Besar |
| Kab. Aceh Jaya | Kabupaten Aceh Jaya |
| Kab. Aceh Selatan | Kabupaten Aceh Selatan |
| Kab. Aceh Singkil | Kabupaten Aceh Singkil |
| Kab. Aceh Tamiang | Kabupaten Aceh Tamiang |
| Kab. Aceh Tengah | Kabupaten Aceh Tengah |
| Kab. Aceh Tenggara | Kabupaten Aceh Tenggara |
| Kab. Aceh Timur | Kabupaten Aceh Timur |
| Kab. Aceh Utara | Kabupaten Aceh Utara |
| Kab. Adm. Kep. Seribu | Kabupaten Administrasi Kepulauan Seribu |
| Kab. Agam | Kabupaten Agam |
| Kab. Alor | Kabupaten Alor |
| Kab. Asahan | Kabupaten Asahan |
| Kab. Asmat | Kabupaten Asmat |
| Kab. Badung | Kabupaten Badung |
| Kab. Balangan | Kabupaten Balangan |

Mapping lengkap tersimpan di data/interim/city_name_mapping.csv
List lengkap kota unik per tahun tersimpan di data/interim/unique_cities_by_year.csv

### A3. Konsistensi Nama Komoditas

Jumlah variant_id dengan nama komoditas berbeda antar tahun (hanya yang muncul >=2 tahun): 0

Mapping nama_asli -> nama_standar:

| nama_asli | nama_standar |
| --- | --- |
| Bawang Merah | Bawang Merah |
| Bawang Putih (Honan) | Bawang Putih |
| Beras Medium | Beras Medium |
| Beras Premium | Beras Premium |
| Cabai Merah Keriting | Cabai Merah Keriting |
| Cabai Rawit Merah | Cabai Rawit Merah |
| Gula Pasir Curah | Gula Pasir Curah |
| Minyak Goreng Sawit Kemasan Premium | Minyak Goreng Sawit Kemasan Premium |
| Telur Ayam Ras | Telur Ayam Ras |

Mapping lengkap tersimpan di data/interim/commodity_name_mapping.csv
List lengkap komoditas unik per tahun tersimpan di data/interim/unique_commodities_by_year.csv

## B. Kelengkapan Temporal

### B1. Missing Dates per (Komoditas, Kota)

Rentang evaluasi: 2022-01-01 s.d. 2026-04-20 (1571 hari)

Distribusi kategori missing:

| status_missing | jumlah_kombinasi |
| --- | --- |
| KRITIS | 4387 |

20 kombinasi dengan missing terendah:

| komoditas | kota | hari_hadir | hari_missing | missing_pct | kategori |
| --- | --- | --- | --- | --- | --- |
| Bawang Merah | Kabupaten Aceh Barat | 262 | 1309 | 83.3% | KRITIS |
| Bawang Merah | Kabupaten Aceh Barat Daya | 262 | 1309 | 83.3% | KRITIS |
| Bawang Merah | Kabupaten Aceh Besar | 262 | 1309 | 83.3% | KRITIS |
| Bawang Merah | Kabupaten Aceh Jaya | 262 | 1309 | 83.3% | KRITIS |
| Bawang Merah | Kabupaten Aceh Selatan | 262 | 1309 | 83.3% | KRITIS |
| Bawang Merah | Kabupaten Aceh Singkil | 262 | 1309 | 83.3% | KRITIS |
| Bawang Merah | Kabupaten Aceh Tamiang | 262 | 1309 | 83.3% | KRITIS |
| Bawang Merah | Kabupaten Aceh Tengah | 262 | 1309 | 83.3% | KRITIS |
| Bawang Merah | Kabupaten Aceh Tenggara | 262 | 1309 | 83.3% | KRITIS |
| Bawang Merah | Kabupaten Aceh Timur | 262 | 1309 | 83.3% | KRITIS |
| Bawang Merah | Kabupaten Aceh Utara | 262 | 1309 | 83.3% | KRITIS |
| Bawang Merah | Kabupaten Administrasi Kepulauan Seribu | 262 | 1309 | 83.3% | KRITIS |
| Bawang Merah | Kabupaten Agam | 262 | 1309 | 83.3% | KRITIS |
| Bawang Merah | Kabupaten Alor | 262 | 1309 | 83.3% | KRITIS |
| Bawang Merah | Kabupaten Asahan | 262 | 1309 | 83.3% | KRITIS |
| Bawang Merah | Kabupaten Asmat | 262 | 1309 | 83.3% | KRITIS |
| Bawang Merah | Kabupaten Badung | 262 | 1309 | 83.3% | KRITIS |
| Bawang Merah | Kabupaten Balangan | 262 | 1309 | 83.3% | KRITIS |
| Bawang Merah | Kabupaten Bandung | 262 | 1309 | 83.3% | KRITIS |
| Bawang Merah | Kabupaten Bandung Barat | 262 | 1309 | 83.3% | KRITIS |

Heatmap teks (ASCII) per bulan per tahun, 1 kota terbaik per komoditas:

Legenda karakter: #>=95%, O>=80%, +=60-79%, -=30-59%, .=1-29%, spasi=0%

```text
Bawang Merah -- Kota Administrasi Jakarta Barat:
2022:              (0.0% hadir, 365 hari missing)
2023:              (0.0% hadir, 365 hari missing)
2024: ++++++++++++ (71.6% hadir, 104 hari missing)
2025:              (0.0% hadir, 365 hari missing)
2026:              (0.0% hadir, 110 hari missing)

Bawang Putih -- Kota Administrasi Jakarta Barat:
2022:              (0.0% hadir, 365 hari missing)
2023:              (0.0% hadir, 365 hari missing)
2024: ++++++++++++ (71.6% hadir, 104 hari missing)
2025:              (0.0% hadir, 365 hari missing)
2026:              (0.0% hadir, 110 hari missing)

Beras Medium -- Kota Administrasi Jakarta Barat:
2022:              (0.0% hadir, 365 hari missing)
2023:              (0.0% hadir, 365 hari missing)
2024: ++++++++++++ (71.6% hadir, 104 hari missing)
2025:              (0.0% hadir, 365 hari missing)
2026:              (0.0% hadir, 110 hari missing)

Beras Premium -- Kota Administrasi Jakarta Barat:
2022:              (0.0% hadir, 365 hari missing)
2023:              (0.0% hadir, 365 hari missing)
2024: ++++++++++++ (71.6% hadir, 104 hari missing)
2025:              (0.0% hadir, 365 hari missing)
2026:              (0.0% hadir, 110 hari missing)

Cabai Merah Keriting -- Kota Administrasi Jakarta Barat:
2022:              (0.0% hadir, 365 hari missing)
2023:              (0.0% hadir, 365 hari missing)
2024: ++++++++++++ (71.6% hadir, 104 hari missing)
2025:              (0.0% hadir, 365 hari missing)
2026:              (0.0% hadir, 110 hari missing)

Cabai Rawit Merah -- Kota Administrasi Jakarta Barat:
2022:              (0.0% hadir, 365 hari missing)
2023:              (0.0% hadir, 365 hari missing)
2024: ++++++++++++ (71.6% hadir, 104 hari missing)
2025:              (0.0% hadir, 365 hari missing)
2026:              (0.0% hadir, 110 hari missing)

Gula Pasir Curah -- Kota Administrasi Jakarta Barat:
2022:              (0.0% hadir, 365 hari missing)
2023:              (0.0% hadir, 365 hari missing)
2024: ++++++++++++ (71.6% hadir, 104 hari missing)
2025:              (0.0% hadir, 365 hari missing)
2026:              (0.0% hadir, 110 hari missing)

Minyak Goreng Sawit Kemasan Premium -- Kota Administrasi Jakarta Barat:
2022:              (0.0% hadir, 365 hari missing)
2023:              (0.0% hadir, 365 hari missing)
2024: ++++++++++++ (71.6% hadir, 104 hari missing)
2025:              (0.0% hadir, 365 hari missing)
2026:              (0.0% hadir, 110 hari missing)

Telur Ayam Ras -- Kota Administrasi Jakarta Barat:
2022:              (0.0% hadir, 365 hari missing)
2023:              (0.0% hadir, 365 hari missing)
2024: ++++++++++++ (71.6% hadir, 104 hari missing)
2025:              (0.0% hadir, 365 hari missing)
2026:              (0.0% hadir, 110 hari missing)
```

Hasil lengkap missing per kombinasi tersimpan di data/interim/missing_by_combo.csv

### B2. Gap Analysis Temporal

Tabel berikut menampilkan 20 kombinasi dengan gap terpanjang (overall) serta longest internal gap pada periode aktif data.

| komoditas | kota | longest_gap_hari | longest_gap_mulai | longest_gap_selesai | longest_internal_gap_hari | longest_internal_gap_mulai | longest_internal_gap_selesai | pola_missing_hari | event_overlap_gap_terpanjang |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Bawang Merah | Kota Administrasi Jakarta Barat | 730 | 2022-01-01 | 2023-12-31 | 2 | 2024-01-06 | 2024-01-07 | MINGGU,SABTU | Ramadan 1443 H; Ramadan 1444 H; Idul Fitri 1443 H; ... (+12 event) |
| Bawang Merah | Kota Administrasi Jakarta Pusat | 730 | 2022-01-01 | 2023-12-31 | 2 | 2024-01-06 | 2024-01-07 | MINGGU,SABTU | Ramadan 1443 H; Ramadan 1444 H; Idul Fitri 1443 H; ... (+12 event) |
| Bawang Putih | Kota Administrasi Jakarta Barat | 730 | 2022-01-01 | 2023-12-31 | 2 | 2024-01-06 | 2024-01-07 | MINGGU,SABTU | Ramadan 1443 H; Ramadan 1444 H; Idul Fitri 1443 H; ... (+12 event) |
| Bawang Putih | Kota Administrasi Jakarta Pusat | 730 | 2022-01-01 | 2023-12-31 | 2 | 2024-01-06 | 2024-01-07 | MINGGU,SABTU | Ramadan 1443 H; Ramadan 1444 H; Idul Fitri 1443 H; ... (+12 event) |
| Beras Medium | Kota Administrasi Jakarta Barat | 730 | 2022-01-01 | 2023-12-31 | 2 | 2024-01-06 | 2024-01-07 | MINGGU,SABTU | Ramadan 1443 H; Ramadan 1444 H; Idul Fitri 1443 H; ... (+12 event) |
| Beras Medium | Kota Administrasi Jakarta Pusat | 730 | 2022-01-01 | 2023-12-31 | 2 | 2024-01-06 | 2024-01-07 | MINGGU,SABTU | Ramadan 1443 H; Ramadan 1444 H; Idul Fitri 1443 H; ... (+12 event) |
| Beras Premium | Kota Administrasi Jakarta Barat | 730 | 2022-01-01 | 2023-12-31 | 2 | 2024-01-06 | 2024-01-07 | MINGGU,SABTU | Ramadan 1443 H; Ramadan 1444 H; Idul Fitri 1443 H; ... (+12 event) |
| Beras Premium | Kota Administrasi Jakarta Pusat | 730 | 2022-01-01 | 2023-12-31 | 2 | 2024-01-06 | 2024-01-07 | MINGGU,SABTU | Ramadan 1443 H; Ramadan 1444 H; Idul Fitri 1443 H; ... (+12 event) |
| Cabai Merah Keriting | Kota Administrasi Jakarta Barat | 730 | 2022-01-01 | 2023-12-31 | 2 | 2024-01-06 | 2024-01-07 | MINGGU,SABTU | Ramadan 1443 H; Ramadan 1444 H; Idul Fitri 1443 H; ... (+12 event) |
| Cabai Merah Keriting | Kota Administrasi Jakarta Pusat | 730 | 2022-01-01 | 2023-12-31 | 2 | 2024-01-06 | 2024-01-07 | MINGGU,SABTU | Ramadan 1443 H; Ramadan 1444 H; Idul Fitri 1443 H; ... (+12 event) |
| Cabai Rawit Merah | Kota Administrasi Jakarta Barat | 730 | 2022-01-01 | 2023-12-31 | 2 | 2024-01-06 | 2024-01-07 | MINGGU,SABTU | Ramadan 1443 H; Ramadan 1444 H; Idul Fitri 1443 H; ... (+12 event) |
| Cabai Rawit Merah | Kota Administrasi Jakarta Pusat | 730 | 2022-01-01 | 2023-12-31 | 2 | 2024-01-06 | 2024-01-07 | MINGGU,SABTU | Ramadan 1443 H; Ramadan 1444 H; Idul Fitri 1443 H; ... (+12 event) |
| Gula Pasir Curah | Kota Administrasi Jakarta Barat | 730 | 2022-01-01 | 2023-12-31 | 2 | 2024-01-06 | 2024-01-07 | MINGGU,SABTU | Ramadan 1443 H; Ramadan 1444 H; Idul Fitri 1443 H; ... (+12 event) |
| Gula Pasir Curah | Kota Administrasi Jakarta Pusat | 730 | 2022-01-01 | 2023-12-31 | 2 | 2024-01-06 | 2024-01-07 | MINGGU,SABTU | Ramadan 1443 H; Ramadan 1444 H; Idul Fitri 1443 H; ... (+12 event) |
| Minyak Goreng Sawit Kemasan Premium | Kota Administrasi Jakarta Barat | 730 | 2022-01-01 | 2023-12-31 | 2 | 2024-01-06 | 2024-01-07 | MINGGU,SABTU | Ramadan 1443 H; Ramadan 1444 H; Idul Fitri 1443 H; ... (+12 event) |
| Minyak Goreng Sawit Kemasan Premium | Kota Administrasi Jakarta Pusat | 730 | 2022-01-01 | 2023-12-31 | 2 | 2024-01-06 | 2024-01-07 | MINGGU,SABTU | Ramadan 1443 H; Ramadan 1444 H; Idul Fitri 1443 H; ... (+12 event) |
| Telur Ayam Ras | Kota Administrasi Jakarta Barat | 730 | 2022-01-01 | 2023-12-31 | 2 | 2024-01-06 | 2024-01-07 | MINGGU,SABTU | Ramadan 1443 H; Ramadan 1444 H; Idul Fitri 1443 H; ... (+12 event) |
| Telur Ayam Ras | Kota Administrasi Jakarta Pusat | 730 | 2022-01-01 | 2023-12-31 | 2 | 2024-01-06 | 2024-01-07 | MINGGU,SABTU | Ramadan 1443 H; Ramadan 1444 H; Idul Fitri 1443 H; ... (+12 event) |

Kombinasi dengan pola missing dominan Minggu: 4387
Kombinasi dengan pola missing dominan Sabtu: 4387
Kombinasi dengan gap terpanjang (overall) yang overlap event kalender musiman: 4387
Catatan: gap terpanjang overall didominasi periode di luar cakupan data sumber 2024 (sebelum 2024 dan sesudah 2024), sehingga untuk gangguan operasional harian lebih relevan membaca kolom longest_internal_gap_hari.

## C. Kualitas Nilai Harga

### C1. Statistik Deskriptif per Komoditas (harga > 0)

| komoditas_std | mean | median | std | min | max | p5 | p25 | p75 | p95 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Bawang Merah | 36.623,06 | 35.000,00 | 13.387,64 | 10.000,00 | 100.000,00 | 20.000,00 | 27.333,00 | 43.333,00 | 60.000,00 |
| Bawang Putih | 41.552,13 | 40.000,00 | 8.578,86 | 20.000,00 | 100.000,00 | 33.667,00 | 37.000,00 | 45.000,00 | 56.167,00 |
| Beras Medium | 14.335,45 | 14.000,00 | 2.961,97 | 10.000,00 | 50.000,00 | 12.000,00 | 13.000,00 | 15.000,00 | 17.000,00 |
| Beras Premium | 16.023,43 | 15.667,00 | 3.047,62 | 11.000,00 | 62.500,00 | 13.500,00 | 14.617,00 | 17.000,00 | 18.500,00 |
| Cabai Merah Keriting | 45.765,90 | 40.000,00 | 20.812,81 | 10.000,00 | 180.000,00 | 20.000,00 | 30.000,00 | 56.667,00 | 82.000,00 |
| Cabai Rawit Merah | 52.718,64 | 48.333,00 | 22.905,69 | 10.000,00 | 180.000,00 | 25.000,00 | 35.000,00 | 65.000,00 | 96.667,00 |
| Gula Pasir Curah | 17.964,00 | 18.000,00 | 2.185,35 | 13.000,00 | 40.000,00 | 16.000,00 | 17.000,00 | 18.000,00 | 20.000,00 |
| Minyak Goreng Sawit Kemasan Premium | 20.810,30 | 20.000,00 | 3.802,05 | 13.000,00 | 60.000,00 | 17.333,00 | 18.667,00 | 22.000,00 | 25.000,00 |
| Telur Ayam Ras | 30.573,99 | 29.000,00 | 7.289,54 | 17.000,00 | 130.000,00 | 25.000,00 | 27.000,00 | 32.000,00 | 40.000,00 |

### C2. Deteksi Outlier (IQR 3x)

| komoditas_std | flag | jumlah |
| --- | --- | --- |
| Bawang Merah | LIKELY_ERROR | 279 |
| Bawang Merah | POSSIBLY_VALID_SPIKE | 86 |
| Bawang Putih | LIKELY_ERROR | 2189 |
| Bawang Putih | POSSIBLY_VALID_SPIKE | 2013 |
| Beras Medium | LIKELY_ERROR | 2571 |
| Beras Medium | POSSIBLY_VALID_SPIKE | 5437 |
| Beras Premium | LIKELY_ERROR | 2889 |
| Beras Premium | POSSIBLY_VALID_SPIKE | 4438 |
| Cabai Merah Keriting | LIKELY_ERROR | 287 |
| Cabai Merah Keriting | POSSIBLY_VALID_SPIKE | 171 |
| Cabai Rawit Merah | LIKELY_ERROR | 382 |
| Cabai Rawit Merah | POSSIBLY_VALID_SPIKE | 243 |
| Gula Pasir Curah | LIKELY_ERROR | 4074 |
| Gula Pasir Curah | POSSIBLY_VALID_SPIKE | 3006 |
| Minyak Goreng Sawit Kemasan Premium | LIKELY_ERROR | 3319 |
| Minyak Goreng Sawit Kemasan Premium | POSSIBLY_VALID_SPIKE | 3545 |
| Telur Ayam Ras | LIKELY_ERROR | 1324 |
| Telur Ayam Ras | POSSIBLY_VALID_SPIKE | 1506 |

Total outlier terdeteksi: 37759
Detail lengkap tersimpan di data/interim/outlier_detail.csv

Contoh detail outlier (urut rasio tertinggi):

- Tanggal: 2024-02-22 | Kota: Kabupaten Kaur | Komoditas: Cabai Merah Keriting | Harga: Rp 120.000 | Median normal: Rp 35.000 | Rasio: 3.4x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-23 | Kota: Kabupaten Kaur | Komoditas: Cabai Merah Keriting | Harga: Rp 120.000 | Median normal: Rp 35.000 | Rasio: 3.4x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-07 | Kota: Kabupaten Kepulauan Tanimbar | Komoditas: Cabai Rawit Merah | Harga: Rp 150.000 | Median normal: Rp 45.000 | Rasio: 3.3x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-02-05 | Kota: Kabupaten Kepulauan Tanimbar | Komoditas: Cabai Rawit Merah | Harga: Rp 150.000 | Median normal: Rp 45.000 | Rasio: 3.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-06 | Kota: Kabupaten Kepulauan Tanimbar | Komoditas: Cabai Rawit Merah | Harga: Rp 150.000 | Median normal: Rp 45.000 | Rasio: 3.3x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-02-02 | Kota: Kabupaten Kepulauan Tanimbar | Komoditas: Cabai Rawit Merah | Harga: Rp 150.000 | Median normal: Rp 45.000 | Rasio: 3.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-23 | Kota: Kabupaten Pesisir Barat | Komoditas: Cabai Merah Keriting | Harga: Rp 120.000 | Median normal: Rp 38.000 | Rasio: 3.2x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-22 | Kota: Kabupaten Pesisir Barat | Komoditas: Cabai Merah Keriting | Harga: Rp 120.000 | Median normal: Rp 38.000 | Rasio: 3.2x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-15 | Kota: Kabupaten Indragiri Hilir | Komoditas: Cabai Merah Keriting | Harga: Rp 146.667 | Median normal: Rp 48.333 | Rasio: 3.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-14 | Kota: Kabupaten Indragiri Hilir | Komoditas: Cabai Merah Keriting | Harga: Rp 146.667 | Median normal: Rp 48.333 | Rasio: 3.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-26 | Kota: Kabupaten Jombang | Komoditas: Cabai Merah Keriting | Harga: Rp 90.000 | Median normal: Rp 30.000 | Rasio: 3.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-08-01 | Kota: Kabupaten Lumajang | Komoditas: Cabai Rawit Merah | Harga: Rp 90.000 | Median normal: Rp 31.000 | Rasio: 2.9x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-08-02 | Kota: Kabupaten Lumajang | Komoditas: Cabai Rawit Merah | Harga: Rp 90.000 | Median normal: Rp 31.000 | Rasio: 2.9x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-02-16 | Kota: Kabupaten Kaur | Komoditas: Cabai Merah Keriting | Harga: Rp 100.000 | Median normal: Rp 35.000 | Rasio: 2.9x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-03-13 | Kota: Kabupaten Mandailing Natal | Komoditas: Cabai Merah Keriting | Harga: Rp 100.000 | Median normal: Rp 35.000 | Rasio: 2.9x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-13 | Kota: Kabupaten Dharmasraya | Komoditas: Cabai Merah Keriting | Harga: Rp 140.000 | Median normal: Rp 50.000 | Rasio: 2.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-23 | Kota: Kabupaten Brebes | Komoditas: Cabai Merah Keriting | Harga: Rp 80.000 | Median normal: Rp 30.000 | Rasio: 2.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-22 | Kota: Kabupaten Brebes | Komoditas: Cabai Merah Keriting | Harga: Rp 80.000 | Median normal: Rp 30.000 | Rasio: 2.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-18 | Kota: Kabupaten Manggarai Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 80.000 | Median normal: Rp 30.000 | Rasio: 2.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-13 | Kota: Kabupaten Rokan Hulu | Komoditas: Cabai Merah Keriting | Harga: Rp 120.000 | Median normal: Rp 45.500 | Rasio: 2.6x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-14 | Kota: Kabupaten Rokan Hulu | Komoditas: Cabai Merah Keriting | Harga: Rp 120.000 | Median normal: Rp 45.500 | Rasio: 2.6x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-07-31 | Kota: Kabupaten Lumajang | Komoditas: Cabai Rawit Merah | Harga: Rp 81.667 | Median normal: Rp 31.000 | Rasio: 2.6x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-14 | Kota: Kota Batam | Komoditas: Cabai Merah Keriting | Harga: Rp 105.000 | Median normal: Rp 40.000 | Rasio: 2.6x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-15 | Kota: Kota Batam | Komoditas: Cabai Merah Keriting | Harga: Rp 105.000 | Median normal: Rp 40.000 | Rasio: 2.6x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-26 | Kota: Kabupaten Brebes | Komoditas: Cabai Merah Keriting | Harga: Rp 78.000 | Median normal: Rp 30.000 | Rasio: 2.6x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-22 | Kota: Kota Pekalongan | Komoditas: Cabai Merah Keriting | Harga: Rp 90.000 | Median normal: Rp 35.000 | Rasio: 2.6x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-01 | Kota: Kota Pekalongan | Komoditas: Cabai Merah Keriting | Harga: Rp 90.000 | Median normal: Rp 35.000 | Rasio: 2.6x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-29 | Kota: Kota Pekalongan | Komoditas: Cabai Merah Keriting | Harga: Rp 90.000 | Median normal: Rp 35.000 | Rasio: 2.6x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-28 | Kota: Kota Pekalongan | Komoditas: Cabai Merah Keriting | Harga: Rp 90.000 | Median normal: Rp 35.000 | Rasio: 2.6x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-27 | Kota: Kota Pekalongan | Komoditas: Cabai Merah Keriting | Harga: Rp 90.000 | Median normal: Rp 35.000 | Rasio: 2.6x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-22 | Kota: Kota Kediri | Komoditas: Cabai Merah Keriting | Harga: Rp 90.000 | Median normal: Rp 35.000 | Rasio: 2.6x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-26 | Kota: Kota Pekalongan | Komoditas: Cabai Merah Keriting | Harga: Rp 90.000 | Median normal: Rp 35.000 | Rasio: 2.6x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-23 | Kota: Kota Pekalongan | Komoditas: Cabai Merah Keriting | Harga: Rp 90.000 | Median normal: Rp 35.000 | Rasio: 2.6x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-23 | Kota: Kota Kediri | Komoditas: Cabai Merah Keriting | Harga: Rp 90.000 | Median normal: Rp 35.000 | Rasio: 2.6x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-27 | Kota: Kabupaten Indramayu | Komoditas: Cabai Merah Keriting | Harga: Rp 96.667 | Median normal: Rp 37.667 | Rasio: 2.6x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-28 | Kota: Kabupaten Indramayu | Komoditas: Cabai Merah Keriting | Harga: Rp 96.667 | Median normal: Rp 37.667 | Rasio: 2.6x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-26 | Kota: Kabupaten Indramayu | Komoditas: Cabai Merah Keriting | Harga: Rp 96.667 | Median normal: Rp 37.667 | Rasio: 2.6x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-07-25 | Kota: Kabupaten Jember | Komoditas: Cabai Rawit Merah | Harga: Rp 79.000 | Median normal: Rp 31.000 | Rasio: 2.5x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-23 | Kota: Kabupaten Cirebon | Komoditas: Cabai Merah Keriting | Harga: Rp 100.000 | Median normal: Rp 40.000 | Rasio: 2.5x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-22 | Kota: Kabupaten Tulang Bawang Barat | Komoditas: Bawang Merah | Harga: Rp 60.000 | Median normal: Rp 24.000 | Rasio: 2.5x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-27 | Kota: Kabupaten Brebes | Komoditas: Cabai Merah Keriting | Harga: Rp 75.000 | Median normal: Rp 30.000 | Rasio: 2.5x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-19 | Kota: Kabupaten Belitung Timur | Komoditas: Bawang Merah | Harga: Rp 100.000 | Median normal: Rp 40.000 | Rasio: 2.5x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-18 | Kota: Kabupaten Belitung Timur | Komoditas: Bawang Merah | Harga: Rp 100.000 | Median normal: Rp 40.000 | Rasio: 2.5x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-21 | Kota: Kabupaten Brebes | Komoditas: Cabai Merah Keriting | Harga: Rp 75.000 | Median normal: Rp 30.000 | Rasio: 2.5x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-02-22 | Kota: Kabupaten Cirebon | Komoditas: Cabai Merah Keriting | Harga: Rp 100.000 | Median normal: Rp 40.000 | Rasio: 2.5x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-09 | Kota: Kota Tarakan | Komoditas: Cabai Merah Keriting | Harga: Rp 150.000 | Median normal: Rp 60.000 | Rasio: 2.5x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-04-12 | Kota: Kota Ambon | Komoditas: Cabai Rawit Merah | Harga: Rp 150.000 | Median normal: Rp 60.000 | Rasio: 2.5x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-02-28 | Kota: Kabupaten Lampung Tengah | Komoditas: Cabai Merah Keriting | Harga: Rp 80.000 | Median normal: Rp 33.000 | Rasio: 2.4x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-26 | Kota: Kabupaten Lampung Tengah | Komoditas: Cabai Merah Keriting | Harga: Rp 80.000 | Median normal: Rp 33.000 | Rasio: 2.4x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-27 | Kota: Kabupaten Lampung Tengah | Komoditas: Cabai Merah Keriting | Harga: Rp 80.000 | Median normal: Rp 33.000 | Rasio: 2.4x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-01 | Kota: Kabupaten Lampung Tengah | Komoditas: Cabai Merah Keriting | Harga: Rp 80.000 | Median normal: Rp 33.000 | Rasio: 2.4x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-29 | Kota: Kabupaten Lampung Tengah | Komoditas: Cabai Merah Keriting | Harga: Rp 80.000 | Median normal: Rp 33.000 | Rasio: 2.4x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-28 | Kota: Kabupaten Brebes | Komoditas: Cabai Merah Keriting | Harga: Rp 72.333 | Median normal: Rp 30.000 | Rasio: 2.4x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-20 | Kota: Kota Kediri | Komoditas: Cabai Rawit Merah | Harga: Rp 65.000 | Median normal: Rp 27.000 | Rasio: 2.4x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-21 | Kota: Kota Kediri | Komoditas: Cabai Rawit Merah | Harga: Rp 65.000 | Median normal: Rp 27.000 | Rasio: 2.4x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-19 | Kota: Kota Kediri | Komoditas: Cabai Rawit Merah | Harga: Rp 65.000 | Median normal: Rp 27.000 | Rasio: 2.4x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-23 | Kota: Kabupaten Buton | Komoditas: Cabai Merah Keriting | Harga: Rp 120.000 | Median normal: Rp 50.000 | Rasio: 2.4x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-01 | Kota: Kabupaten Berau | Komoditas: Cabai Rawit Merah | Harga: Rp 150.000 | Median normal: Rp 63.333 | Rasio: 2.4x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-22 | Kota: Kabupaten Brebes | Komoditas: Cabai Rawit Merah | Harga: Rp 84.333 | Median normal: Rp 35.667 | Rasio: 2.4x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-23 | Kota: Kabupaten Brebes | Komoditas: Cabai Rawit Merah | Harga: Rp 84.333 | Median normal: Rp 35.667 | Rasio: 2.4x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-13 | Kota: Kabupaten Brebes | Komoditas: Cabai Merah Keriting | Harga: Rp 70.667 | Median normal: Rp 30.000 | Rasio: 2.4x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-02-12 | Kota: Kabupaten Brebes | Komoditas: Cabai Merah Keriting | Harga: Rp 70.667 | Median normal: Rp 30.000 | Rasio: 2.4x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-02-20 | Kota: Kota Prabumulih | Komoditas: Cabai Rawit Merah | Harga: Rp 80.000 | Median normal: Rp 34.000 | Rasio: 2.4x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-22 | Kota: Kota Prabumulih | Komoditas: Cabai Rawit Merah | Harga: Rp 80.000 | Median normal: Rp 34.000 | Rasio: 2.4x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-21 | Kota: Kota Prabumulih | Komoditas: Cabai Rawit Merah | Harga: Rp 80.000 | Median normal: Rp 34.000 | Rasio: 2.4x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-23 | Kota: Kota Prabumulih | Komoditas: Cabai Rawit Merah | Harga: Rp 80.000 | Median normal: Rp 34.000 | Rasio: 2.4x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-19 | Kota: Kabupaten Brebes | Komoditas: Cabai Merah Keriting | Harga: Rp 69.833 | Median normal: Rp 30.000 | Rasio: 2.3x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-03-04 | Kota: Kota Prabumulih | Komoditas: Cabai Rawit Merah | Harga: Rp 79.000 | Median normal: Rp 34.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-29 | Kota: Kabupaten Brebes | Komoditas: Cabai Merah Keriting | Harga: Rp 69.667 | Median normal: Rp 30.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-20 | Kota: Kabupaten Brebes | Komoditas: Cabai Merah Keriting | Harga: Rp 69.667 | Median normal: Rp 30.000 | Rasio: 2.3x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-02-16 | Kota: Kabupaten Brebes | Komoditas: Cabai Merah Keriting | Harga: Rp 69.000 | Median normal: Rp 30.000 | Rasio: 2.3x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-02-15 | Kota: Kabupaten Brebes | Komoditas: Cabai Merah Keriting | Harga: Rp 69.000 | Median normal: Rp 30.000 | Rasio: 2.3x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-06-20 | Kota: Kabupaten Donggala | Komoditas: Cabai Merah Keriting | Harga: Rp 80.000 | Median normal: Rp 35.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-23 | Kota: Kabupaten Sumedang | Komoditas: Cabai Merah Keriting | Harga: Rp 80.000 | Median normal: Rp 35.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-13 | Kota: Kabupaten Tulang Bawang Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 80.000 | Median normal: Rp 35.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-07-30 | Kota: Kabupaten Banyuasin | Komoditas: Cabai Rawit Merah | Harga: Rp 80.000 | Median normal: Rp 35.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-06-19 | Kota: Kabupaten Sigi | Komoditas: Cabai Merah Keriting | Harga: Rp 80.000 | Median normal: Rp 35.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-06-19 | Kota: Kabupaten Donggala | Komoditas: Cabai Merah Keriting | Harga: Rp 80.000 | Median normal: Rp 35.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-15 | Kota: Kabupaten Tulang Bawang Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 80.000 | Median normal: Rp 35.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-06-20 | Kota: Kabupaten Sigi | Komoditas: Cabai Merah Keriting | Harga: Rp 80.000 | Median normal: Rp 35.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-16 | Kota: Kabupaten Tulang Bawang Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 80.000 | Median normal: Rp 35.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-19 | Kota: Kabupaten Tulang Bawang Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 80.000 | Median normal: Rp 35.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-07-29 | Kota: Kabupaten Banyuasin | Komoditas: Cabai Rawit Merah | Harga: Rp 80.000 | Median normal: Rp 35.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-06-21 | Kota: Kabupaten Sigi | Komoditas: Cabai Merah Keriting | Harga: Rp 80.000 | Median normal: Rp 35.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-28 | Kota: Kabupaten Sumedang | Komoditas: Cabai Merah Keriting | Harga: Rp 80.000 | Median normal: Rp 35.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-07-31 | Kota: Kabupaten Banyuasin | Komoditas: Cabai Rawit Merah | Harga: Rp 80.000 | Median normal: Rp 35.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-27 | Kota: Kabupaten Sumedang | Komoditas: Cabai Merah Keriting | Harga: Rp 80.000 | Median normal: Rp 35.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-04 | Kota: Kabupaten Sumedang | Komoditas: Cabai Merah Keriting | Harga: Rp 80.000 | Median normal: Rp 35.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-08 | Kota: Kota Tarakan | Komoditas: Cabai Rawit Merah | Harga: Rp 160.000 | Median normal: Rp 70.000 | Rasio: 2.3x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-03-01 | Kota: Kabupaten Sumedang | Komoditas: Cabai Merah Keriting | Harga: Rp 80.000 | Median normal: Rp 35.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-26 | Kota: Kabupaten Sumedang | Komoditas: Cabai Merah Keriting | Harga: Rp 80.000 | Median normal: Rp 35.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-29 | Kota: Kabupaten Sumedang | Komoditas: Cabai Merah Keriting | Harga: Rp 80.000 | Median normal: Rp 35.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-07 | Kota: Kota Prabumulih | Komoditas: Cabai Rawit Merah | Harga: Rp 77.500 | Median normal: Rp 34.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-15 | Kota: Kota Prabumulih | Komoditas: Cabai Rawit Merah | Harga: Rp 77.500 | Median normal: Rp 34.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-16 | Kota: Kota Prabumulih | Komoditas: Cabai Rawit Merah | Harga: Rp 77.500 | Median normal: Rp 34.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-19 | Kota: Kota Prabumulih | Komoditas: Cabai Rawit Merah | Harga: Rp 77.500 | Median normal: Rp 34.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-01 | Kota: Kabupaten Brebes | Komoditas: Cabai Merah Keriting | Harga: Rp 68.333 | Median normal: Rp 30.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-20 | Kota: Kabupaten Lampung Tengah | Komoditas: Cabai Merah Keriting | Harga: Rp 75.000 | Median normal: Rp 33.000 | Rasio: 2.3x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-02-22 | Kota: Kabupaten Lampung Tengah | Komoditas: Cabai Merah Keriting | Harga: Rp 75.000 | Median normal: Rp 33.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-04 | Kota: Kabupaten Lampung Tengah | Komoditas: Cabai Merah Keriting | Harga: Rp 75.000 | Median normal: Rp 33.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-21 | Kota: Kabupaten Lampung Tengah | Komoditas: Cabai Merah Keriting | Harga: Rp 75.000 | Median normal: Rp 33.000 | Rasio: 2.3x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-05-02 | Kota: Kota Depok | Komoditas: Bawang Merah | Harga: Rp 75.000 | Median normal: Rp 33.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-05 | Kota: Kabupaten Lampung Tengah | Komoditas: Cabai Merah Keriting | Harga: Rp 75.000 | Median normal: Rp 33.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-30 | Kota: Kota Depok | Komoditas: Bawang Merah | Harga: Rp 75.000 | Median normal: Rp 33.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-07 | Kota: Kabupaten Lampung Tengah | Komoditas: Cabai Merah Keriting | Harga: Rp 75.000 | Median normal: Rp 33.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-06 | Kota: Kabupaten Lampung Tengah | Komoditas: Cabai Merah Keriting | Harga: Rp 75.000 | Median normal: Rp 33.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-05-03 | Kota: Kota Depok | Komoditas: Bawang Merah | Harga: Rp 75.000 | Median normal: Rp 33.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-19 | Kota: Kabupaten Lampung Tengah | Komoditas: Cabai Merah Keriting | Harga: Rp 75.000 | Median normal: Rp 33.000 | Rasio: 2.3x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-03-08 | Kota: Kabupaten Lampung Tengah | Komoditas: Cabai Merah Keriting | Harga: Rp 75.000 | Median normal: Rp 33.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-29 | Kota: Kota Depok | Komoditas: Bawang Merah | Harga: Rp 75.000 | Median normal: Rp 33.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-26 | Kota: Kabupaten Temanggung | Komoditas: Cabai Rawit Merah | Harga: Rp 85.000 | Median normal: Rp 37.500 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-22 | Kota: Kota Tanjung Balai | Komoditas: Bawang Merah | Harga: Rp 68.000 | Median normal: Rp 30.000 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-23 | Kota: Kabupaten Temanggung | Komoditas: Cabai Rawit Merah | Harga: Rp 85.000 | Median normal: Rp 37.500 | Rasio: 2.3x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-23 | Kota: Kabupaten Belitung Timur | Komoditas: Bawang Merah | Harga: Rp 90.000 | Median normal: Rp 40.000 | Rasio: 2.2x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-08-05 | Kota: Kabupaten Pandeglang | Komoditas: Cabai Rawit Merah | Harga: Rp 90.000 | Median normal: Rp 40.000 | Rasio: 2.2x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-03-18 | Kota: Kota Batam | Komoditas: Cabai Merah Keriting | Harga: Rp 90.000 | Median normal: Rp 40.000 | Rasio: 2.2x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-04-22 | Kota: Kabupaten Belitung Timur | Komoditas: Bawang Merah | Harga: Rp 90.000 | Median normal: Rp 40.000 | Rasio: 2.2x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-25 | Kota: Kabupaten Belitung Timur | Komoditas: Bawang Merah | Harga: Rp 90.000 | Median normal: Rp 40.000 | Rasio: 2.2x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-26 | Kota: Kabupaten Belitung Timur | Komoditas: Bawang Merah | Harga: Rp 90.000 | Median normal: Rp 40.000 | Rasio: 2.2x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-17 | Kota: Kabupaten Belitung Timur | Komoditas: Bawang Merah | Harga: Rp 90.000 | Median normal: Rp 40.000 | Rasio: 2.2x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-19 | Kota: Kota Batam | Komoditas: Cabai Merah Keriting | Harga: Rp 90.000 | Median normal: Rp 40.000 | Rasio: 2.2x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-04-24 | Kota: Kabupaten Belitung Timur | Komoditas: Bawang Merah | Harga: Rp 90.000 | Median normal: Rp 40.000 | Rasio: 2.2x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-08-06 | Kota: Kabupaten Pandeglang | Komoditas: Cabai Rawit Merah | Harga: Rp 90.000 | Median normal: Rp 40.000 | Rasio: 2.2x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-04-29 | Kota: Kabupaten Belitung Timur | Komoditas: Bawang Merah | Harga: Rp 90.000 | Median normal: Rp 40.000 | Rasio: 2.2x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-20 | Kota: Kota Batam | Komoditas: Cabai Merah Keriting | Harga: Rp 90.000 | Median normal: Rp 40.000 | Rasio: 2.2x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-02-26 | Kota: Kabupaten Brebes | Komoditas: Cabai Rawit Merah | Harga: Rp 80.000 | Median normal: Rp 35.667 | Rasio: 2.2x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-21 | Kota: Kabupaten Brebes | Komoditas: Cabai Rawit Merah | Harga: Rp 79.333 | Median normal: Rp 35.667 | Rasio: 2.2x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-15 | Kota: Kabupaten Brebes | Komoditas: Cabai Merah Keriting | Harga: Rp 66.667 | Median normal: Rp 30.000 | Rasio: 2.2x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-07 | Kota: Kabupaten Brebes | Komoditas: Cabai Merah Keriting | Harga: Rp 66.667 | Median normal: Rp 30.000 | Rasio: 2.2x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-02-16 | Kota: Kota Kediri | Komoditas: Cabai Rawit Merah | Harga: Rp 60.000 | Median normal: Rp 27.000 | Rasio: 2.2x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-23 | Kota: Kabupaten Kaur | Komoditas: Cabai Rawit Merah | Harga: Rp 100.000 | Median normal: Rp 45.000 | Rasio: 2.2x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-27 | Kota: Kabupaten Indramayu | Komoditas: Cabai Rawit Merah | Harga: Rp 93.333 | Median normal: Rp 42.000 | Rasio: 2.2x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-28 | Kota: Kabupaten Indramayu | Komoditas: Cabai Rawit Merah | Harga: Rp 93.333 | Median normal: Rp 42.000 | Rasio: 2.2x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-26 | Kota: Kabupaten Pringsewu | Komoditas: Bawang Merah | Harga: Rp 55.000 | Median normal: Rp 25.000 | Rasio: 2.2x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-05-02 | Kota: Kabupaten Pringsewu | Komoditas: Bawang Merah | Harga: Rp 55.000 | Median normal: Rp 25.000 | Rasio: 2.2x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-25 | Kota: Kabupaten Pringsewu | Komoditas: Bawang Merah | Harga: Rp 55.000 | Median normal: Rp 25.000 | Rasio: 2.2x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-30 | Kota: Kabupaten Pringsewu | Komoditas: Bawang Merah | Harga: Rp 55.000 | Median normal: Rp 25.000 | Rasio: 2.2x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-29 | Kota: Kabupaten Pringsewu | Komoditas: Bawang Merah | Harga: Rp 55.000 | Median normal: Rp 25.000 | Rasio: 2.2x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-05-03 | Kota: Kabupaten Pringsewu | Komoditas: Bawang Merah | Harga: Rp 55.000 | Median normal: Rp 25.000 | Rasio: 2.2x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-27 | Kota: Kabupaten Brebes | Komoditas: Cabai Rawit Merah | Harga: Rp 78.000 | Median normal: Rp 35.667 | Rasio: 2.2x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-05 | Kota: Kota Prabumulih | Komoditas: Cabai Rawit Merah | Harga: Rp 74.000 | Median normal: Rp 34.000 | Rasio: 2.2x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-06 | Kota: Kota Prabumulih | Komoditas: Cabai Rawit Merah | Harga: Rp 74.000 | Median normal: Rp 34.000 | Rasio: 2.2x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-05-03 | Kota: Kota Bekasi | Komoditas: Bawang Merah | Harga: Rp 65.000 | Median normal: Rp 30.000 | Rasio: 2.2x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-30 | Kota: Kota Bekasi | Komoditas: Bawang Merah | Harga: Rp 65.000 | Median normal: Rp 30.000 | Rasio: 2.2x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-24 | Kota: Kota Bekasi | Komoditas: Bawang Merah | Harga: Rp 65.000 | Median normal: Rp 30.000 | Rasio: 2.2x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-29 | Kota: Kota Bekasi | Komoditas: Bawang Merah | Harga: Rp 65.000 | Median normal: Rp 30.000 | Rasio: 2.2x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-05-06 | Kota: Kota Bekasi | Komoditas: Bawang Merah | Harga: Rp 65.000 | Median normal: Rp 30.000 | Rasio: 2.2x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-05-02 | Kota: Kota Bekasi | Komoditas: Bawang Merah | Harga: Rp 65.000 | Median normal: Rp 30.000 | Rasio: 2.2x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-26 | Kota: Kota Bekasi | Komoditas: Bawang Merah | Harga: Rp 65.000 | Median normal: Rp 30.000 | Rasio: 2.2x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-25 | Kota: Kota Bekasi | Komoditas: Bawang Merah | Harga: Rp 65.000 | Median normal: Rp 30.000 | Rasio: 2.2x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-18 | Kota: Kota Magelang | Komoditas: Bawang Merah | Harga: Rp 70.000 | Median normal: Rp 32.333 | Rasio: 2.2x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-19 | Kota: Kota Magelang | Komoditas: Bawang Merah | Harga: Rp 70.000 | Median normal: Rp 32.333 | Rasio: 2.2x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-14 | Kota: Kabupaten Brebes | Komoditas: Cabai Merah Keriting | Harga: Rp 64.667 | Median normal: Rp 30.000 | Rasio: 2.2x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-13 | Kota: Kabupaten Brebes | Komoditas: Cabai Rawit Merah | Harga: Rp 76.667 | Median normal: Rp 35.667 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-06 | Kota: Kabupaten Brebes | Komoditas: Cabai Merah Keriting | Harga: Rp 64.333 | Median normal: Rp 30.000 | Rasio: 2.1x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-03-13 | Kota: Kabupaten Brebes | Komoditas: Cabai Merah Keriting | Harga: Rp 64.333 | Median normal: Rp 30.000 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-13 | Kota: Kabupaten Sumedang | Komoditas: Cabai Merah Keriting | Harga: Rp 75.000 | Median normal: Rp 35.000 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-12 | Kota: Kabupaten Sumedang | Komoditas: Cabai Merah Keriting | Harga: Rp 75.000 | Median normal: Rp 35.000 | Rasio: 2.1x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-03-15 | Kota: Kabupaten Sumedang | Komoditas: Cabai Merah Keriting | Harga: Rp 75.000 | Median normal: Rp 35.000 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-16 | Kota: Kota Tangerang | Komoditas: Bawang Merah | Harga: Rp 75.000 | Median normal: Rp 35.000 | Rasio: 2.1x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-04-19 | Kota: Kota Tangerang | Komoditas: Bawang Merah | Harga: Rp 75.000 | Median normal: Rp 35.000 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-14 | Kota: Kabupaten Sumedang | Komoditas: Cabai Merah Keriting | Harga: Rp 75.000 | Median normal: Rp 35.000 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-12 | Kota: Kota Tangerang | Komoditas: Bawang Merah | Harga: Rp 75.000 | Median normal: Rp 35.000 | Rasio: 2.1x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-04-17 | Kota: Kota Tangerang | Komoditas: Bawang Merah | Harga: Rp 75.000 | Median normal: Rp 35.000 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-29 | Kota: Kota Tangerang | Komoditas: Bawang Merah | Harga: Rp 75.000 | Median normal: Rp 35.000 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-15 | Kota: Kota Tangerang | Komoditas: Bawang Merah | Harga: Rp 75.000 | Median normal: Rp 35.000 | Rasio: 2.1x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-04-18 | Kota: Kota Tangerang | Komoditas: Bawang Merah | Harga: Rp 75.000 | Median normal: Rp 35.000 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-06-20 | Kota: Kota Palu | Komoditas: Cabai Merah Keriting | Harga: Rp 80.000 | Median normal: Rp 37.500 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-27 | Kota: Kota Prabumulih | Komoditas: Cabai Rawit Merah | Harga: Rp 72.500 | Median normal: Rp 34.000 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-28 | Kota: Kota Prabumulih | Komoditas: Cabai Rawit Merah | Harga: Rp 72.500 | Median normal: Rp 34.000 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-26 | Kota: Kota Prabumulih | Komoditas: Cabai Rawit Merah | Harga: Rp 72.500 | Median normal: Rp 34.000 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-08-08 | Kota: Kabupaten Pandeglang | Komoditas: Cabai Rawit Merah | Harga: Rp 85.000 | Median normal: Rp 40.000 | Rasio: 2.1x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-07-30 | Kota: Kabupaten Pandeglang | Komoditas: Cabai Rawit Merah | Harga: Rp 85.000 | Median normal: Rp 40.000 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-08-07 | Kota: Kabupaten Pandeglang | Komoditas: Cabai Rawit Merah | Harga: Rp 85.000 | Median normal: Rp 40.000 | Rasio: 2.1x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-08-09 | Kota: Kabupaten Pandeglang | Komoditas: Cabai Rawit Merah | Harga: Rp 85.000 | Median normal: Rp 40.000 | Rasio: 2.1x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-03-13 | Kota: Kabupaten Cianjur | Komoditas: Cabai Merah Keriting | Harga: Rp 85.000 | Median normal: Rp 40.000 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-07-29 | Kota: Kabupaten Pandeglang | Komoditas: Cabai Rawit Merah | Harga: Rp 85.000 | Median normal: Rp 40.000 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-14 | Kota: Kabupaten Cianjur | Komoditas: Cabai Merah Keriting | Harga: Rp 85.000 | Median normal: Rp 40.000 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-21 | Kota: Kota Palembang | Komoditas: Cabai Rawit Merah | Harga: Rp 90.000 | Median normal: Rp 42.500 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-23 | Kota: Kota Palembang | Komoditas: Cabai Rawit Merah | Harga: Rp 90.000 | Median normal: Rp 42.500 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-22 | Kota: Kota Palembang | Komoditas: Cabai Rawit Merah | Harga: Rp 90.000 | Median normal: Rp 42.500 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-08 | Kota: Kabupaten Indragiri Hilir | Komoditas: Cabai Rawit Merah | Harga: Rp 120.000 | Median normal: Rp 56.667 | Rasio: 2.1x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-04-30 | Kota: Kota Magelang | Komoditas: Bawang Merah | Harga: Rp 68.333 | Median normal: Rp 32.333 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-16 | Kota: Kota Magelang | Komoditas: Bawang Merah | Harga: Rp 68.333 | Median normal: Rp 32.333 | Rasio: 2.1x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-04-17 | Kota: Kota Magelang | Komoditas: Bawang Merah | Harga: Rp 68.333 | Median normal: Rp 32.333 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-25 | Kota: Kota Magelang | Komoditas: Bawang Merah | Harga: Rp 68.333 | Median normal: Rp 32.333 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-29 | Kota: Kota Magelang | Komoditas: Bawang Merah | Harga: Rp 68.333 | Median normal: Rp 32.333 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-24 | Kota: Kota Magelang | Komoditas: Bawang Merah | Harga: Rp 68.333 | Median normal: Rp 32.333 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-26 | Kota: Kota Magelang | Komoditas: Bawang Merah | Harga: Rp 68.333 | Median normal: Rp 32.333 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-28 | Kota: Kabupaten Brebes | Komoditas: Cabai Rawit Merah | Harga: Rp 75.000 | Median normal: Rp 35.667 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-15 | Kota: Kota Prabumulih | Komoditas: Cabai Rawit Merah | Harga: Rp 71.000 | Median normal: Rp 34.000 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-06-20 | Kota: Kabupaten Parigi Moutong | Komoditas: Cabai Merah Keriting | Harga: Rp 80.000 | Median normal: Rp 38.333 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-13 | Kota: Kota Medan | Komoditas: Cabai Rawit Merah | Harga: Rp 86.667 | Median normal: Rp 41.667 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-14 | Kota: Kota Medan | Komoditas: Cabai Rawit Merah | Harga: Rp 86.667 | Median normal: Rp 41.667 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-19 | Kota: Kota Palembang | Komoditas: Cabai Rawit Merah | Harga: Rp 88.333 | Median normal: Rp 42.500 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-18 | Kota: Kabupaten Tanggamus | Komoditas: Bawang Merah | Harga: Rp 53.333 | Median normal: Rp 25.667 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-04 | Kota: Kabupaten Brebes | Komoditas: Cabai Merah Keriting | Harga: Rp 62.000 | Median normal: Rp 30.000 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-08 | Kota: Kabupaten Kuningan | Komoditas: Cabai Merah Keriting | Harga: Rp 82.500 | Median normal: Rp 40.000 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-05 | Kota: Kabupaten Kuningan | Komoditas: Cabai Merah Keriting | Harga: Rp 82.500 | Median normal: Rp 40.000 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-06 | Kota: Kabupaten Kuningan | Komoditas: Cabai Merah Keriting | Harga: Rp 82.500 | Median normal: Rp 40.000 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-04 | Kota: Kabupaten Kuningan | Komoditas: Cabai Merah Keriting | Harga: Rp 82.500 | Median normal: Rp 40.000 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-13 | Kota: Kabupaten Kuningan | Komoditas: Cabai Merah Keriting | Harga: Rp 82.500 | Median normal: Rp 40.000 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-07 | Kota: Kabupaten Kuningan | Komoditas: Cabai Merah Keriting | Harga: Rp 82.500 | Median normal: Rp 40.000 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-15 | Kota: Kabupaten Brebes | Komoditas: Cabai Rawit Merah | Harga: Rp 73.333 | Median normal: Rp 35.667 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-13 | Kota: Kabupaten Brebes | Komoditas: Cabai Rawit Merah | Harga: Rp 73.333 | Median normal: Rp 35.667 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-14 | Kota: Kabupaten Brebes | Komoditas: Cabai Rawit Merah | Harga: Rp 73.333 | Median normal: Rp 35.667 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-12 | Kota: Kabupaten Brebes | Komoditas: Cabai Rawit Merah | Harga: Rp 73.333 | Median normal: Rp 35.667 | Rasio: 2.1x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-02-19 | Kota: Kabupaten Lampung Selatan | Komoditas: Cabai Rawit Merah | Harga: Rp 80.000 | Median normal: Rp 39.000 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-20 | Kota: Kabupaten Lampung Selatan | Komoditas: Cabai Rawit Merah | Harga: Rp 80.000 | Median normal: Rp 39.000 | Rasio: 2.1x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-29 | Kota: Kabupaten Brebes | Komoditas: Cabai Rawit Merah | Harga: Rp 73.000 | Median normal: Rp 35.667 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-06 | Kota: Kabupaten Musi Rawas Utara | Komoditas: Cabai Rawit Merah | Harga: Rp 90.000 | Median normal: Rp 44.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-14 | Kota: Kabupaten Musi Rawas Utara | Komoditas: Cabai Rawit Merah | Harga: Rp 90.000 | Median normal: Rp 44.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-07 | Kota: Kabupaten Musi Rawas Utara | Komoditas: Cabai Rawit Merah | Harga: Rp 90.000 | Median normal: Rp 44.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-08 | Kota: Kabupaten Musi Rawas Utara | Komoditas: Cabai Rawit Merah | Harga: Rp 90.000 | Median normal: Rp 44.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-13 | Kota: Kabupaten Musi Rawas Utara | Komoditas: Cabai Rawit Merah | Harga: Rp 90.000 | Median normal: Rp 44.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-15 | Kota: Kabupaten Musi Rawas Utara | Komoditas: Cabai Rawit Merah | Harga: Rp 90.000 | Median normal: Rp 44.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-18 | Kota: Kabupaten Musi Rawas Utara | Komoditas: Cabai Rawit Merah | Harga: Rp 90.000 | Median normal: Rp 44.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-04 | Kota: Kabupaten Musi Rawas Utara | Komoditas: Cabai Rawit Merah | Harga: Rp 90.000 | Median normal: Rp 44.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-05 | Kota: Kabupaten Musi Rawas Utara | Komoditas: Cabai Rawit Merah | Harga: Rp 90.000 | Median normal: Rp 44.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-01 | Kota: Kabupaten Musi Rawas Utara | Komoditas: Cabai Rawit Merah | Harga: Rp 90.000 | Median normal: Rp 44.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-27 | Kota: Kabupaten Musi Rawas Utara | Komoditas: Cabai Rawit Merah | Harga: Rp 90.000 | Median normal: Rp 44.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-28 | Kota: Kabupaten Musi Rawas Utara | Komoditas: Cabai Rawit Merah | Harga: Rp 90.000 | Median normal: Rp 44.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-29 | Kota: Kabupaten Musi Rawas Utara | Komoditas: Cabai Rawit Merah | Harga: Rp 90.000 | Median normal: Rp 44.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-06-19 | Kota: Kabupaten Parigi Moutong | Komoditas: Cabai Merah Keriting | Harga: Rp 78.333 | Median normal: Rp 38.333 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-27 | Kota: Kabupaten Sumba Barat Daya | Komoditas: Cabai Rawit Merah | Harga: Rp 80.000 | Median normal: Rp 39.333 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-28 | Kota: Kabupaten Sumba Barat Daya | Komoditas: Cabai Rawit Merah | Harga: Rp 80.000 | Median normal: Rp 39.333 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-29 | Kota: Kabupaten Sumba Barat Daya | Komoditas: Cabai Rawit Merah | Harga: Rp 80.000 | Median normal: Rp 39.333 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-28 | Kota: Kabupaten Maluku Barat Daya | Komoditas: Cabai Rawit Merah | Harga: Rp 125.000 | Median normal: Rp 61.667 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-15 | Kota: Kota Administrasi Jakarta Pusat | Komoditas: Cabai Merah Keriting | Harga: Rp 96.056 | Median normal: Rp 47.600 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-18 | Kota: Kota Administrasi Jakarta Pusat | Komoditas: Cabai Merah Keriting | Harga: Rp 95.778 | Median normal: Rp 47.600 | Rasio: 2.0x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-02-29 | Kota: Kota Administrasi Jakarta Pusat | Komoditas: Cabai Merah Keriting | Harga: Rp 95.383 | Median normal: Rp 47.600 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-27 | Kota: Kota Administrasi Jakarta Pusat | Komoditas: Cabai Merah Keriting | Harga: Rp 95.383 | Median normal: Rp 47.600 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-01 | Kota: Kota Administrasi Jakarta Pusat | Komoditas: Cabai Merah Keriting | Harga: Rp 95.383 | Median normal: Rp 47.600 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-04 | Kota: Kota Administrasi Jakarta Pusat | Komoditas: Cabai Merah Keriting | Harga: Rp 95.383 | Median normal: Rp 47.600 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-28 | Kota: Kota Administrasi Jakarta Pusat | Komoditas: Cabai Merah Keriting | Harga: Rp 95.383 | Median normal: Rp 47.600 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-06-21 | Kota: Kabupaten Parigi Moutong | Komoditas: Cabai Merah Keriting | Harga: Rp 76.667 | Median normal: Rp 38.333 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-07-02 | Kota: Kabupaten Buton | Komoditas: Cabai Merah Keriting | Harga: Rp 100.000 | Median normal: Rp 50.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-19 | Kota: Kabupaten Wakatobi | Komoditas: Cabai Rawit Merah | Harga: Rp 120.000 | Median normal: Rp 60.000 | Rasio: 2.0x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-07-01 | Kota: Kabupaten Kupang | Komoditas: Cabai Merah Keriting | Harga: Rp 80.000 | Median normal: Rp 40.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-07-29 | Kota: Kabupaten Manggarai | Komoditas: Cabai Rawit Merah | Harga: Rp 80.000 | Median normal: Rp 40.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-07-02 | Kota: Kabupaten Kupang | Komoditas: Cabai Merah Keriting | Harga: Rp 80.000 | Median normal: Rp 40.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-07-05 | Kota: Kabupaten Kupang | Komoditas: Cabai Merah Keriting | Harga: Rp 80.000 | Median normal: Rp 40.000 | Rasio: 2.0x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-07-03 | Kota: Kabupaten Kupang | Komoditas: Cabai Merah Keriting | Harga: Rp 80.000 | Median normal: Rp 40.000 | Rasio: 2.0x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-07-26 | Kota: Kabupaten Manggarai | Komoditas: Cabai Rawit Merah | Harga: Rp 80.000 | Median normal: Rp 40.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-07-04 | Kota: Kabupaten Kupang | Komoditas: Cabai Merah Keriting | Harga: Rp 80.000 | Median normal: Rp 40.000 | Rasio: 2.0x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-06-24 | Kota: Kabupaten Buton | Komoditas: Cabai Merah Keriting | Harga: Rp 100.000 | Median normal: Rp 50.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-30 | Kota: Kabupaten Belitung Timur | Komoditas: Bawang Merah | Harga: Rp 80.000 | Median normal: Rp 40.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-07-25 | Kota: Kabupaten Manggarai | Komoditas: Cabai Rawit Merah | Harga: Rp 80.000 | Median normal: Rp 40.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-06-26 | Kota: Kabupaten Kupang | Komoditas: Cabai Merah Keriting | Harga: Rp 80.000 | Median normal: Rp 40.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-05-06 | Kota: Kabupaten Tambrauw | Komoditas: Cabai Rawit Merah | Harga: Rp 120.000 | Median normal: Rp 60.000 | Rasio: 2.0x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-05-03 | Kota: Kabupaten Belitung Timur | Komoditas: Bawang Merah | Harga: Rp 80.000 | Median normal: Rp 40.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-05-02 | Kota: Kabupaten Tambrauw | Komoditas: Cabai Rawit Merah | Harga: Rp 120.000 | Median normal: Rp 60.000 | Rasio: 2.0x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-06-26 | Kota: Kabupaten Buton | Komoditas: Cabai Merah Keriting | Harga: Rp 100.000 | Median normal: Rp 50.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-05-03 | Kota: Kabupaten Tambrauw | Komoditas: Cabai Rawit Merah | Harga: Rp 120.000 | Median normal: Rp 60.000 | Rasio: 2.0x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-06-27 | Kota: Kabupaten Kupang | Komoditas: Cabai Merah Keriting | Harga: Rp 80.000 | Median normal: Rp 40.000 | Rasio: 2.0x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-03-05 | Kota: Kabupaten Brebes | Komoditas: Cabai Merah Keriting | Harga: Rp 60.000 | Median normal: Rp 30.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-06-25 | Kota: Kabupaten Kupang | Komoditas: Cabai Merah Keriting | Harga: Rp 80.000 | Median normal: Rp 40.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-05-02 | Kota: Kabupaten Belitung Timur | Komoditas: Bawang Merah | Harga: Rp 80.000 | Median normal: Rp 40.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-06-28 | Kota: Kabupaten Kupang | Komoditas: Cabai Merah Keriting | Harga: Rp 80.000 | Median normal: Rp 40.000 | Rasio: 2.0x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-07-01 | Kota: Kabupaten Buton | Komoditas: Cabai Merah Keriting | Harga: Rp 100.000 | Median normal: Rp 50.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-06-25 | Kota: Kabupaten Buton | Komoditas: Cabai Merah Keriting | Harga: Rp 100.000 | Median normal: Rp 50.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-06 | Kota: Kabupaten Brebes | Komoditas: Cabai Merah Keriting | Harga: Rp 60.000 | Median normal: Rp 30.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-16 | Kota: Kabupaten Maluku Barat Daya | Komoditas: Cabai Rawit Merah | Harga: Rp 123.333 | Median normal: Rp 61.667 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-23 | Kota: Kabupaten Maluku Barat Daya | Komoditas: Cabai Rawit Merah | Harga: Rp 123.333 | Median normal: Rp 61.667 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-13 | Kota: Kabupaten Maluku Barat Daya | Komoditas: Cabai Rawit Merah | Harga: Rp 123.333 | Median normal: Rp 61.667 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-12 | Kota: Kabupaten Maluku Barat Daya | Komoditas: Cabai Rawit Merah | Harga: Rp 123.333 | Median normal: Rp 61.667 | Rasio: 2.0x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-02-20 | Kota: Kabupaten Maluku Barat Daya | Komoditas: Cabai Rawit Merah | Harga: Rp 123.333 | Median normal: Rp 61.667 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-26 | Kota: Kabupaten Maluku Barat Daya | Komoditas: Cabai Rawit Merah | Harga: Rp 123.333 | Median normal: Rp 61.667 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-07 | Kota: Kabupaten Maluku Barat Daya | Komoditas: Cabai Rawit Merah | Harga: Rp 123.333 | Median normal: Rp 61.667 | Rasio: 2.0x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-02-29 | Kota: Kabupaten Maluku Barat Daya | Komoditas: Cabai Rawit Merah | Harga: Rp 123.333 | Median normal: Rp 61.667 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-06 | Kota: Kabupaten Maluku Barat Daya | Komoditas: Cabai Rawit Merah | Harga: Rp 123.333 | Median normal: Rp 61.667 | Rasio: 2.0x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-02-27 | Kota: Kabupaten Maluku Barat Daya | Komoditas: Cabai Rawit Merah | Harga: Rp 123.333 | Median normal: Rp 61.667 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-21 | Kota: Kabupaten Maluku Barat Daya | Komoditas: Cabai Rawit Merah | Harga: Rp 123.333 | Median normal: Rp 61.667 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-19 | Kota: Kabupaten Maluku Barat Daya | Komoditas: Cabai Rawit Merah | Harga: Rp 123.333 | Median normal: Rp 61.667 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-15 | Kota: Kabupaten Maluku Barat Daya | Komoditas: Cabai Rawit Merah | Harga: Rp 123.333 | Median normal: Rp 61.667 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-15 | Kota: Kabupaten Brebes | Komoditas: Cabai Rawit Merah | Harga: Rp 71.333 | Median normal: Rp 35.667 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-01 | Kota: Kabupaten Maluku Barat Daya | Komoditas: Cabai Rawit Merah | Harga: Rp 122.500 | Median normal: Rp 61.667 | Rasio: 2.0x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-02-02 | Kota: Kabupaten Maluku Barat Daya | Komoditas: Cabai Rawit Merah | Harga: Rp 122.500 | Median normal: Rp 61.667 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-05 | Kota: Kabupaten Maluku Barat Daya | Komoditas: Cabai Rawit Merah | Harga: Rp 122.500 | Median normal: Rp 61.667 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-07-29 | Kota: Kabupaten Indramayu | Komoditas: Cabai Rawit Merah | Harga: Rp 83.333 | Median normal: Rp 42.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-07-30 | Kota: Kabupaten Indramayu | Komoditas: Cabai Rawit Merah | Harga: Rp 83.333 | Median normal: Rp 42.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-07-26 | Kota: Kabupaten Indramayu | Komoditas: Cabai Rawit Merah | Harga: Rp 83.333 | Median normal: Rp 42.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-14 | Kota: Kota Administrasi Jakarta Pusat | Komoditas: Cabai Merah Keriting | Harga: Rp 94.000 | Median normal: Rp 47.600 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-26 | Kota: Kabupaten Lampung Selatan | Komoditas: Cabai Rawit Merah | Harga: Rp 77.000 | Median normal: Rp 39.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-23 | Kota: Kabupaten Lampung Selatan | Komoditas: Cabai Rawit Merah | Harga: Rp 77.000 | Median normal: Rp 39.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-22 | Kota: Kabupaten Lampung Selatan | Komoditas: Cabai Rawit Merah | Harga: Rp 77.000 | Median normal: Rp 39.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-21 | Kota: Kabupaten Lampung Selatan | Komoditas: Cabai Rawit Merah | Harga: Rp 77.000 | Median normal: Rp 39.000 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-19 | Kota: Kabupaten Brebes | Komoditas: Cabai Rawit Merah | Harga: Rp 70.167 | Median normal: Rp 35.667 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-01 | Kota: Kabupaten Brebes | Komoditas: Cabai Rawit Merah | Harga: Rp 70.000 | Median normal: Rp 35.667 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-20 | Kota: Kabupaten Brebes | Komoditas: Cabai Rawit Merah | Harga: Rp 70.000 | Median normal: Rp 35.667 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-06 | Kota: Kabupaten Maluku Barat Daya | Komoditas: Cabai Rawit Merah | Harga: Rp 120.667 | Median normal: Rp 61.667 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-08 | Kota: Kabupaten Maluku Barat Daya | Komoditas: Cabai Rawit Merah | Harga: Rp 120.667 | Median normal: Rp 61.667 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-05 | Kota: Kabupaten Maluku Barat Daya | Komoditas: Cabai Rawit Merah | Harga: Rp 120.667 | Median normal: Rp 61.667 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-04 | Kota: Kabupaten Maluku Barat Daya | Komoditas: Cabai Rawit Merah | Harga: Rp 120.667 | Median normal: Rp 61.667 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-01 | Kota: Kabupaten Maluku Barat Daya | Komoditas: Cabai Rawit Merah | Harga: Rp 120.667 | Median normal: Rp 61.667 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-07 | Kota: Kabupaten Maluku Barat Daya | Komoditas: Cabai Rawit Merah | Harga: Rp 120.667 | Median normal: Rp 61.667 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-16 | Kota: Kabupaten Brebes | Komoditas: Cabai Rawit Merah | Harga: Rp 69.667 | Median normal: Rp 35.667 | Rasio: 2.0x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-26 | Kota: Kota Sabang | Komoditas: Cabai Rawit Merah | Harga: Rp 78.000 | Median normal: Rp 40.000 | Rasio: 1.9x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-19 | Kota: Kabupaten Tanggamus | Komoditas: Bawang Merah | Harga: Rp 50.000 | Median normal: Rp 25.667 | Rasio: 1.9x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-07-31 | Kota: Kabupaten Indramayu | Komoditas: Cabai Rawit Merah | Harga: Rp 81.667 | Median normal: Rp 42.000 | Rasio: 1.9x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-13 | Kota: Kota Administrasi Jakarta Pusat | Komoditas: Cabai Merah Keriting | Harga: Rp 92.500 | Median normal: Rp 47.600 | Rasio: 1.9x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-23 | Kota: Kota Administrasi Jakarta Pusat | Komoditas: Cabai Merah Keriting | Harga: Rp 92.333 | Median normal: Rp 47.600 | Rasio: 1.9x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-15 | Kota: Kabupaten Bungo | Komoditas: Cabai Rawit Merah | Harga: Rp 100.000 | Median normal: Rp 51.667 | Rasio: 1.9x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-22 | Kota: Kabupaten Bungo | Komoditas: Cabai Rawit Merah | Harga: Rp 100.000 | Median normal: Rp 51.667 | Rasio: 1.9x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-21 | Kota: Kabupaten Bungo | Komoditas: Cabai Rawit Merah | Harga: Rp 100.000 | Median normal: Rp 51.667 | Rasio: 1.9x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-26 | Kota: Kabupaten Musi Rawas Utara | Komoditas: Cabai Rawit Merah | Harga: Rp 85.000 | Median normal: Rp 44.000 | Rasio: 1.9x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-22 | Kota: Kota Administrasi Jakarta Pusat | Komoditas: Cabai Merah Keriting | Harga: Rp 91.500 | Median normal: Rp 47.600 | Rasio: 1.9x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-26 | Kota: Kota Administrasi Jakarta Pusat | Komoditas: Cabai Merah Keriting | Harga: Rp 91.217 | Median normal: Rp 47.600 | Rasio: 1.9x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-07 | Kota: Kabupaten Brebes | Komoditas: Cabai Merah Keriting | Harga: Rp 57.333 | Median normal: Rp 30.000 | Rasio: 1.9x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-01 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 55.000 | Median normal: Rp 28.900 | Rasio: 1.9x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-04 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 55.000 | Median normal: Rp 28.900 | Rasio: 1.9x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-02 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 55.000 | Median normal: Rp 28.900 | Rasio: 1.9x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-05 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 55.000 | Median normal: Rp 28.900 | Rasio: 1.9x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-03 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 55.000 | Median normal: Rp 28.900 | Rasio: 1.9x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-27 | Kota: Kabupaten Lampung Selatan | Komoditas: Cabai Rawit Merah | Harga: Rp 74.000 | Median normal: Rp 39.000 | Rasio: 1.9x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-01 | Kota: Kabupaten Brebes | Komoditas: Cabai Merah Keriting | Harga: Rp 56.667 | Median normal: Rp 30.000 | Rasio: 1.9x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-07-26 | Kota: Kota Depok | Komoditas: Cabai Rawit Merah | Harga: Rp 85.000 | Median normal: Rp 45.000 | Rasio: 1.9x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-07-25 | Kota: Kota Depok | Komoditas: Cabai Rawit Merah | Harga: Rp 85.000 | Median normal: Rp 45.000 | Rasio: 1.9x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-01 | Kota: Kabupaten Puncak | Komoditas: Telur Ayam Ras | Harga: Rp 130.000 | Median normal: Rp 68.900 | Rasio: 1.9x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-26 | Kota: Kabupaten Aceh Timur | Komoditas: Cabai Rawit Merah | Harga: Rp 75.000 | Median normal: Rp 40.000 | Rasio: 1.9x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-08 | Kota: Kabupaten Brebes | Komoditas: Cabai Merah Keriting | Harga: Rp 56.000 | Median normal: Rp 30.000 | Rasio: 1.9x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-18 | Kota: Kabupaten Aceh Besar | Komoditas: Bawang Merah | Harga: Rp 65.000 | Median normal: Rp 35.000 | Rasio: 1.9x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-19 | Kota: Kabupaten Aceh Besar | Komoditas: Bawang Merah | Harga: Rp 65.000 | Median normal: Rp 35.000 | Rasio: 1.9x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-17 | Kota: Kabupaten Aceh Besar | Komoditas: Bawang Merah | Harga: Rp 65.000 | Median normal: Rp 35.000 | Rasio: 1.9x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-15 | Kota: Kota Kediri | Komoditas: Cabai Rawit Merah | Harga: Rp 50.000 | Median normal: Rp 27.000 | Rasio: 1.9x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-22 | Kota: Kota Kediri | Komoditas: Cabai Rawit Merah | Harga: Rp 50.000 | Median normal: Rp 27.000 | Rasio: 1.9x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-04 | Kota: Kabupaten Ciamis | Komoditas: Cabai Merah Keriting | Harga: Rp 90.000 | Median normal: Rp 49.000 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-05 | Kota: Kabupaten Ciamis | Komoditas: Cabai Merah Keriting | Harga: Rp 90.000 | Median normal: Rp 49.000 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-15 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 53.000 | Median normal: Rp 28.900 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-19 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 53.000 | Median normal: Rp 28.900 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-20 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 53.000 | Median normal: Rp 28.900 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-25 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 53.000 | Median normal: Rp 28.900 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-28 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 53.000 | Median normal: Rp 28.900 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-21 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 53.000 | Median normal: Rp 28.900 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-26 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 53.000 | Median normal: Rp 28.900 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-14 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 53.000 | Median normal: Rp 28.900 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-18 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 53.000 | Median normal: Rp 28.900 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-13 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 53.000 | Median normal: Rp 28.900 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-22 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 53.000 | Median normal: Rp 28.900 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-27 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 53.000 | Median normal: Rp 28.900 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-22 | Kota: Kabupaten Malinau | Komoditas: Cabai Rawit Merah | Harga: Rp 130.000 | Median normal: Rp 71.667 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-23 | Kota: Kabupaten Malinau | Komoditas: Cabai Rawit Merah | Harga: Rp 130.000 | Median normal: Rp 71.667 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-08-01 | Kota: Kabupaten Kuningan | Komoditas: Cabai Rawit Merah | Harga: Rp 90.000 | Median normal: Rp 50.000 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-15 | Kota: Kabupaten Mimika | Komoditas: Bawang Merah | Harga: Rp 90.000 | Median normal: Rp 50.000 | Rasio: 1.8x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-07-31 | Kota: Kabupaten Kuningan | Komoditas: Cabai Rawit Merah | Harga: Rp 90.000 | Median normal: Rp 50.000 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-07-30 | Kota: Kabupaten Kuningan | Komoditas: Cabai Rawit Merah | Harga: Rp 90.000 | Median normal: Rp 50.000 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-07-29 | Kota: Kabupaten Kuningan | Komoditas: Cabai Rawit Merah | Harga: Rp 90.000 | Median normal: Rp 50.000 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-04 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 52.000 | Median normal: Rp 28.900 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-05 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 52.000 | Median normal: Rp 28.900 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-06 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 52.000 | Median normal: Rp 28.900 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-07 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 52.000 | Median normal: Rp 28.900 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-08 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 52.000 | Median normal: Rp 28.900 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-05 | Kota: Kabupaten Mojokerto | Komoditas: Cabai Rawit Merah | Harga: Rp 45.000 | Median normal: Rp 25.300 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-06 | Kota: Kabupaten Mojokerto | Komoditas: Cabai Rawit Merah | Harga: Rp 45.000 | Median normal: Rp 25.300 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-26 | Kota: Kabupaten Mojokerto | Komoditas: Cabai Rawit Merah | Harga: Rp 45.000 | Median normal: Rp 25.300 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-20 | Kota: Kabupaten Mojokerto | Komoditas: Cabai Rawit Merah | Harga: Rp 45.000 | Median normal: Rp 25.300 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-29 | Kota: Kabupaten Mojokerto | Komoditas: Cabai Rawit Merah | Harga: Rp 45.000 | Median normal: Rp 25.300 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-27 | Kota: Kabupaten Mojokerto | Komoditas: Cabai Rawit Merah | Harga: Rp 45.000 | Median normal: Rp 25.300 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-07 | Kota: Kabupaten Mojokerto | Komoditas: Cabai Rawit Merah | Harga: Rp 45.000 | Median normal: Rp 25.300 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-28 | Kota: Kabupaten Mojokerto | Komoditas: Cabai Rawit Merah | Harga: Rp 45.000 | Median normal: Rp 25.300 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-23 | Kota: Kabupaten Mojokerto | Komoditas: Cabai Rawit Merah | Harga: Rp 45.000 | Median normal: Rp 25.300 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-08 | Kota: Kabupaten Mojokerto | Komoditas: Cabai Rawit Merah | Harga: Rp 45.000 | Median normal: Rp 25.300 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-13 | Kota: Kabupaten Mojokerto | Komoditas: Cabai Rawit Merah | Harga: Rp 45.000 | Median normal: Rp 25.300 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-15 | Kota: Kabupaten Mojokerto | Komoditas: Cabai Rawit Merah | Harga: Rp 45.000 | Median normal: Rp 25.300 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-19 | Kota: Kabupaten Mojokerto | Komoditas: Cabai Rawit Merah | Harga: Rp 45.000 | Median normal: Rp 25.300 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-21 | Kota: Kabupaten Mojokerto | Komoditas: Cabai Rawit Merah | Harga: Rp 45.000 | Median normal: Rp 25.300 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-22 | Kota: Kabupaten Mojokerto | Komoditas: Cabai Rawit Merah | Harga: Rp 45.000 | Median normal: Rp 25.300 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-16 | Kota: Kabupaten Mojokerto | Komoditas: Cabai Rawit Merah | Harga: Rp 45.000 | Median normal: Rp 25.300 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-04 | Kota: Kabupaten Mojokerto | Komoditas: Cabai Rawit Merah | Harga: Rp 45.000 | Median normal: Rp 25.300 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-12 | Kota: Kabupaten Mojokerto | Komoditas: Cabai Rawit Merah | Harga: Rp 45.000 | Median normal: Rp 25.300 | Rasio: 1.8x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-03-01 | Kota: Kabupaten Mojokerto | Komoditas: Cabai Rawit Merah | Harga: Rp 45.000 | Median normal: Rp 25.300 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-25 | Kota: Kabupaten Gayo Lues | Komoditas: Bawang Merah | Harga: Rp 50.000 | Median normal: Rp 28.166 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-05-07 | Kota: Kabupaten Gayo Lues | Komoditas: Bawang Merah | Harga: Rp 50.000 | Median normal: Rp 28.166 | Rasio: 1.8x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-04-30 | Kota: Kabupaten Gayo Lues | Komoditas: Bawang Merah | Harga: Rp 50.000 | Median normal: Rp 28.166 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-05-06 | Kota: Kabupaten Gayo Lues | Komoditas: Bawang Merah | Harga: Rp 50.000 | Median normal: Rp 28.166 | Rasio: 1.8x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-05-08 | Kota: Kabupaten Gayo Lues | Komoditas: Bawang Merah | Harga: Rp 50.000 | Median normal: Rp 28.166 | Rasio: 1.8x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-05-03 | Kota: Kabupaten Gayo Lues | Komoditas: Bawang Merah | Harga: Rp 50.000 | Median normal: Rp 28.166 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-29 | Kota: Kabupaten Gayo Lues | Komoditas: Bawang Merah | Harga: Rp 50.000 | Median normal: Rp 28.166 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-05-13 | Kota: Kabupaten Gayo Lues | Komoditas: Bawang Merah | Harga: Rp 50.000 | Median normal: Rp 28.166 | Rasio: 1.8x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-05-02 | Kota: Kabupaten Gayo Lues | Komoditas: Bawang Merah | Harga: Rp 50.000 | Median normal: Rp 28.166 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-05-14 | Kota: Kabupaten Gayo Lues | Komoditas: Bawang Merah | Harga: Rp 50.000 | Median normal: Rp 28.166 | Rasio: 1.8x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-04-26 | Kota: Kabupaten Gayo Lues | Komoditas: Bawang Merah | Harga: Rp 50.000 | Median normal: Rp 28.166 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-06 | Kota: Kota Singkawang | Komoditas: Cabai Merah Keriting | Harga: Rp 85.000 | Median normal: Rp 48.000 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-07 | Kota: Kota Singkawang | Komoditas: Cabai Merah Keriting | Harga: Rp 85.000 | Median normal: Rp 48.000 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-08 | Kota: Kota Singkawang | Komoditas: Cabai Merah Keriting | Harga: Rp 85.000 | Median normal: Rp 48.000 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-13 | Kota: Kota Singkawang | Komoditas: Cabai Merah Keriting | Harga: Rp 85.000 | Median normal: Rp 48.000 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-25 | Kota: Kabupaten Karawang | Komoditas: Bawang Merah | Harga: Rp 70.000 | Median normal: Rp 40.000 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-07-09 | Kota: Kabupaten Kupang | Komoditas: Cabai Merah Keriting | Harga: Rp 70.000 | Median normal: Rp 40.000 | Rasio: 1.8x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-07-11 | Kota: Kabupaten Kupang | Komoditas: Cabai Merah Keriting | Harga: Rp 70.000 | Median normal: Rp 40.000 | Rasio: 1.8x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-07-12 | Kota: Kabupaten Kupang | Komoditas: Cabai Merah Keriting | Harga: Rp 70.000 | Median normal: Rp 40.000 | Rasio: 1.8x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-07-10 | Kota: Kabupaten Kupang | Komoditas: Cabai Merah Keriting | Harga: Rp 70.000 | Median normal: Rp 40.000 | Rasio: 1.8x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-07-15 | Kota: Kabupaten Kupang | Komoditas: Cabai Merah Keriting | Harga: Rp 70.000 | Median normal: Rp 40.000 | Rasio: 1.8x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-04-29 | Kota: Kabupaten Karawang | Komoditas: Bawang Merah | Harga: Rp 70.000 | Median normal: Rp 40.000 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-05-02 | Kota: Kabupaten Karawang | Komoditas: Bawang Merah | Harga: Rp 70.000 | Median normal: Rp 40.000 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-26 | Kota: Kabupaten Karawang | Komoditas: Bawang Merah | Harga: Rp 70.000 | Median normal: Rp 40.000 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-07-08 | Kota: Kabupaten Kupang | Komoditas: Cabai Merah Keriting | Harga: Rp 70.000 | Median normal: Rp 40.000 | Rasio: 1.8x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-04-24 | Kota: Kabupaten Karawang | Komoditas: Bawang Merah | Harga: Rp 70.000 | Median normal: Rp 40.000 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-23 | Kota: Kabupaten Karawang | Komoditas: Bawang Merah | Harga: Rp 70.000 | Median normal: Rp 40.000 | Rasio: 1.8x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-04-22 | Kota: Kabupaten Karawang | Komoditas: Bawang Merah | Harga: Rp 70.000 | Median normal: Rp 40.000 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-21 | Kota: Kota Palangkaraya | Komoditas: Cabai Rawit Merah | Harga: Rp 105.000 | Median normal: Rp 60.000 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-19 | Kota: Kabupaten Karawang | Komoditas: Bawang Merah | Harga: Rp 70.000 | Median normal: Rp 40.000 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-18 | Kota: Kabupaten Karawang | Komoditas: Bawang Merah | Harga: Rp 70.000 | Median normal: Rp 40.000 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-17 | Kota: Kabupaten Karawang | Komoditas: Bawang Merah | Harga: Rp 70.000 | Median normal: Rp 40.000 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-05-03 | Kota: Kabupaten Karawang | Komoditas: Bawang Merah | Harga: Rp 70.000 | Median normal: Rp 40.000 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-27 | Kota: Kabupaten Aceh Timur | Komoditas: Cabai Rawit Merah | Harga: Rp 70.000 | Median normal: Rp 40.000 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-30 | Kota: Kabupaten Karawang | Komoditas: Bawang Merah | Harga: Rp 70.000 | Median normal: Rp 40.000 | Rasio: 1.8x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-06-04 | Kota: Kabupaten Mimika | Komoditas: Cabai Merah Keriting | Harga: Rp 130.000 | Median normal: Rp 75.000 | Rasio: 1.7x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-06-05 | Kota: Kabupaten Mimika | Komoditas: Cabai Merah Keriting | Harga: Rp 130.000 | Median normal: Rp 75.000 | Rasio: 1.7x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-02-12 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 50.000 | Median normal: Rp 28.900 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-29 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 50.000 | Median normal: Rp 28.900 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-15 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 50.000 | Median normal: Rp 28.900 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-13 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 50.000 | Median normal: Rp 28.900 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-23 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 50.000 | Median normal: Rp 28.900 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-19 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 50.000 | Median normal: Rp 28.900 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-01 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 50.000 | Median normal: Rp 28.900 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-26 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 50.000 | Median normal: Rp 28.900 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-27 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 50.000 | Median normal: Rp 28.900 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-01 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 50.000 | Median normal: Rp 28.900 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-07 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 50.000 | Median normal: Rp 28.900 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-05 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 50.000 | Median normal: Rp 28.900 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-22 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 50.000 | Median normal: Rp 28.900 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-06 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 50.000 | Median normal: Rp 28.900 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-28 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 50.000 | Median normal: Rp 28.900 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-02 | Kota: Kabupaten Merangin | Komoditas: Telur Ayam Ras | Harga: Rp 50.000 | Median normal: Rp 28.900 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-06 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.750 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-02-05 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.750 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-01 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.750 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-02-15 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.750 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-13 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.750 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-12 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.750 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-02-07 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.750 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-02-02 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.750 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-06 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.700 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-20 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.700 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-28 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.700 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-21 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.700 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-27 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.700 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-20 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.700 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-14 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.700 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-18 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.700 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-25 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.700 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-03-05 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.700 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-07 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.700 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-16 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.700 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-15 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.700 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-26 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.700 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-26 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.700 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-03-08 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.700 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-19 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.700 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-21 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.700 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-03-13 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.700 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-29 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.700 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-22 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.700 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-19 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.700 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-23 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.700 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-22 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.700 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-03-04 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.700 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-01 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.700 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-08-07 | Kota: Kabupaten Pringsewu | Komoditas: Cabai Rawit Merah | Harga: Rp 62.000 | Median normal: Rp 36.000 | Rasio: 1.7x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-08-06 | Kota: Kabupaten Pringsewu | Komoditas: Cabai Rawit Merah | Harga: Rp 62.000 | Median normal: Rp 36.000 | Rasio: 1.7x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-08-05 | Kota: Kabupaten Pringsewu | Komoditas: Cabai Rawit Merah | Harga: Rp 62.000 | Median normal: Rp 36.000 | Rasio: 1.7x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-03-27 | Kota: Kabupaten Bandung Barat | Komoditas: Cabai Rawit Merah | Harga: Rp 58.500 | Median normal: Rp 34.000 | Rasio: 1.7x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-04-24 | Kota: Kabupaten Gayo Lues | Komoditas: Bawang Merah | Harga: Rp 48.333 | Median normal: Rp 28.166 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-05-16 | Kota: Kabupaten Gayo Lues | Komoditas: Bawang Merah | Harga: Rp 48.333 | Median normal: Rp 28.166 | Rasio: 1.7x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-04-23 | Kota: Kabupaten Gayo Lues | Komoditas: Bawang Merah | Harga: Rp 48.333 | Median normal: Rp 28.166 | Rasio: 1.7x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-05-15 | Kota: Kabupaten Gayo Lues | Komoditas: Bawang Merah | Harga: Rp 48.333 | Median normal: Rp 28.166 | Rasio: 1.7x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-04-18 | Kota: Kabupaten Gayo Lues | Komoditas: Bawang Merah | Harga: Rp 48.333 | Median normal: Rp 28.166 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-19 | Kota: Kabupaten Gayo Lues | Komoditas: Bawang Merah | Harga: Rp 48.333 | Median normal: Rp 28.166 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-22 | Kota: Kabupaten Gayo Lues | Komoditas: Bawang Merah | Harga: Rp 48.333 | Median normal: Rp 28.166 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-02-23 | Kota: Kabupaten Musi Rawas Utara | Komoditas: Cabai Rawit Merah | Harga: Rp 75.000 | Median normal: Rp 44.000 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-24 | Kota: Kabupaten Karo | Komoditas: Bawang Merah | Harga: Rp 59.000 | Median normal: Rp 34.667 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-29 | Kota: Kabupaten Karo | Komoditas: Bawang Merah | Harga: Rp 59.000 | Median normal: Rp 34.667 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-23 | Kota: Kabupaten Karo | Komoditas: Bawang Merah | Harga: Rp 59.000 | Median normal: Rp 34.667 | Rasio: 1.7x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-04-25 | Kota: Kabupaten Karo | Komoditas: Bawang Merah | Harga: Rp 59.000 | Median normal: Rp 34.667 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-26 | Kota: Kabupaten Karo | Komoditas: Bawang Merah | Harga: Rp 59.000 | Median normal: Rp 34.667 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-03-14 | Kota: Kota Tebing Tinggi | Komoditas: Cabai Rawit Merah | Harga: Rp 89.333 | Median normal: Rp 52.667 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-04-30 | Kota: Kabupaten Samosir | Komoditas: Telur Ayam Ras | Harga: Rp 45.000 | Median normal: Rp 26.666 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-05-07 | Kota: Kabupaten Samosir | Komoditas: Telur Ayam Ras | Harga: Rp 45.000 | Median normal: Rp 26.666 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-05-03 | Kota: Kabupaten Samosir | Komoditas: Telur Ayam Ras | Harga: Rp 45.000 | Median normal: Rp 26.666 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-05-06 | Kota: Kabupaten Samosir | Komoditas: Telur Ayam Ras | Harga: Rp 45.000 | Median normal: Rp 26.666 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-05-02 | Kota: Kabupaten Samosir | Komoditas: Telur Ayam Ras | Harga: Rp 45.000 | Median normal: Rp 26.666 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-05-08 | Kota: Kabupaten Samosir | Komoditas: Telur Ayam Ras | Harga: Rp 45.000 | Median normal: Rp 26.666 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-07-31 | Kota: Kabupaten Cianjur | Komoditas: Cabai Rawit Merah | Harga: Rp 78.333 | Median normal: Rp 46.667 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-08-01 | Kota: Kabupaten Cianjur | Komoditas: Cabai Rawit Merah | Harga: Rp 78.333 | Median normal: Rp 46.667 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-08-02 | Kota: Kabupaten Cianjur | Komoditas: Cabai Rawit Merah | Harga: Rp 78.333 | Median normal: Rp 46.667 | Rasio: 1.7x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-07-30 | Kota: Kabupaten Cianjur | Komoditas: Cabai Rawit Merah | Harga: Rp 78.333 | Median normal: Rp 46.667 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-07-02 | Kota: Kabupaten Halmahera Selatan | Komoditas: Cabai Merah Keriting | Harga: Rp 100.000 | Median normal: Rp 60.000 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-07-01 | Kota: Kabupaten Halmahera Selatan | Komoditas: Cabai Merah Keriting | Harga: Rp 100.000 | Median normal: Rp 60.000 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-07-05 | Kota: Kabupaten Halmahera Selatan | Komoditas: Cabai Merah Keriting | Harga: Rp 100.000 | Median normal: Rp 60.000 | Rasio: 1.7x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-07-04 | Kota: Kabupaten Halmahera Selatan | Komoditas: Cabai Merah Keriting | Harga: Rp 100.000 | Median normal: Rp 60.000 | Rasio: 1.7x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-06-20 | Kota: Kabupaten Halmahera Selatan | Komoditas: Cabai Merah Keriting | Harga: Rp 100.000 | Median normal: Rp 60.000 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-07-03 | Kota: Kabupaten Halmahera Selatan | Komoditas: Cabai Merah Keriting | Harga: Rp 100.000 | Median normal: Rp 60.000 | Rasio: 1.7x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-08-15 | Kota: Kabupaten Nunukan | Komoditas: Cabai Rawit Merah | Harga: Rp 100.000 | Median normal: Rp 60.000 | Rasio: 1.7x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-08-02 | Kota: Kabupaten Pringsewu | Komoditas: Cabai Rawit Merah | Harga: Rp 60.000 | Median normal: Rp 36.000 | Rasio: 1.7x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-08-20 | Kota: Kabupaten Nunukan | Komoditas: Cabai Rawit Merah | Harga: Rp 100.000 | Median normal: Rp 60.000 | Rasio: 1.7x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-08-01 | Kota: Kabupaten Pringsewu | Komoditas: Cabai Rawit Merah | Harga: Rp 60.000 | Median normal: Rp 36.000 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-08-19 | Kota: Kabupaten Nunukan | Komoditas: Cabai Rawit Merah | Harga: Rp 100.000 | Median normal: Rp 60.000 | Rasio: 1.7x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-02-26 | Kota: Kabupaten Halmahera Selatan | Komoditas: Cabai Merah Keriting | Harga: Rp 100.000 | Median normal: Rp 60.000 | Rasio: 1.7x -> FLAG: POSSIBLY_VALID_SPIKE
- Tanggal: 2024-08-28 | Kota: Kabupaten Nunukan | Komoditas: Cabai Rawit Merah | Harga: Rp 100.000 | Median normal: Rp 60.000 | Rasio: 1.7x -> FLAG: LIKELY_ERROR
- Tanggal: 2024-08-29 | Kota: Kabupaten Nunukan | Komoditas: Cabai Rawit Merah | Harga: Rp 100.000 | Median normal: Rp 60.000 | Rasio: 1.7x -> FLAG: LIKELY_ERROR
- Ditampilkan 500 baris teratas dari total 37759 outlier. Lihat CSV detail untuk seluruh baris.

### C3. Nilai Nol dan Negatif

- Jumlah harga = 0: 211697
- Jumlah harga < 0: 0
- Semua nilai 0 dan negatif harus di-flag sebagai kemungkinan besar input error.

## D. Keputusan Go/No-Go

### D1. Matriks Keputusan

| komoditas | kota_coverage | missing_pct | outlier_pct | verdict |
| --- | --- | --- | --- | --- |
| Bawang Merah | 509/511 kota | 83.3% | 0.3% | CARI_ALTERNATIF |
| Bawang Putih | 483/511 kota | 83.3% | 2.1% | CARI_ALTERNATIF |
| Beras Medium | 465/511 kota | 83.3% | 2.6% | CARI_ALTERNATIF |
| Beras Premium | 479/511 kota | 83.3% | 2.8% | CARI_ALTERNATIF |
| Cabai Merah Keriting | 488/511 kota | 83.3% | 0.3% | CARI_ALTERNATIF |
| Cabai Rawit Merah | 456/511 kota | 83.3% | 0.4% | CARI_ALTERNATIF |
| Gula Pasir Curah | 493/511 kota | 83.3% | 3.9% | CARI_ALTERNATIF |
| Minyak Goreng Sawit Kemasan Premium | 504/511 kota | 83.3% | 3.1% | CARI_ALTERNATIF |
| Telur Ayam Ras | 510/511 kota | 83.3% | 1.2% | CARI_ALTERNATIF |

Matriks CSV tersimpan di data/interim/audit_summary.csv

### D2. Rekomendasi Strategi Handling

- Missing dates: interpolasi linear untuk gap < 3 hari.
- Missing dates: forward-fill untuk gap 3-7 hari.
- Missing dates: set NO_DATA untuk gap > 7 hari.
- Outlier error: ganti dengan rolling median 7 hari di sekitar titik outlier.
- Kota dengan missing > 20%: exclude dari analisis utama, tetap dicatat di appendix.

### D3. Appendix Kota Kritis

Jumlah kota dengan missing > 20% (akumulasi lintas komoditas): 511 dari 511 kota.
Contoh 20 kota paling kritis:

| kota | missing_pct |
| --- | --- |
| Kabupaten Aceh Barat | 83.3% |
| Kabupaten Seram Bagian Timur | 83.3% |
| Kabupaten Sintang | 83.3% |
| Kabupaten Sinjai | 83.3% |
| Kabupaten Simeulue | 83.3% |
| Kabupaten Simalungun | 83.3% |
| Kabupaten Sikka | 83.3% |
| Kabupaten Sijunjung | 83.3% |
| Kabupaten Sigi | 83.3% |
| Kabupaten Sidoarjo | 83.3% |
| Kabupaten Sidenreng Rappang | 83.3% |
| Kabupaten Siak | 83.3% |
| Kabupaten Seruyan | 83.3% |
| Kabupaten Serdang Bedagai | 83.3% |
| Kabupaten Serang | 83.3% |
| Kabupaten Seram Bagian Barat | 83.3% |
| Kabupaten Sleman | 83.3% |
| Kabupaten Semarang | 83.3% |
| Kabupaten Seluma | 83.3% |
| Kabupaten Sekadau | 83.3% |
