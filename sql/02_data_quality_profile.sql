-- Bab 5.1: profil kualitas awal
SELECT
  COUNT(*) AS total_baris,
  COUNTIF(CANCELLED = 1) AS dibatalkan,
  COUNTIF(DIVERTED = 1) AS dialihkan,
  COUNTIF(ARRIVAL_DELAY IS NULL AND CANCELLED = 0 AND DIVERTED = 0) AS arrival_delay_kosong_tak_wajar,
  COUNTIF(ARRIVAL_DELAY >= 15 AND AIR_SYSTEM_DELAY IS NULL) AS penyebab_kosong_saat_terlambat,
  COUNTIF(REGEXP_CONTAINS(ORIGIN_AIRPORT, r'^[0-9]+$')) AS bandara_asal_berupa_angka,
  COUNT(*) - COUNT(DISTINCT TO_JSON_STRING(STRUCT(YEAR, MONTH, DAY, AIRLINE, FLIGHT_NUMBER,
    ORIGIN_AIRPORT, SCHEDULED_DEPARTURE))) AS duplikat
FROM `uasbigdata1.flight_analytics.raw_flights`;
