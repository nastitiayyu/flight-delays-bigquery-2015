# Analisis Pola Keterlambatan Penerbangan Domestik AS 2015

Project UAS Analisis Big Data (Big Data L1, Teknik Informatika, Universitas Sriwijaya).
Penulis: Nastiti Ayu Lestari (NIM 09021282429072). Dosen pengampu: Mukhlis Febriady.

Analisis pola waktu, musim, dan faktor penyebab keterlambatan 5.819.079 penerbangan domestik
Amerika Serikat tahun 2015 memakai Python, Google BigQuery (termasuk BigQuery ML), dan Looker Studio.

## Dataset

[2015 Flight Delays and Cancellations](https://www.kaggle.com/datasets/usdot/flight-delays)
(U.S. Department of Transportation melalui Kaggle, lisensi CC0). Tiga berkas: `flights.csv`
(5.819.079 baris, 31 kolom), `airlines.csv` (14 baris), `airports.csv` (322 baris).
Data tidak disertakan di repository karena berukuran sekitar 578 MB. Unduh dari Kaggle:

```bash
kaggle datasets download -d usdot/flight-delays
```

## Struktur repository

| Berkas | Isi | Bab laporan |
| --- | --- | --- |
| `python/01_load_to_bigquery.py` | Unggah CSV ke BigQuery (lapisan raw) | 3.1 |
| `sql/02_data_quality_profile.sql` | Profil kualitas data awal | 5.1 |
| `sql/03_clean_flights.sql` | Pembersihan dan tabel `clean_flights` (klaster) | 5.2 |
| `sql/04_aggregate_tables.sql` | Tabel agregasi `agg_*` dan `features_delay` | 6.2 |
| `sql/05_analyses_A1_A8.sql` | Kueri analisis A1 sampai A8 | 7.2 |
| `sql/06_model_delay.sql` | Model regresi logistik (A9) dan tabel `metrik_model` | 7.3 |
| `dashboard/` | Tangkapan layar dan tautan dashboard | 8 |
| `docs/` | Laporan akhir | semua |

## Cara menjalankan ulang

1. Buat project Google Cloud dan aktifkan BigQuery. Ganti `uasbigdata1` di semua berkas dengan ID project kamu.
2. Install dependensi dan login: `pip install -r requirements.txt` lalu `gcloud auth application-default login`.
3. Unduh dataset dari Kaggle, ekstrak, lalu jalankan `python python/01_load_to_bigquery.py`.
4. Jalankan berkas SQL di BigQuery Console secara berurutan, dari `02` sampai `06`.
5. Di Looker Studio, buat laporan dengan sumber data tabel `agg_time`, `agg_cause_long`, `agg_airline`, `agg_airport`, dan `metrik_model`.

## Ringkasan temuan

- 18,6% penerbangan yang beroperasi terlambat sedikitnya 15 menit; 1,54% dibatalkan.
- Keterlambatan naik dari 7,3% (pukul 05) ke 26,3% (pukul 20), dan tertinggi pada Juni serta Februari.
- Pesawat yang datang terlambat adalah penyebab terbesar menit keterlambatan (36 sampai 42%). Cuaca hanya 4 sampai 6%, tetapi menyebabkan 69% pembatalan di musim dingin.
- Model regresi logistik berbasis jadwal mencapai AUC 0,644.

## Catatan

- Tidak ada kredensial di repository. Jangan meng-commit kunci service account.
- Akun BigQuery sandbox menghapus tabel dan partisi otomatis setelah 60 hari.
