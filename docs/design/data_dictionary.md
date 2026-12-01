# SmartHerd Data Dictionary (Phase IV)

* **Student Name:** Aphrodis Senga
* **Student ID:** 20251SEN137
* **Course:** INSY 8311 - Database Development with PL/SQL
* **Project:** SmartHerd
* **Database / PDB:** `I_20251SEN137_APHRODIS_HERD_DB`
* **Schema / Owner:** `APHRODIS_ADMIN`
* **Primary Data Tablespace:** `SMARTHERD_DATA`
* **Primary Index Tablespace:** `SMARTHERD_IDX`

---

## 1. `FARMS`

Stores core information about the farms registered in the SmartHerd system.

| Column Name | Data Type | Nullable | Default | Constraint / Key | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `farm_id` | `NUMBER(10)` | `NOT NULL` | Generated / Sequence | `PK` | Unique identifier for each farm |
| `farm_name` | `VARCHAR2(120)` | `NOT NULL` | — | `UQ` / `CK` | Name of the farm |
| `location` | `VARCHAR2(150)` | `NOT NULL` | — | — | Physical location or district of the farm |
| `owner_name` | `VARCHAR2(120)` | `NOT NULL` | — | — | Full name of the farm owner |
| `created_at` | `TIMESTAMP` | `NOT NULL` | `SYSTIMESTAMP` | — | Timestamp when the farm record was created |

---

## 2. `LIVESTOCK`

Stores individual animal records belonging to each registered farm.

| Column Name | Data Type | Nullable | Default | Constraint / Key | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `livestock_id` | `NUMBER(10)` | `NOT NULL` | Generated / Sequence | `PK` | Unique identifier for each animal |
| `farm_id` | `NUMBER(10)` | `NOT NULL` | — | `FK` -> `FARMS(farm_id)` (`NO ACTION`) | Foreign key referencing the farm where the animal is kept |
| `tag_code` | `VARCHAR2(40)` | `NOT NULL` | — | `UQ` | Unique ear tag or identification code assigned to the animal |
| `species` | `VARCHAR2(50)` | `NOT NULL` | — | — | Animal species (e.g., Cattle, Goat) |
| `breed` | `VARCHAR2(60)` | `NULL` | — | — | Specific breed of the animal (e.g., Friesian, Jersey) |
| `birth_date` | `DATE` | `NULL` | — | — | Date of birth of the animal |
| `gender` | `VARCHAR2(10)` | `NOT NULL` | — | `CK` (`M`, `F`) | Biological sex of the animal (`M` for Male, `F` for Female) |
| `health_status` | `VARCHAR2(30)` | `NOT NULL` | `'HEALTHY'` | `CK` | Current health condition of the animal (e.g., `HEALTHY`, `SICK`, `QUARANTINED`) |
| `registered_at` | `TIMESTAMP` | `NOT NULL` | `SYSTIMESTAMP` | — | Timestamp when the animal was registered in the system |

---

## 3. `VET_RECORDS`

Stores veterinary examination, diagnosis, and treatment logs for livestock.

| Column Name | Data Type | Nullable | Default | Constraint / Key | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `record_id` | `NUMBER(10)` | `NOT NULL` | Generated / Sequence | `PK` | Unique identifier for each veterinary record |
| `livestock_id` | `NUMBER(10)` | `NOT NULL` | — | `FK` -> `LIVESTOCK(livestock_id)` (`ON DELETE CASCADE`) | Foreign key referencing the examined or treated animal |
| `visit_date` | `DATE` | `NOT NULL` | `SYSDATE` | — | Date of the veterinary visit or examination |
| `diagnosis` | `VARCHAR2(250)` | `NOT NULL` | — | — | Medical findings or diagnosis made by the veterinarian |
| `treatment` | `VARCHAR2(250)` | `NULL` | — | — | Prescribed treatment, medication, or procedure |
| `vet_name` | `VARCHAR2(120)` | `NOT NULL` | — | — | Full name of the attending veterinarian |
| `next_checkup` | `DATE` | `NULL` | — | `CK` (`>= visit_date`) | Scheduled follow-up examination date |

---

## 4. `VACCINATIONS`

Tracks immunization schedules and vaccination history administered to livestock.

| Column Name | Data Type | Nullable | Default | Constraint / Key | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `vaccination_id` | `NUMBER(10)` | `NOT NULL` | Generated / Sequence | `PK` | Unique identifier for each vaccination event |
| `livestock_id` | `NUMBER(10)` | `NULL` | — | `FK` -> `LIVESTOCK(livestock_id)` (`ON DELETE SET NULL`) | Foreign key referencing the vaccinated animal (set to `NULL` if the animal record is deleted) |
| `vaccine_name` | `VARCHAR2(120)` | `NOT NULL` | — | — | Name of the vaccine administered |
| `dose_ml` | `NUMBER(8,2)` | `NOT NULL` | — | `CK` (`> 0`) | Dosage administered in milliliters (ml) |
| `date_given` | `DATE` | `NOT NULL` | `SYSDATE` | — | Date when the vaccine was administered |
| `next_due_date` | `DATE` | `NULL` | — | — | Scheduled date for the next booster or dose |
| `administered_by` | `VARCHAR2(120)` | `NOT NULL` | — | — | Name of the veterinarian or technician who administered the vaccine |

---

## 5. `MILK_PRODUCTION`

Records daily milk yield and quality metrics for dairy livestock.

| Column Name | Data Type | Nullable | Default | Constraint / Key | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `production_id` | `NUMBER(10)` | `NOT NULL` | Generated / Sequence | `PK` | Unique identifier for each daily milk production record |
| `livestock_id` | `NUMBER(10)` | `NOT NULL` | — | `FK` -> `LIVESTOCK(livestock_id)` (`NO ACTION`), `UQ` | Foreign key referencing the milked animal |
| `milking_date` | `DATE` | `NOT NULL` | `SYSDATE` | `UQ` | Date of milking (combined with `livestock_id` to prevent duplicate daily entries) |
| `morning_liters` | `NUMBER(8,2)` | `NOT NULL` | `0` | `CK` (`>= 0`) | Volume of milk collected during the morning session (in liters) |
| `evening_liters` | `NUMBER(8,2)` | `NOT NULL` | `0` | `CK` (`>= 0`) | Volume of milk collected during the evening session (in liters) |
| `quality_grade` | `VARCHAR2(10)` | `NOT NULL` | `'A'` | `CK` (`'A'`, `'B'`, `'C'`) | Quality classification grade of the collected milk |

---

## 6. `AUDIT_LOG`

Maintains an audit trail of key data modifications and status changes across the database.

| Column Name | Data Type | Nullable | Default | Constraint / Key | Description |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `audit_id` | `NUMBER(10)` | `NOT NULL` | Generated / Sequence | `PK` | Unique identifier for each audit log entry |
| `table_name` | `VARCHAR2(60)` | `NOT NULL` | — | — | Name of the database table where the change occurred |
| `record_id` | `NUMBER(10)` | `NOT NULL` | — | — | Primary key value of the modified record |
| `old_status` | `VARCHAR2(60)` | `NULL` | — | — | Previous status or value prior to modification |
| `new_status` | `VARCHAR2(60)` | `NULL` | — | — | Updated status or value after modification |
| `changed_by` | `VARCHAR2(100)` | `NOT NULL` | `USER` | — | Database user who performed the change |
| `changed_at` | `TIMESTAMP` | `NOT NULL` | `SYSTIMESTAMP` | — | Timestamp when the modification was recorded |