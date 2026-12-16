@"
# Logical Normalization & Raw-to-3NF Mapping (UNF -> 1NF -> 2NF -> 3NF)

## 1. Step-by-Step Normalization

### UNF (Unnormalized Form)
Raw CSV records arrive as wide rows combining farm attributes, animal profile, daily milk yield, environment/feed metrics, and multiple vaccination indicator columns on a single row.
- **Sample Real Rows (from first 3 rows of raw CSV):** Paste the 3 sample lines printed by the Python snippet above here so your exact real values appear in UNF.

### 1NF (First Normal Form)
Each cell holds a single atomic value, repeating groups/multi-column vaccine flags are unpivoted into individual observation entries, and every row is uniquely identifiable.
- **Sample Real Rows (1NF atomic view):** Each cattle-date-vaccine observation is represented atomically (one atomic value per attribute, no multi-valued lists or unpivoted indicator bundles).
- **Dependency Removed (1 sentence):** We removed repeating/multi-column vaccine indicator groups by representing each cattle-vaccine-date observation with atomic attribute values.

### 2NF (Second Normal Form)
Tables are in 1NF and every non-key attribute depends on the **entire** primary key rather than only part of a composite key.
- **Sample Real Rows (2NF entities):**
  - ``FARM``: ``(Farm_ID, Region, Country, Climate_Zone, Management_System)``
  - ``CATTLE``: ``(Cattle_ID, Farm_ID, Breed, Age_Months, Weight_kg, Parity, Body_Condition_Score)``
  - ``DAILY_RECORD``: ``(Record_ID, Cattle_ID, Record_Date, Lactation_Stage, Days_in_Milk, Milking_Interval_hrs, Previous_Week_Avg_Yield, Milk_Yield_L)``
  - ``ENVIRONMENT_FEED_LOG``: ``(Env_Log_ID, Record_ID, Feed_Type, Feed_Quantity_kg, Feeding_Frequency, Water_Intake_L, Walking_Distance_km, Grazing_Duration_hrs, Rumination_Time_hrs, Resting_Hours, Ambient_Temperature_C, Humidity_percent, Season, Housing_Score)``
  - ``CATTLE_VACCINATION``: ``(Vaccination_ID, Cattle_ID, Vaccine_ID, Record_Date, Administered_Flag)``
- **Dependency Removed (1 sentence):** We removed partial dependencies by separating attributes that depend only on a part of the record grain (such as animal attributes vs. daily yield/environment logs vs. vaccination flags) into distinct entities.

### 3NF (Third Normal Form)
Tables are in 2NF and all non-key attributes depend **only** on the primary key, with no transitive dependencies between non-key attributes.
- **Sample Real Rows (3NF — 6 Entities):** ``FARM``, ``CATTLE``, ``DAILY_RECORD``, ``ENVIRONMENT_FEED_LOG``, ``VACCINE`` (master lookup for vaccine code and vaccine name), and ``CATTLE_VACCINATION`` (junction table linking ``CATTLE`` and ``VACCINE``).
- **Dependency Removed (1 sentence):** We removed transitive dependencies by isolating vaccine catalog attributes (``vaccine_code``, ``vaccine_name``) into ``VACCINE`` so non-key attributes depend solely on each entity's primary key.

## 2. Raw Field Mapping & Phase IV Cleaning Checklist (No Oracle Data Types/Sizes Here)

