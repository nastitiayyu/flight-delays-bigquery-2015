-- Bab 7.3: model prediksi keterlambatan (A9) dan tabel metrik untuk dashboard
CREATE OR REPLACE MODEL `uasbigdata1.flight_analytics.delay_model`
OPTIONS (model_type = 'LOGISTIC_REG', input_label_cols = ['is_delayed'],
         auto_class_weights = TRUE) AS
SELECT
  CAST(sched_hour AS STRING) AS sched_hour,
  CAST(dow AS STRING) AS dow,
  CAST(month AS STRING) AS month,
  airline, origin_airport, dest_airport, distance,
  is_delayed
FROM `uasbigdata1.flight_analytics.features_delay`
WHERE MOD(ABS(FARM_FINGERPRINT(CONCAT(CAST(flight_date AS STRING), airline,
      CAST(flight_number AS STRING), origin_airport))), 10) = 0;

SELECT * FROM ML.EVALUATE(MODEL `uasbigdata1.flight_analytics.delay_model`);

-- bobot fitur (untuk melihat faktor yang berpengaruh)
SELECT * FROM ML.WEIGHTS(MODEL `uasbigdata1.flight_analytics.delay_model`);

-- Tabel metrik (V8). Jalankan setelah model selesai dilatih.
CREATE OR REPLACE TABLE `uasbigdata1.flight_analytics.metrik_model` AS
SELECT * FROM ML.EVALUATE(MODEL `uasbigdata1.flight_analytics.delay_model`);
