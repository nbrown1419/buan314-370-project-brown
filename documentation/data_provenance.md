# Data Provenance

_Written by `scripts/01_download_data.R`. Do not edit by hand; rerun the script._

## Sources

| Item | Detail | Address | Date accessed |
|---|---|---|---|
| Dataset | Bulk Health Inspections Data (Food Inspections) | | |
| Publisher | Environmental Health division, Minneapolis Health Department | | |
| Landing page | Publisher's page for the bulk data | https://www.minneapolismn.gov/business-services/business-assistance/run/food-safety/health-inspection-reports/bulk/ | 2026-12-02 21:30:16 CST |
| Open data page | Table the landing page links to | https://opendata.minneapolismn.gov/datasets/food-inspections/explore | 2026-12-02 21:30:16 CST |
| Data file | `Food_Inspections.csv` | https://opendata.minneapolismn.gov/api/download/v1/items/4eea8bf452e34f8c9d9ac07c54c0b4ab/csv?layers=0 | 2026-12-02 21:30:16 CST |
| Data dictionary | `Bulk-data-field-descriptions.pdf` ("Bulk data field descriptions") | https://www.minneapolismn.gov/media/-www-content-assets/documents/Bulk-data-field-descriptions.pdf | 2026-12-02 21:30:17 CST |

## Files in `data/raw/`

| File | Downloaded (date and time) | Size (bytes) | SHA-256 checksum | This run |
|---|---|---|---|---|
| `Food_Inspections.csv` | 2026-12-02 21:30:16 CST | 29,634,986 | `12dad09203ffafe9bb472b23c40a561b214ec880dc420e1bba512081490a8200` | kept (checksum matches) |
| `Bulk-data-field-descriptions.pdf` | 2026-12-02 21:30:17 CST | 209,570 | `ba3f34c04082c70be365233bb2a333cd3941ba82cdd0989c7665f1b3075edc01` | kept (checksum matches) |

## Shape of the data file

| Item | Value | Where it comes from | Checked |
|---|---|---|---|
| Rows in `Food_Inspections.csv` (not counting the header) | 50,122 | `data/raw/Food_Inspections.csv` | 2026-12-02 21:34:21 CST |
| Columns in `Food_Inspections.csv` | 38 | `data/raw/Food_Inspections.csv` | 2026-12-02 21:34:21 CST |
| Record count reported by the publisher's data service | 50,122 | https://services.arcgis.com/afSMGVsC7QlRK1kZ/arcgis/rest/services/Food_Inspections/FeatureServer/0/query?where=1%3D1&returnCountOnly=true&f=json | 2026-12-02 21:34:21 CST |

## Manual steps

None. Both files are downloaded by this script; the site needs no click-through or sign-in.
