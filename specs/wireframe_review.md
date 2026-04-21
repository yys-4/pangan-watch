# Wireframe Review Sebelum Development

Dokumen ini mereview kesenjangan keputusan antara spesifikasi produk dan prototype wireframe saat ini.

Sumber review:
- specs/dashboard_wireframe_spec.md
- wireframe/dashboard_wireframe.html


════════════════════════════════════
BAGIAN 1 — OPEN QUESTIONS UNTUK TIM
════════════════════════════════════

Q1. THRESHOLD ALERT

> Pertanyaan: Bagaimana menentukan threshold "harga kritis" per komoditas agar severity HIGH/MEDIUM konsisten lintas kota?
> Konteks: Saat ini aturan threshold belum eksplisit di wireframe maupun kontrak API. Tanpa angka tetap, alert count bisa berubah-ubah dan membingungkan juri.
> Opsi A: Persentase di atas rata-rata 30 hari per komoditas-kota. Trade-off: responsif ke perubahan terbaru, tapi rawan false positive saat volatilitas jangka pendek tinggi.
> Opsi B: Persentase di atas rata-rata historis tahunan per komoditas-kota. Trade-off: lebih stabil, tapi rawan false negative saat lonjakan terjadi cepat menjelang event.
> Default jika tidak didiskusikan: Gunakan Opsi A untuk MVP demo dengan batas awal HIGH >= 20%, MEDIUM >= 10%, LOW < 10% di atas MA30.

Q2. GRANULARITAS PREDIKSI

> Pertanyaan: Apakah prediksi ditampilkan per kota atau hanya rata-rata nasional pada hari presentasi?
> Konteks: Granularitas mempengaruhi kompleksitas training/inference, jumlah endpoint, dan kecepatan halaman Prediksi.
> Opsi A: Prediksi nasional dulu. Trade-off: delivery lebih cepat dan stabil, tapi insight kebijakan wilayah menjadi terbatas.
> Opsi B: Prediksi per kota. Trade-off: lebih actionable, namun kompleksitas model naik linear dengan jumlah kota dan meningkatkan risiko latensi.
> Default jika tidak didiskusikan: Nasional sebagai default + top 8 kota prioritas sebagai pilot per kota.

Q3. UPDATE FREKUENSI

> Pertanyaan: Apakah data direfresh real-time (stream) atau batch harian terjadwal?
> Konteks: Pilihan ini berdampak langsung ke biaya Azure, arsitektur pipeline, dan SLA data freshness di header dashboard.
> Opsi A: Real-time via stream. Trade-off: impressif untuk juri teknikal, tapi biaya dan observability lebih kompleks.
> Opsi B: Batch harian (mis. 08.00 WIB). Trade-off: jauh lebih stabil dan murah untuk demo, tapi tidak real-time.
> Default jika tidak didiskusikan: Batch harian 08.00 WIB + manual refresh on-demand di UI.

Q4. SUMBER HARGA PREDIKSI

> Pertanyaan: Untuk demo, prediksi memakai Prophet saja atau sudah ensemble Prophet + LSTM?
> Konteks: Badge model sudah menyebut LSTM + Prophet, tapi fallback logic belum didefinisikan.
> Opsi A: Prophet-only dulu. Trade-off: implementasi cepat dan robust, tapi kompleksitas model terlihat lebih sederhana.
> Opsi B: Ensemble Prophet + LSTM. Trade-off: narasi teknikal lebih kuat, tapi tuning dan monitoring error lebih sulit.
> Default jika tidak didiskusikan: Gunakan Prophet sebagai produksi default, tampilkan Ensemble hanya jika metrik validasi minimal tercapai.

Q5. BAHASA INTERFACE

> Pertanyaan: Bahasa utama UI Indonesia, English, atau bilingual toggle?
> Konteks: Audiens campuran juri kebijakan lokal dan juri teknikal internasional membutuhkan keputusan copy final sekarang agar tidak rework komponen.
> Opsi A: Indonesia-first. Trade-off: sangat relevan untuk pejabat lokal, tetapi kurang optimal untuk audiens global.
> Opsi B: Bilingual toggle (ID/EN). Trade-off: lebih inklusif, namun menambah scope QA dan sinkronisasi istilah domain.
> Default jika tidak didiskusikan: Indonesia-first dengan 1 halaman ringkasan EN statis untuk juri internasional.

Q6. AKSES DATA HISTORIS DI DASHBOARD

