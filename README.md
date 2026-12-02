# Analisis Pola Penanganan dan Faktor Keterlambatan Laporan Warga Layanan 311 San Francisco 2023–2025

UAS Big Data (individu) · Jalur A: Python + Google BigQuery + Looker Studio
Muhammad Zahy Riza · Teknik Informatika, Universitas Sriwijaya

## Dataset
- Sumber: BigQuery Public Dataset `bigquery-public-data.san_francisco_311.311_service_requests` (DataSF, City and County of San Francisco)
- Tabel asli: 8.898.623 baris, 2,84 GB, diperbarui harian
- Cakupan analisis: laporan yang dibuat 1 Januari 2023 – 31 Desember 2025

## Alur pipeline
```
Tabel publik 311 (tidak diubah)
   │  SQL: filter periode 2023–2025 + 12 kolom relevan
   ▼
sf311.raw_2023_2025      ← lapisan Raw
   │  Python (Pandas, Colab): profiling, 9 aturan validasi, log cleaning, metrik kualitas
   ▼
sf311.clean              ← lapisan Clean
   │  SQL: JOIN sf311.ref_kategori, fitur turunan, window function median per kategori
   ▼
sf311.analytics          ← lapisan Analytics (cluster tanggal_lapor + category + source)
   │
   ├── 8 analisis SQL (A1–A8) + metrik performa
   └── Dashboard Looker Studio
```

## Isi repository
| Berkas | Isi |
|---|---|
| `uas_bigdata_sf311.ipynb` | Notebook Colab Tahap 2–7: identifikasi data, akuisisi, cleaning Pandas, tabel analitik, 8 analisis, metrik performa |
| `analisis_bigquery.sql` | Query A1–A8 untuk dijalankan langsung di konsol BigQuery |
| `hasil/` | Output notebook: data dictionary, log akuisisi, log cleaning, metrik kualitas, hasil analisis (CSV) |

## Cara menjalankan ulang
1. Buat project Google Cloud (BigQuery Sandbox cukup) dan dataset `sf311` dengan lokasi **US**.
2. Buka `uas_bigdata_sf311.ipynb` di Google Colab, ubah `PROJECT_ID` di sel Setup.
3. Runtime → Run all, lalu login dengan akun Google yang sama.
4. Semua hasil tersimpan di folder `hasil/` dan terunduh sebagai `hasil_uas.zip`.
5. Hubungkan Looker Studio (kini Data Studio) ke tabel `sf311.analytics` untuk dashboard.

## Dashboard
https://datastudio.google.com/reporting/690b595d-8fcd-44f6-8d23-f9cb8dfab744

7 visual (total laporan, persentase tertunda, tren bulanan, tabel wilayah, kelompok kategori, saluran, hari) dan 4 filter (rentang tanggal, kelompok kategori, saluran, wilayah).

## Catatan kualitas data
- Kolom waktu hanya berisi jam 1–12 (keterangan AM/PM hilang), sehingga durasi dihitung dalam **hari kalender**.
- Penulisan teks tidak seragam (contoh: `Produce Market` dan `PRODUCE MARKET`) diseragamkan dengan TRIM + UPPER.
- Beberapa kategori berganti nama di tengah periode (mis. `GRAFFITI` → `GRAFFITI PUBLIC` / `GRAFFITI PRIVATE`); digabung lewat tabel referensi `ref_kategori` untuk dashboard.

Repository ini tidak menyimpan kredensial. Autentikasi dilakukan lewat login Google di Colab.