| Raw CSV Field | Target Table | Target Column (or Action) | Phase IV Type / Cleaning Conversion |
| :--- | :--- | :--- | :--- |
| ``Farm_ID`` | ``FARM`` | ``farm_id`` | Standardize string/identifier; trim whitespace |
| ``Region`` | ``FARM`` | ``region`` | Standardize text casing/spelling |
| ``Country`` | ``FARM`` | ``country`` | Standardize country code/label |
| ``Climate_Zone`` | ``FARM`` | ``climate_zone`` | Standardize climate zone label |
| ``Management_System`` | ``FARM`` | ``management_system`` | Standardize management system label |
| ``Cattle_ID`` | ``CATTLE`` | ``cattle_id`` | Standardize string/identifier; trim whitespace |
| ``Breed`` | ``CATTLE`` | ``breed`` | Standardize breed label |
| ``Age_Months`` | ``CATTLE`` | ``age_months`` | Convert text/float to integer count |
| ``Weight_kg`` | ``CATTLE`` | ``weight_kg`` | Convert text to decimal/numeric weight |
| ``Parity`` | ``CATTLE`` | ``parity`` | Convert text/float to integer count |
| ``Body_Condition_Score`` | ``CATTLE`` | ``body_condition_score`` | Convert text to decimal score |
| ``Date`` | ``DAILY_RECORD`` & ``CATTLE_VACCINATION`` | ``record_date`` | Parse string date to standard ``DATE`` |
| ``Lactation_Stage`` | ``DAILY_RECORD`` | ``lactation_stage`` | Standardize stage label |
| ``Days_in_Milk`` | ``DAILY_RECORD`` | ``days_in_milk`` | Convert text/float to integer days |
| ``Milking_Interval_hrs`` | ``DAILY_RECORD`` | ``milking_interval_hrs`` | Convert text to decimal/numeric hours |
| ``Previous_Week_Avg_Yield`` | ``DAILY_RECORD`` | ``previous_week_avg_yield`` | Convert text to decimal yield |
| ``Milk_Yield_L`` | ``DAILY_RECORD`` | ``milk_yield_l`` | Convert text to decimal yield |
| ``Feed_Type`` | ``ENVIRONMENT_FEED_LOG`` | ``feed_type`` | Standardize feed type label |
| ``Feed_Quantity_kg`` | ``ENVIRONMENT_FEED_LOG`` | ``feed_quantity_kg`` | Convert text to decimal quantity |
| ``Feeding_Frequency`` | ``ENVIRONMENT_FEED_LOG`` | ``feeding_frequency`` | Convert text/float to integer frequency |
| ``Water_Intake_L`` | ``ENVIRONMENT_FEED_LOG`` | ``water_intake_l`` | Convert text to decimal volume |
| ``Walking_Distance_km`` | ``ENVIRONMENT_FEED_LOG`` | ``walking_distance_km`` | Convert text to decimal distance |
| ``Grazing_Duration_hrs`` | ``ENVIRONMENT_FEED_LOG`` | ``grazing_duration_hrs`` | Convert text to decimal hours |
| ``Rumination_Time_hrs`` | ``ENVIRONMENT_FEED_LOG`` | ``rumination_time_hrs`` | Convert text to decimal hours |
| ``Resting_Hours`` | ``ENVIRONMENT_FEED_LOG`` | ``resting_hours`` | Convert text to decimal hours |
| ``Ambient_Temperature_C`` | ``ENVIRONMENT_FEED_LOG`` | ``ambient_temperature_c`` | Convert text to decimal temperature |
| ``Humidity_percent`` | ``ENVIRONMENT_FEED_LOG`` | ``humidity_percent`` | Convert text to decimal percentage |
| ``Season`` | ``ENVIRONMENT_FEED_LOG`` | ``season`` | Standardize season label |
| ``Housing_Score`` | ``ENVIRONMENT_FEED_LOG`` | ``housing_score`` | Convert text to decimal/numeric score |
| ``FMD_Vaccine`` .. ``Rabies_Vaccine`` (and any remaining vaccine columns) | ``VACCINE`` & ``CATTLE_VACCINATION`` | ``vaccine_code``, ``vaccine_name``, ``administered_flag`` | Unpivot wide vaccine indicator columns into ``VACCINE`` catalog rows and ``administered_flag`` (0/1) rows in ``CATTLE_VACCINATION`` |
"@ | Out-File -FilePath "docs\design\normalization.md" -Encoding utf8