> Pertanyaan: Apakah user dapat mengunduh data yang sedang ditampilkan menjadi CSV?
> Konteks: Fitur ini meningkatkan trust transparansi, tetapi perlu verifikasi lisensi redistribusi dan kontrol kolom sensitif.
> Opsi A: Aktifkan export CSV per widget. Trade-off: nilai tambah tinggi untuk juri, namun butuh endpoint tambahan dan guardrail format.
> Opsi B: Tidak ada export saat fase demo. Trade-off: scope lebih kecil, tapi mengurangi kredibilitas reproducibility.
> Default jika tidak didiskusikan: Export CSV hanya untuk data agregat visual (tanpa data mentah granular).

Q7. KOMODITAS SCOPE

> Pertanyaan: Scope demo menampilkan 9 komoditas penuh atau fokus 3 komoditas utama?
> Konteks: Scope berdampak ke kejernihan narasi demo 3 menit dan kompleksitas uji kualitas model.
> Opsi A: Fokus 3 komoditas (beras, cabai, bawang). Trade-off: demo lebih clean, namun coverage terlihat sempit.
> Opsi B: Tampilkan 9 komoditas penuh. Trade-off: coverage impresif, namun risiko UI padat dan load lebih berat.
> Default jika tidak didiskusikan: Fokus 3 komoditas di jalur demo utama, 9 komoditas tersedia di mode eksplorasi.

Q8. RULE TAMPIL ALERT BANNER

> Pertanyaan: Banner merah di overview muncul untuk HIGH saja atau HIGH + MEDIUM?
> Konteks: Spesifikasi menyebut anomali aktif secara umum, tetapi wireframe saat ini hanya merender HIGH.
> Opsi A: HIGH saja. Trade-off: noise rendah, tapi bisa melewatkan warning penting.
> Opsi B: HIGH + MEDIUM. Trade-off: lebih sensitif, tapi berisiko terlalu sering tampil.
> Default jika tidak didiskusikan: Banner tampil jika ada HIGH; jika tidak ada HIGH namun ada MEDIUM, banner kuning tipis di bawah header.

Q9. DEFINISI STATUS RISK 7 HARI

> Pertanyaan: Bagaimana rumus badge TINGGI/SEDANG/RENDAH di metric card ke-4?
> Konteks: Nilai status saat ini belum punya formula deterministik yang bisa diuji otomatis.
> Opsi A: Berbasis probabilitas exceedance threshold 7 hari (probability-based). Trade-off: ilmiah, tapi perlu output probabilistik dari model.
> Opsi B: Berbasis max prediksi vs baseline MA30 (rule-based). Trade-off: simpel dan cepat, tapi kurang kaya secara statistik.
> Default jika tidak didiskusikan: Rule-based untuk demo, migrasi ke probability-based setelah pipeline stabil.

Q10. DEFINISI ANOMALY SCORE KE SEVERITY

> Pertanyaan: Batas numeric anomalyScore untuk LOW/MEDIUM/HIGH berapa?
> Konteks: Panel alert sudah menampilkan skor, tapi belum ada mapping resmi sehingga bisa inkonsisten antar endpoint.
> Opsi A: Fixed threshold global (contoh 0.8/0.6). Trade-off: sederhana, tetapi tidak sensitif terhadap karakter tiap komoditas.
> Opsi B: Threshold dinamis per komoditas. Trade-off: lebih akurat, namun kompleks dan sulit dijelaskan cepat.
> Default jika tidak didiskusikan: Fixed threshold global HIGH >= 0.80, MEDIUM >= 0.60, LOW < 0.60.

Q11. PENANGANAN GAP DATA DAN NILAI NOL

> Pertanyaan: Apakah nilai 0 atau gap_hari tinggi diperlakukan sebagai missing, outlier, atau nilai valid?
> Konteks: Kualitas data historis tidak merata; keputusan ini mempengaruhi garis tren, metrik, dan alert false trigger.
> Opsi A: Imputasi untuk visualisasi (forward fill terbatas). Trade-off: chart lebih utuh, tapi berpotensi bias.
> Opsi B: Tampilkan gap apa adanya. Trade-off: jujur secara data, tapi visual bisa tampak rusak bagi juri.
> Default jika tidak didiskusikan: Tampilkan gap apa adanya + badge "Rentang data terbatas".

Q12. SCOPE FITUR DOWNLOAD DAN AUDITABILITY

