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
| Rows in `Food_Inspections.csv` (not counting the header) | 50,122 | `data/raw/Food_Inspections.csv` | 2026-12-02 21:39:07 CST |
| Columns in `Food_Inspections.csv` | 38 | `data/raw/Food_Inspections.csv` | 2026-12-02 21:39:07 CST |
| Record count reported by the publisher's data service | 50,122 | https://services.arcgis.com/afSMGVsC7QlRK1kZ/arcgis/rest/services/Food_Inspections/FeatureServer/0/query?where=1%3D1&returnCountOnly=true&f=json | 2026-12-02 21:39:07 CST |

## Files placed in `data/raw/` by hand

These are not downloaded by the script and are not on GitHub.

| File | Placed (date and time) | Size (bytes) | SHA-256 checksum | Rows | Columns | Origin |
|---|---|---|---|---|---|---|
| `Food_Inspections_2026-12-01_desktop.csv` | 2026-12-02 21:38:51 CST | 29,279,876 | `7dea3dd9d7996c5fcbe99f00252e392487ba6fc4ca762878ebab64b50e4ba0d0` | 50,122 | 38 | Earlier copy of `Food_Inspections.csv` the analyst saved on their computer (file dated 2026-12-01 21:41:24 CST); where and how it was downloaded was not recorded. |

## Manual steps

- The two downloaded files need no manual steps: the site needs no click-through or sign-in.
- `Food_Inspections_2026-12-01_desktop.csv`: Copied unchanged from the analyst's Desktop folder into `data/raw/`, renamed with its date so it does not replace the script's download, then made read-only.
