# Bab 3.1: unggah tiga CSV ke BigQuery (lapisan raw)
# Prasyarat: pip install google-cloud-bigquery; gcloud auth application-default login
# Letakkan flights.csv, airlines.csv, airports.csv di folder yang sama saat menjalankan.
from google.cloud import bigquery

PROJECT = "uasbigdata1"
DATASET = "flight_analytics"
client = bigquery.Client(project=PROJECT)
client.create_dataset(DATASET, exists_ok=True)

# urutan kolom harus sama dengan header flights.csv (cek: head -1 flights.csv)
FLIGHT_COLS = [
    "YEAR", "MONTH", "DAY", "DAY_OF_WEEK", "AIRLINE", "FLIGHT_NUMBER", "TAIL_NUMBER",
    "ORIGIN_AIRPORT", "DESTINATION_AIRPORT", "SCHEDULED_DEPARTURE", "DEPARTURE_TIME",
    "DEPARTURE_DELAY", "TAXI_OUT", "WHEELS_OFF", "SCHEDULED_TIME", "ELAPSED_TIME",
    "AIR_TIME", "DISTANCE", "WHEELS_ON", "TAXI_IN", "SCHEDULED_ARRIVAL", "ARRIVAL_TIME",
    "ARRIVAL_DELAY", "DIVERTED", "CANCELLED", "CANCELLATION_REASON", "AIR_SYSTEM_DELAY",
    "SECURITY_DELAY", "AIRLINE_DELAY", "LATE_AIRCRAFT_DELAY", "WEATHER_DELAY",
]
STR_COLS = {"AIRLINE", "TAIL_NUMBER", "ORIGIN_AIRPORT", "DESTINATION_AIRPORT", "CANCELLATION_REASON"}
flight_schema = [
    bigquery.SchemaField(c, "STRING" if c in STR_COLS else "FLOAT64") for c in FLIGHT_COLS
]

def load_csv(path, table, schema):
    cfg = bigquery.LoadJobConfig(
        source_format=bigquery.SourceFormat.CSV,
        skip_leading_rows=1,
        schema=schema,
        write_disposition="WRITE_TRUNCATE",
    )
    with open(path, "rb") as f:
        job = client.load_table_from_file(f, f"{PROJECT}.{DATASET}.{table}", job_config=cfg)
    job.result()
    print(table, client.get_table(f"{PROJECT}.{DATASET}.{table}").num_rows, "baris")

load_csv("flights.csv", "raw_flights", flight_schema)
load_csv("airlines.csv", "raw_airlines", [
    bigquery.SchemaField("IATA_CODE", "STRING"), bigquery.SchemaField("AIRLINE", "STRING")])
load_csv("airports.csv", "raw_airports", [
    bigquery.SchemaField("IATA_CODE", "STRING"), bigquery.SchemaField("AIRPORT", "STRING"),
    bigquery.SchemaField("CITY", "STRING"), bigquery.SchemaField("STATE", "STRING"),
    bigquery.SchemaField("COUNTRY", "STRING"), bigquery.SchemaField("LATITUDE", "FLOAT64"),
    bigquery.SchemaField("LONGITUDE", "FLOAT64")])
