-- 8 analisis UAS Big Data: 311 San Francisco 2023–2025

-- A1 · Komposisi laporan per kelompok kategori (Deskriptif)
SELECT kelompok_kategori,
       COUNT(*) AS jumlah,
       ROUND(COUNT(*) * 100 / SUM(COUNT(*)) OVER (), 1) AS persen
FROM `belajar-bigquery-515007.sf311.analytics`
GROUP BY kelompok_kategori
ORDER BY jumlah DESC;

-- A2 · Tren bulanan jumlah laporan dan persentase tertunda (Deskriptif)
SELECT bulan_lapor,
       COUNT(*) AS jumlah,
       ROUND(AVG(lebih_lambat) * 100, 1) AS persen_tertunda
FROM `belajar-bigquery-515007.sf311.analytics`
GROUP BY bulan_lapor
ORDER BY bulan_lapor;

-- A3 · Median lama penyelesaian per kategori (Deskriptif)
SELECT category,
       COUNT(*) AS jumlah,
       ANY_VALUE(median_kategori) AS median_hari,
       ROUND(AVG(hari_selesai), 1) AS rata_hari
FROM `belajar-bigquery-515007.sf311.analytics`
GROUP BY category
HAVING jumlah >= 5000
ORDER BY median_hari DESC;

-- A4 · Distribusi saluran pelaporan per tahun (Deskriptif)
SELECT tahun, kelompok_saluran,
       COUNT(*) AS jumlah,
       ROUND(COUNT(*) * 100 / SUM(COUNT(*)) OVER (PARTITION BY tahun), 1) AS persen_dalam_tahun
FROM `belajar-bigquery-515007.sf311.analytics`
GROUP BY tahun, kelompok_saluran
ORDER BY tahun, jumlah DESC;

-- A5 · Wilayah dengan persentase tertunda tertinggi dan terendah (Diagnostik)
WITH w AS (
  SELECT neighborhood,
         COUNT(*) AS jumlah,
         ROUND(AVG(lebih_lambat) * 100, 1) AS persen_tertunda
  FROM `belajar-bigquery-515007.sf311.analytics`
  WHERE neighborhood != 'TIDAK DIKETAHUI'
  GROUP BY neighborhood
  HAVING jumlah >= 1000
)
(SELECT 'TERBURUK' AS kelompok, * FROM w ORDER BY persen_tertunda DESC LIMIT 5)
UNION ALL
(SELECT 'TERBAIK' AS kelompok, * FROM w ORDER BY persen_tertunda ASC LIMIT 5);

-- A6 · Saluran pelaporan vs persentase tertunda (Diagnostik)
SELECT source,
       COUNT(*) AS jumlah,
       ROUND(AVG(lebih_lambat) * 100, 1) AS persen_tertunda
FROM `belajar-bigquery-515007.sf311.analytics`
GROUP BY source
HAVING jumlah >= 1000
ORDER BY persen_tertunda DESC;

-- A7 · Hari laporan masuk vs persentase tertunda (Diagnostik)
SELECT no_hari, nama_hari, akhir_pekan,
       COUNT(*) AS jumlah,
       ROUND(AVG(lebih_lambat) * 100, 1) AS persen_tertunda
FROM `belajar-bigquery-515007.sf311.analytics`
GROUP BY no_hari, nama_hari, akhir_pekan
ORDER BY no_hari;

-- A8 · Peringkat dan perubahan tahunan keterlambatan per kelompok kategori (Lanjutan: window function RANK + LAG)
WITH t AS (
  SELECT kelompok_kategori, tahun,
         COUNT(*) AS jumlah,
         ROUND(AVG(lebih_lambat) * 100, 1) AS persen_tertunda
  FROM `belajar-bigquery-515007.sf311.analytics`
  GROUP BY kelompok_kategori, tahun
)
SELECT *,
       RANK() OVER (PARTITION BY tahun ORDER BY persen_tertunda DESC) AS peringkat,
       ROUND(persen_tertunda - LAG(persen_tertunda)
             OVER (PARTITION BY kelompok_kategori ORDER BY tahun), 1) AS perubahan_poin
FROM t
ORDER BY tahun DESC, peringkat;

