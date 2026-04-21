# Dashboard Wireframe Specification - PanganWatch ID

Tanggal dokumen: 2026-04-20
Status: Ready for implementation handoff (frontend + backend API)

## 1. Tujuan Produk dan Konteks Presentasi

PanganWatch ID adalah dashboard prediksi dan monitoring harga pangan Indonesia untuk presentasi datathon Microsoft Elevate.

Target presentasi:
- Juri teknikal: melihat kompleksitas model, confidence interval, anomaly scoring, dan integrasi Azure.
- Juri kebijakan: melihat insight yang actionable dengan threshold kebijakan yang jelas.
- Demo live 3 menit: alur harus cepat, minim klik, dan visual tidak ambigu.

Target outcome demo:
- Dalam <= 60 detik, user paham status nasional (stabil/waspada/kritis).
- Dalam <= 120 detik, user bisa eksplor pola kota-komoditas yang relevan.
- Dalam <= 180 detik, user bisa menunjukkan rekomendasi kebijakan berbasis prediksi.

## 2. Ruang Lingkup Data dan Asumsi

Sumber data utama yang dipakai UI:
- data/processed/harga_pangan_master.parquet
- reports/figures/*.png (asset insight EDA)
- output model backend: prediksi 7/14/30 hari + anomaly score

Kolom utama yang tersedia di master:
- tanggal
- komoditas
- kota
- harga
- is_outlier
- is_pre_lebaran
- is_musim_panen
- is_el_nino
- gap_hari

Asumsi data penting untuk UI copy:
- Data coverage historis efektif dominan ada di 2024 (2022-2023 kosong pada sumber tertentu).
- UI harus menampilkan data freshness dari tanggal maksimum pada data aktif.
- Jika data di luar rentang tidak tersedia, UI menampilkan state "Data tidak cukup" alih-alih chart kosong.

## 3. Arsitektur Frontend dan Navigasi

Stack:
- Next.js 14 App Router
- TypeScript
- Tailwind CSS
- shadcn/ui
- Zustand (global filter state)
- Recharts + D3 (heatmap)
- Azure Maps SDK (react-azure-maps)
- Azure Functions (Python) untuk API
- Public demo (tanpa auth)

Navigasi halaman (top-level):
- /overview
- /eksplorasi
- /prediksi

Default entry:
- route / mengarah ke /overview

Global state (Zustand) minimal:
- selectedKomoditas: string[]
- selectedKota: string[]
- selectedDateRange: {start: Date, end: Date}
- selectedQuickRange: "7H" | "30H" | "3B" | "6B" | "1T" | "CUSTOM"
- mapMode: "AKTUAL" | "ANOMALI"
- alertSeverityFilter: "ALL" | "HIGH" | "MEDIUM" | "LOW"
- compareViewMode: "HEATMAP" | "GROUPED_BAR"
- decompositionMode: "AKTUAL" | "TREND" | "SEASONAL" | "RESIDUAL"

## 4. Standar UI Global

Layout baseline desktop:
- Max content width: 1440 px
- Grid: 12 kolom
- Horizontal padding: 24 px
- Vertical section gap: 16 px
- Card radius: 12 px
- Header height: 64 px

Breakpoints:
- Desktop: >= 1280 px
- Tablet: 768-1279 px
- Mobile: < 768 px

Warna semantic status:
- Normal: green
- Waspada: yellow
- Kritis: red
- Info: blue

Format angka:
- Harga: Rp dengan thousand separator (contoh Rp 14.250)
- Persentase: 1 desimal jika perlu (contoh +2.3%)
- Tanggal: DD MMM YYYY (contoh 20 Apr 2026)

Global UI states per blok data:
- Loading: skeleton card/chart/map
- Empty: message + alasan + CTA reset filter
- Error: message singkat + retry button

Aturan copy untuk transparansi data:
- Selalu tampilkan "Data: Kemendag" dan "Update: [tanggal terakhir]".
- Jika data range lebih sempit dari filter, tampilkan badge "Rentang data terbatas".

## 5. Halaman 1 - Overview and Alert Dashboard

### 5.1 Tujuan Halaman

Memberikan "single-screen command center" untuk status nasional: metrik kunci, tren harga+prediksi, alert aktif, dan peta persebaran.

### 5.2 Spesifikasi Layout

Urutan vertikal:
1. Header (64 px)
2. Alert banner conditional (48-56 px)
3. Metric cards row (4 kolom)
4. Main row: chart kiri 60% + alert panel kanan 40%
5. Bottom row: map full width

Alokasi grid desktop (12 kolom):
- Header: 12/12
- Alert banner: 12/12 (conditional)
- Metric cards: 4 kartu, masing-masing 3/12
- Main chart: 7/12
- Alert panel: 5/12
- Map: 12/12

### 5.3 Header

Elemen kiri:
- Logo/wordmark: "PanganWatch ID"
- Tagline: "Sistem Prediksi Stabilisasi Harga Pangan"

Elemen kanan:
- Badge: "Data: Kemendag"
- Badge: "Update: [tanggal terakhir]"
- Tombol: "Refresh"

Interaksi:
- Refresh trigger fetch ulang semua widget halaman.
- Selama refresh, tombol disabled + spinner kecil.

### 5.4 Alert Banner (Conditional)

Trigger tampil:
- Muncul jika jumlah alert severity HIGH + MEDIUM > 0.

Spesifikasi visual:
- Background merah muda
- Border merah
- Copy: "[!] 3 komoditas terdeteksi anomali harga - klik untuk detail"
- Dismissible dengan tombol X

Perilaku:
- Klik body banner scroll ke panel Alert Aktif.
- Dismiss hanya untuk sesi aktif browser (local state), tidak mematikan alert data.

### 5.5 Metric Cards (4 cards)

Card 1 - Komoditas paling mahal hari ini:
- Value: nama komoditas + rata-rata harga nasional hari ini
- Sub-label: "vs kemarin: +2.3%"
- Rule warna sub-label: merah jika naik, hijau jika turun
- Rumus: argmax(mean(harga by komoditas, tanggal=today, exclude outlier severe))

Card 2 - Kota dengan harga tertinggi (beras):
- Value: nama kota + harga beras
- Sub-label: "X% di atas rata-rata nasional"
- Rumus: max(harga beras per kota hari ini)

Card 3 - Anomali terdeteksi:
- Value: jumlah komoditas flagged anomali hari ini
- Sub-label: "dari X komoditas dipantau"
- Rumus: count distinct komoditas dengan anomaly_score >= threshold

Card 4 - Prediksi risiko 7 hari ke depan:
- Value: badge TINGGI / SEDANG / RENDAH
- Sub-label: "berdasarkan model LSTM + Prophet"
- Rule warna badge: red/yellow/green

### 5.6 Chart Utama (Kiri 60%)

Jenis chart:
- Time-series multi-line

Default selector:
- Komoditas default: Beras Medium + Cabai Merah + Bawang Merah
- Kota default: Nasional (rata-rata)
- Range default: 30H

Kontrol:
- Komoditas selector: multi-select dropdown (opsi checkbox)
- Kota selector: single-select dropdown
- Range quick button: 7H, 30H, 3B, 6B, 1T, Custom

Fitur visual wajib:
- Garis aktual: solid
- Garis prediksi: dashed dan warna lebih terang
- Confidence interval: shaded area untuk prediksi
- Event marker vertikal:
  - Lebaran: orange
  - El Nino: gray
- Hover tooltip menampilkan:
  - tanggal
  - harga aktual
  - harga prediksi
  - anomaly flag
- Zona background threshold:
  - hijau: normal
  - kuning: waspada
  - merah: kritis
- Threshold per komoditas diambil dari API konfigurasi backend

### 5.7 Alert Panel (Kanan 40%)

Header panel:
- Judul: "Alert Aktif"
- Badge count
- Sort control: severity, komoditas, kota
- Filter severity dropdown

Isi setiap alert card:
- Ikon severity (red/yellow/green)
- Komoditas + kota
- Copy: "Harga: Rp X.XXX - X% di atas normal"
- Copy: "Anomaly score: 0.87 (Azure Anomaly Detector)"
- Rekomendasi singkat (contoh: "Pertimbangkan operasi pasar")
- Tombol: "Lihat detail"

Interaksi:
- Klik Lihat detail membuka halaman /prediksi dengan filter komoditas+kota terset otomatis.

### 5.8 Peta Sebaran Harga (Bottom Full Width)

Teknologi:
- Azure Maps

Kontrol di atas peta:
- Selector komoditas
- Toggle mode:
  - Harga Aktual
  - Anomali Score

Aturan marker:
- Warna marker:
  - green/yellow/red berdasarkan deviasi terhadap rata-rata nasional komoditas terpilih
- Ukuran marker (opsional): proporsional populasi kota
- Fallback jika populasi tidak ada: ukuran seragam

Tooltip hover marker:
- Nama kota
- Harga hari ini
- Deviasi vs rata-rata nasional
- Anomaly score (jika mode anomali)

### 5.9 ASCII Wireframe - Halaman 1

```text
+-------------------------------------------------------------------------------------------------------------------+
| PanganWatch ID | Sistem Prediksi Stabilisasi Harga Pangan            [Data: Kemendag] [Update: 20 Apr 2026] [R] |
+-------------------------------------------------------------------------------------------------------------------+
| [!] 3 komoditas terdeteksi anomali harga - klik untuk detail                                               [X]  |
+-------------------------------------------------------------------------------------------------------------------+
| [Card 1: Komoditas Termahal] | [Card 2: Kota Tertinggi Beras] | [Card 3: Anomali] | [Card 4: Risiko 7 Hari]    |
+-------------------------------------------------------------------------------------------------------------------+
| Komoditas [multi]   Kota [Nasional]   Range [7H][30H][3B][6B][1T][Custom] | Alert Aktif [3]  Sort [v] Filter[v] |
|                                                                                   |                                 |
|  Time-series aktual (solid) + prediksi (dashed) + CI shaded                      | [RED] Beras - Kota A          |
|  |Lebaran| |El Nino| markers                                                      | Harga Rp 15.400 (+18%)        |
|  Tooltip: tanggal, aktual, prediksi, anomaly flag                                 | Anomaly score 0.87            |
|  Zona: green/yellow/red berdasarkan threshold komoditas                           | Rekomendasi: Operasi pasar    |
|                                                                                   | [Lihat detail]                |
|                                                                                   | ----------------------------- |
|                                                                                   | [YEL] Cabai - Kota B ...      |
+-------------------------------------------------------------------------------------------------------------------+
| Komoditas [Beras Medium v]    Mode [Harga Aktual | Anomali Score]                                                    |
|                                                                                                                       |
|                                           AZURE MAPS (marker per kota)                                               |
|                                                                                                                       |
+-------------------------------------------------------------------------------------------------------------------+
```

## 6. Halaman 2 - Eksplorasi and Analisis Tren

### 6.1 Tujuan Halaman

Menyediakan eksplorasi mendalam untuk pola temporal, seasonality, dan perbandingan antar kota yang dapat dijelaskan ke juri kebijakan.

### 6.2 Spesifikasi Layout

Urutan vertikal:
1. Sticky filter bar full width
2. Dua chart besar side-by-side
3. Tiga insight cards di bawah

Grid desktop:
- Filter bar: 12/12
- Chart A (kiri): 6/12
- Chart B (kanan): 6/12
- Insight cards: 3 kartu, masing-masing 4/12

### 6.3 Sticky Filter Bar

Kontrol:
- Komoditas: multi-select (semua komoditas)
- Kota: multi-select + search input
- Periode: date range picker
- Tombol: Terapkan Filter
- Tombol: Reset

Perilaku:
- Sticky saat scroll.
- Saat Terapkan, kedua chart dan insight card ikut refresh.
- Reset mengembalikan default:
  - komoditas: Beras Medium
  - kota: Nasional
  - periode: 12 bulan terakhir data tersedia

### 6.4 Chart A - Tren Historis dan Dekomposisi Musiman

Mode toggle:
- Harga Aktual
- Trend
- Seasonal
- Residual

Aturan mode Seasonal:
- Menampilkan bar chart harga per bulan
- Overlay 3 tahun (jika data tersedia)
- Jika tahun tidak lengkap, tampilkan catatan "Data tahun X tidak lengkap"

Anotasi otomatis:
- Label titik puncak harga tertinggi + tanggal

Sumber data:
- backend melakukan dekomposisi time-series
- UI hanya menampilkan output seri sesuai mode

### 6.5 Chart B - Perbandingan Antar Kota

View toggle:
- Heatmap (default):
  - baris = kota
  - kolom = bulan
  - warna = harga
- Grouped bar chart:
  - kategori = kota
  - group = bulan atau komoditas aktif

Interaksi:
- Hover cell/bar menampilkan nilai harga, rank kota, dan deviasi terhadap nasional
- Klik satu kota mem-pin kota tersebut di kedua chart

### 6.6 Insight Cards Bottom (3 cards)

Card 1 - Temuan utama dari EDA:
- Isi text dinamis dari hasil insight extraction backend.
- Prioritaskan 2-3 poin ringkas (max 280 karakter).

Card 2 - Pola Lebaran:
- Deskripsi + mini chart
- Default copy dari insight saat ini:
  - "Perubahan rata-rata Beras Medium dari H-30 ke Hari H Lebaran: +0.27%."
- Mini chart source: reports/figures/02_pola_lebaran.png

Card 3 - Dampak El Nino:
- Deskripsi + angka konkret
- Default copy dari insight saat ini:
  - "Proxy 2024: rata-rata saat El Nino Rp 14.328 vs pasca El Nino Rp 14.259 (0.48%)."
- Mini chart source: reports/figures/06_dampak_el_nino.png

### 6.7 ASCII Wireframe - Halaman 2

```text
+-------------------------------------------------------------------------------------------------------------------+
| Komoditas [multi]  Kota [multi+search]  Periode [date range]                          [Terapkan] [Reset] (sticky) |
+-------------------------------------------------------------------------------------------------------------------+
| Chart A: Tren Historis dan Dekomposisi                         | Chart B: Perbandingan Antar Kota                 |
| Toggle: [Aktual][Trend][Seasonal][Residual]                    | Toggle: [Heatmap][Grouped Bar]                  |
|                                                                 |                                                  |
|  (line/bar sesuai mode + anotasi puncak harga)                 |  (heatmap rows=kota, cols=bulan)                |
|                                                                 |  atau grouped bar per kota                      |
+-------------------------------------------------------------------------------------------------------------------+
| [Insight 1: Temuan EDA]             | [Insight 2: Pola Lebaran + mini chart] | [Insight 3: Dampak El Nino]   |
| ringkasan naratif actionable        | +0.27% H-30 ke Hari H                   | 0.48% proxy gap               |
+-------------------------------------------------------------------------------------------------------------------+
```

## 7. Halaman 3 - Prediksi and Rekomendasi Kebijakan

### 7.1 Tujuan Halaman

Menghubungkan output model dengan aksi kebijakan yang terukur, sehingga juri melihat keputusan berbasis data, bukan sekadar visual.

### 7.2 Spesifikasi Layout

Urutan vertikal:
1. Selector komoditas + kota
2. Prediksi chart utama
3. Skenario panel (3 skenario)
4. Rekomendasi kebijakan (3 action cards)

Grid desktop:
- Selector row: 12/12
- Prediksi chart: 12/12
- Skenario panel: 12/12 (3 kolom)
- Rekomendasi: 12/12 (3 kolom)

### 7.3 Selector Bar

Kontrol:
- Komoditas: single-select (default Beras Medium)
- Kota: single-select (default Nasional)

Perilaku:
- Mengubah selector otomatis refresh prediksi chart, skenario, dan policy cards.

### 7.4 Prediksi Chart

Visual wajib:
- Historis 90 hari terakhir + prediksi 30 hari ke depan
- Confidence interval 80% dan 95%
- Label segmen jelas: "Historis" dan "Prediksi"

Metadata model:
- Badge model: Prophet / LSTM / Ensemble
- Akurasi ditampilkan: RMSE dan MAPE
- Timestamp inferensi model (opsional tapi direkomendasikan)

Tooltip chart:
- tanggal
- nilai historis/prediksi
- interval bawah-atas 80% dan 95%
- anomaly score jika tersedia

### 7.5 Skenario Panel (3 skenario)

Skenario 1 - Normal:
- Kondisi tanpa event khusus
- Tampilkan prediksi harga baseline

Skenario 2 - Lebaran:
- Aktif jika dalam 30 hari ada event Lebaran
- Tampilkan prediksi harga dan delta % vs baseline

Skenario 3 - El Nino:
- Aktif jika flag kemarau panjang aktif
- Tampilkan prediksi harga dan delta % vs baseline

Format card skenario:
- Nama skenario
- Prediksi harga akhir horizon
- Persentase kenaikan/penurunan vs baseline
- Badge status: aktif/tidak aktif

### 7.6 Rekomendasi Kebijakan (3 action cards)

Card 1 - Operasi Pasar:
- Deskripsi: intervensi suplai cepat
- Trigger: harga > 15% di atas rata-rata 30 hari
- Status badge: AKTIF / WASPADA / AMAN

Card 2 - Percepatan Impor:
- Deskripsi: antisipasi lonjakan pasokan nasional
- Trigger: prediksi naik > 20% dalam 14 hari
- Status badge: AKTIF / WASPADA / AMAN

Card 3 - Subsidi Transportasi:
- Deskripsi: kurangi disparitas harga antar wilayah
- Trigger: disparitas kota tertinggi vs terendah > 40%
- Status badge: AKTIF / WASPADA / AMAN

Aturan status rekomendasi:
- AKTIF: threshold terlampaui
- WASPADA: mendekati threshold (>= 80% nilai trigger)
- AMAN: jauh di bawah threshold

### 7.7 ASCII Wireframe - Halaman 3

```text
+-------------------------------------------------------------------------------------------------------------------+
| Komoditas [Beras Medium v]                                           Kota [Nasional v]                            |
+-------------------------------------------------------------------------------------------------------------------+
| Prediksi Harga (90 hari historis + 30 hari prediksi)                                                             |
| Badge Model: [Ensemble]   RMSE: Rp 420   MAPE: 3.8%                                                              |
|                                                                                                                   |
|   Historis (solid)  Prediksi (dashed)  CI80 (light shade)  CI95 (lighter shade)                                  |
|                                                                                                                   |
+-------------------------------------------------------------------------------------------------------------------+
| Skenario Normal                       | Skenario Lebaran                      | Skenario El Nino                  |
| Prediksi: Rp 15.200                   | Prediksi: Rp 16.100 (+5.9%)           | Prediksi: Rp 15.850 (+4.3%)      |
| Status: ACTIVE                        | Status: ACTIVE                         | Status: INACTIVE                 |
+-------------------------------------------------------------------------------------------------------------------+
| [Operasi Pasar]                       | [Percepatan Impor]                    | [Subsidi Transportasi]           |
| Trigger: >15% dari MA30               | Trigger: >20% /14 hari                | Trigger: disparitas >40%         |
| Status: WASPADA                       | Status: AKTIF                         | Status: AMAN                     |
+-------------------------------------------------------------------------------------------------------------------+
```

## 8. Integrasi Azure dan Kontrak API (Frontend-facing)

Tujuan section ini: memastikan kompleksitas teknikal terlihat di demo tanpa membuat UI membingungkan.

Endpoint minimum (Azure Functions):
- GET /api/overview
  - return: metric cards, last_update, risk_7d
- GET /api/alerts
  - params: severity, komoditas, kota
  - return: alert list + anomaly_score dari Azure Anomaly Detector
- GET /api/timeseries
  - params: komoditas[], kota, range
  - return: actual series, forecast series, ci80/95, event markers
- GET /api/map
  - params: komoditas, mode
  - return: city geolocation, harga relatif, anomaly score
- GET /api/exploration
  - params: komoditas[], kota[], start, end, mode
  - return: decomposition series + comparison matrix
- GET /api/prediction
  - params: komoditas, kota, horizon
  - return: forecast, model_name, rmse, mape, scenarios, policy_status

Frontend rules:
- Semua endpoint tampilkan `data_last_updated` untuk badge update.
- Semua endpoint support `trace_id` untuk debugging demo teknikal.
- Timeout UI request: 8 detik, lalu tampilkan retry state.

## 9. Alur Demo 3 Menit (Presenter Script)

Menit 0:00-1:00 (Overview):
- Tunjukkan 4 metric cards.
- Sorot alert aktif dan anomaly score dari Azure.
- Klik 1 alert untuk transisi ke detail prediksi.

Menit 1:00-2:00 (Eksplorasi):
- Tunjukkan toggle seasonal dan heatmap antar kota.
- Sorot 2 insight: pola Lebaran dan dampak El Nino.

Menit 2:00-3:00 (Prediksi + Kebijakan):
- Tunjukkan chart prediksi 30 hari dengan CI.
- Bandingkan 3 skenario.
- Tunjukkan status rekomendasi AKTIF/WASPADA/AMAN.

## 10. Daftar 10 Komponen React (Prioritas Implementasi)

1. AppHeaderBar
- Isi: logo, tagline, data source badge, update badge, refresh button
- Prioritas: fondasi navigasi dan trust signal data

2. GlobalAlertBanner
- Isi: summary alert, dismiss, deep-link ke panel alert
- Prioritas: status kritikal harus muncul paling awal

3. MetricCardsRow
- Isi: 4 KPI cards overview
- Prioritas: core storytelling untuk juri non-teknikal

4. MultiCommodityTrendChart
- Isi: chart aktual+prediksi+CI+event marker+threshold zone
- Prioritas: visual inti kompetensi model

5. ActiveAlertsPanel
- Isi: list alert card, sort, filter severity, action detail
- Prioritas: jembatan monitoring ke tindakan

6. PriceSpreadAzureMap
- Isi: map marker per kota, mode aktual/anomali, tooltip
- Prioritas: pembuktian skala spasial nasional

7. ExplorationStickyFilterBar
- Isi: komoditas multi, kota multi+search, date range, apply/reset
- Prioritas: kontrol eksplorasi lintas chart

8. DecompositionTrendPanel
- Isi: toggle aktual/trend/seasonal/residual + anotasi puncak
- Prioritas: explainability pola waktu

9. CityComparisonPanel
- Isi: heatmap <-> grouped bar toggle dan interaksi pin kota
- Prioritas: analisis disparitas antar wilayah

10. ForecastScenarioPolicyPanel
- Isi: prediksi chart metadata model + 3 skenario + 3 policy cards
- Prioritas: output final yang langsung actionable

## 11. Definition of Done untuk Wireframe Implementation

Checklist lulus implementasi:
- Tiga halaman selesai sesuai layout dan urutan section pada dokumen ini.
- Seluruh kontrol filter berfungsi dan sinkron via global state.
- Semua state loading/empty/error terlihat jelas (tidak ada area kosong tanpa pesan).
- Halaman Overview dapat dioperasikan end-to-end <= 3 menit tanpa hambatan.
- Integrasi Azure Maps, anomaly score, dan metadata model tampil pada UI.
- Rekomendasi kebijakan menampilkan trigger dan status secara deterministik.