> Pertanyaan: Apakah trace_id dan timestamp inferensi model perlu ditampilkan ke user di UI atau cukup di log backend?
> Konteks: Juri teknikal biasanya menilai observability; menampilkan trace_id di UI dapat memperkuat narasi reliability.
> Opsi A: Tampilkan trace_id ringkas di footer widget. Trade-off: transparansi tinggi, tapi UI sedikit lebih padat.
> Opsi B: Simpan di backend log saja. Trade-off: UI bersih, tapi sulit pembuktian live jika ada isu.
> Default jika tidak didiskusikan: Tampilkan trace_id hanya di halaman Prediksi pada mode "Tech Detail".


════════════════════════════════════
BAGIAN 2 — RISIKO TEKNIS
════════════════════════════════════

| Risiko | Dampak | Prob | Mitigasi |
|---|---|---|---|
| Azure Maps API key expired saat demo | Tinggi | Med | Siapkan fallback tabel kota + screenshot static map terakhir valid |
| Data Kemendag format berubah antar tahun | Tinggi | High | Tambahkan schema validator dan kontrak data test di pipeline ingest |
| Model LSTM overfit data training | Tinggi | Med | Jadikan Prophet baseline wajib, ensemble hanya jika lolos guardrail metrik |
| Azure Functions cold start > 5 detik | Sedang | Med | Keep-warm ping berkala, premium plan untuk endpoint kritikal, cache response populer |
| Missing data kota tertentu di peta | Rendah | High | Filter hanya kota dengan kelengkapan minimum + tampilkan notifikasi coverage |
| Ambiguitas threshold alert antar komoditas | Tinggi | High | Kunci threshold numerik per komoditas sebelum coding business rule |
| Latensi chart karena query berat multi-filter | Sedang | Med | Pre-aggregate data harian per komoditas-kota dan gunakan caching 5 menit |
| Perbedaan timezone (UTC vs WIB) memengaruhi tanggal update | Sedang | Med | Standarkan seluruh pipeline ke WIB dan tampilkan timezone di badge update |
| Data historis 2022-2023 tidak lengkap memicu misinterpretasi | Tinggi | High | Tambahkan disclaimer coverage dan fallback insight berbasis periode valid |
| Kontrak API belum final menyebabkan rework frontend | Tinggi | Med | Freeze OpenAPI minimal untuk endpoint overview, alerts, prediction sebelum sprint |


════════════════════════════════════
BAGIAN 3 — DEFINITION OF DONE WIREFRAME
════════════════════════════════════

Checklist persetujuan lintas tim sebelum coding dimulai:

[ ] Semua halaman bisa dinavigasi tanpa error JS
[ ] Data mock mencerminkan struktur data aktual (nama kolom sama persis)
[ ] Alert threshold sudah disepakati (angka konkret, bukan "sekitar X%")
[ ] Palet warna severity sudah final (tidak berubah lagi saat development)
[ ] Nama komponen React sudah ditentukan (hindari rename saat handoff)
[ ] Azure Maps integration point sudah ditandai di wireframe
[ ] Format API response dari Azure Functions sudah disepakati
[ ] Mobile breakpoint behavior sudah disepakati (collapse sidebar)
[ ] Loading state untuk setiap chart sudah ada di wireframe
[ ] Rule tampil alert banner (HIGH vs HIGH+MEDIUM) sudah diputuskan
[ ] Formula status risiko 7 hari (TINGGI/SEDANG/RENDAH) sudah terdokumentasi
[ ] Mapping anomaly score ke severity sudah final dan diuji di data sampel
[ ] Fallback behavior untuk data kosong/gap sudah disepakati per halaman


════════════════════════════════════
REKAP MEETING POINTS (MAX 15 MENIT)
════════════════════════════════════

Tujuan sync: finalisasi keputusan blocking agar development bisa start tanpa ambiguity.

Agenda 15 menit:
- Menit 0-4: Putuskan Q1 (threshold alert per komoditas + severity cutoff numerik)
- Menit 4-8: Putuskan Q3 (real-time vs batch harian + SLA update di header)
- Menit 8-10: Putuskan Q2 (granularitas prediksi nasional vs per kota)
- Menit 10-12: Putuskan Q4 (Prophet-only vs ensemble di hari presentasi)
- Menit 12-15: Konfirmasi default untuk Q5-Q7 dan assign owner implementasi

Output meeting yang wajib keluar:
- Satu tabel keputusan final: issue, decision, owner, due date
- Satu dokumen kontrak angka: threshold alert, mapping severity, SLA refresh
- Keputusan scope demo final: 3 komoditas jalur utama vs 9 komoditas eksplorasi
