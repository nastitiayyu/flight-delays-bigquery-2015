-- Bab 6.2: tabel analitik untuk dashboard dan model
-- Jalankan setelah 03_clean_flights.sql
CREATE OR REPLACE TABLE `uasbigdata1.flight_analytics.agg_time` AS
SELECT
  month, dow, sched_hour,
  COUNT(*) AS penerbangan,
  COUNTIF(cancelled) AS dibatalkan,
  COUNTIF(is_delayed IS NOT NULL) AS beroperasi,
  COUNTIF(is_delayed) AS terlambat,
  SUM(arrival_delay) AS total_menit_delay
FROM `uasbigdata1.flight_analytics.clean_flights`
GROUP BY month, dow, sched_hour;

CREATE OR REPLACE TABLE `uasbigdata1.flight_analytics.agg_cause` AS
SELECT
  month,
  CASE
    WHEN month IN (12, 1, 2) THEN 'dingin'
    WHEN month IN (3, 4, 5) THEN 'semi'
    WHEN month IN (6, 7, 8) THEN 'panas'
    ELSE 'gugur'
  END AS musim,
  airline,
  COUNT(*) AS penerbangan,
  COUNTIF(is_delayed) AS terlambat,
  COUNTIF(cancelled) AS dibatalkan,
  COUNTIF(is_delayed IS NOT NULL) AS beroperasi, COUNTIF(cancelled AND cancel_reason = 'B') AS batal_cuaca,
  SUM(air_system_delay) AS menit_sistem_udara,
  SUM(security_delay) AS menit_keamanan,
  SUM(airline_delay) AS menit_maskapai,
  SUM(late_aircraft_delay) AS menit_pesawat_telat,
  SUM(weather_delay) AS menit_cuaca
FROM `uasbigdata1.flight_analytics.clean_flights`
GROUP BY month, musim, airline;

CREATE OR REPLACE TABLE `uasbigdata1.flight_analytics.agg_airport` AS
SELECT
  c.origin_airport,
  a.AIRPORT AS nama_bandara, a.CITY AS kota, a.STATE AS negara_bagian,
  a.LATITUDE AS lat, a.LONGITUDE AS lng,
  COUNT(*) AS penerbangan,
  COUNTIF(c.is_delayed) AS terlambat,
  COUNTIF(c.cancelled) AS dibatalkan
FROM `uasbigdata1.flight_analytics.clean_flights` c
JOIN `uasbigdata1.flight_analytics.raw_airports` a ON c.origin_airport = a.IATA_CODE
WHERE c.origin_is_iata
GROUP BY c.origin_airport, nama_bandara, kota, negara_bagian, lat, lng;

CREATE OR REPLACE TABLE `uasbigdata1.flight_analytics.features_delay` AS
SELECT
  flight_date,
  sched_hour, dow, month,
  CASE
    WHEN month IN (12, 1, 2) THEN 'dingin'
    WHEN month IN (3, 4, 5) THEN 'semi'
    WHEN month IN (6, 7, 8) THEN 'panas'
    ELSE 'gugur'
  END AS musim,
  flight_number, airline, origin_airport, dest_airport, distance,
  is_delayed
FROM `uasbigdata1.flight_analytics.clean_flights`
WHERE is_delayed IS NOT NULL;

CREATE OR REPLACE TABLE `uasbigdata1.flight_analytics.agg_airline` AS
SELECT l.AIRLINE AS maskapai, a.month, a.musim,
  SUM(a.penerbangan) AS penerbangan, SUM(a.terlambat) AS terlambat,
  SUM(a.beroperasi) AS beroperasi, SUM(a.dibatalkan) AS dibatalkan
FROM `uasbigdata1.flight_analytics.agg_cause` a
JOIN `uasbigdata1.flight_analytics.raw_airlines` l ON a.airline = l.IATA_CODE
GROUP BY maskapai, month, musim;

CREATE OR REPLACE TABLE `uasbigdata1.flight_analytics.agg_cause_long` AS
SELECT musim, 'Sistem udara' AS penyebab, SUM(menit_sistem_udara) AS menit FROM `uasbigdata1.flight_analytics.agg_cause` GROUP BY musim
UNION ALL
SELECT musim, 'Keamanan', SUM(menit_keamanan) FROM `uasbigdata1.flight_analytics.agg_cause` GROUP BY musim
UNION ALL
SELECT musim, 'Maskapai', SUM(menit_maskapai) FROM `uasbigdata1.flight_analytics.agg_cause` GROUP BY musim
UNION ALL
SELECT musim, 'Pesawat terlambat', SUM(menit_pesawat_telat) FROM `uasbigdata1.flight_analytics.agg_cause` GROUP BY musim
UNION ALL
SELECT musim, 'Cuaca', SUM(menit_cuaca) FROM `uasbigdata1.flight_analytics.agg_cause` GROUP BY musim;
