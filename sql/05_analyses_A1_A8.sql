-- Bab 7.2: kueri analisis A1 sampai A8
-- A1: tingkat keterlambatan per jam terjadwal
SELECT sched_hour,
  SAFE_DIVIDE(SUM(terlambat), SUM(beroperasi)) AS tingkat_terlambat,
  SAFE_DIVIDE(SUM(total_menit_delay), SUM(beroperasi)) AS rata_menit_delay
FROM `uasbigdata1.flight_analytics.agg_time`
GROUP BY sched_hour ORDER BY sched_hour;

-- A2: tingkat keterlambatan per hari dalam minggu
SELECT dow, SAFE_DIVIDE(SUM(terlambat), SUM(beroperasi)) AS tingkat_terlambat
FROM `uasbigdata1.flight_analytics.agg_time`
GROUP BY dow ORDER BY dow;

-- A3: tingkat keterlambatan per bulan
SELECT month, SAFE_DIVIDE(SUM(terlambat), SUM(beroperasi)) AS tingkat_terlambat
FROM `uasbigdata1.flight_analytics.agg_time`
GROUP BY month ORDER BY month;

-- A4: matriks hari x jam (untuk heatmap)
SELECT dow, sched_hour, SAFE_DIVIDE(SUM(terlambat), SUM(beroperasi)) AS tingkat_terlambat
FROM `uasbigdata1.flight_analytics.agg_time`
GROUP BY dow, sched_hour ORDER BY dow, sched_hour;

-- A5: komposisi menit keterlambatan per penyebab dan musim
WITH s AS (
  SELECT musim,
    SUM(menit_sistem_udara) AS sistem_udara, SUM(menit_keamanan) AS keamanan,
    SUM(menit_maskapai) AS maskapai, SUM(menit_pesawat_telat) AS pesawat_telat,
    SUM(menit_cuaca) AS cuaca
  FROM `uasbigdata1.flight_analytics.agg_cause`
  GROUP BY musim
)
SELECT musim,
  SAFE_DIVIDE(sistem_udara, sistem_udara + keamanan + maskapai + pesawat_telat + cuaca) AS porsi_sistem_udara,
  SAFE_DIVIDE(maskapai, sistem_udara + keamanan + maskapai + pesawat_telat + cuaca) AS porsi_maskapai,
  SAFE_DIVIDE(pesawat_telat, sistem_udara + keamanan + maskapai + pesawat_telat + cuaca) AS porsi_pesawat_telat,
  SAFE_DIVIDE(cuaca, sistem_udara + keamanan + maskapai + pesawat_telat + cuaca) AS porsi_cuaca
FROM s ORDER BY musim;

-- A6: pembatalan menurut alasan per musim
SELECT
  CASE WHEN month IN (12, 1, 2) THEN 'dingin' WHEN month IN (3, 4, 5) THEN 'semi'
       WHEN month IN (6, 7, 8) THEN 'panas' ELSE 'gugur' END AS musim,
  cancel_reason, COUNT(*) AS dibatalkan
FROM `uasbigdata1.flight_analytics.clean_flights`
WHERE cancelled
GROUP BY musim, cancel_reason ORDER BY musim, dibatalkan DESC;

-- A7: tingkat keterlambatan per maskapai
SELECT l.AIRLINE AS maskapai, SUM(a.penerbangan) AS penerbangan,
  SAFE_DIVIDE(SUM(a.terlambat), SUM(a.beroperasi)) AS tingkat_terlambat,
  SAFE_DIVIDE(SUM(a.dibatalkan), SUM(a.penerbangan)) AS tingkat_batal
FROM `uasbigdata1.flight_analytics.agg_cause` a
JOIN `uasbigdata1.flight_analytics.raw_airlines` l ON a.airline = l.IATA_CODE
GROUP BY maskapai ORDER BY tingkat_terlambat DESC;

-- A8: bandara asal dengan tingkat keterlambatan tertinggi (minimal 10.000 penerbangan)
SELECT origin_airport, nama_bandara, kota, penerbangan,
  SAFE_DIVIDE(terlambat, penerbangan - dibatalkan) AS tingkat_terlambat
FROM `uasbigdata1.flight_analytics.agg_airport`
WHERE penerbangan >= 10000
ORDER BY tingkat_terlambat DESC LIMIT 15;
