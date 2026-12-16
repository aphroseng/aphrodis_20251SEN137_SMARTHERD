# Phase V — PL/SQL Development Design Answers (SmartHerd)

- Project: SmartHerd — Modern Livestock Management & Veterinary Care System
- Course: INSY 8311 — Database Development with PL/SQL
- Author: Aphrodis Senga (20251SEN137)
- Group: Group I
- PDB / Schema: I_20251SEN137_APHRODIS_HERD_DB / APHRODIS_ADMIN

---

## 1. Business Problems Solved & Why Logic Lives in the Database

Each subprogram enforces critical livestock operations directly inside Oracle so that every client, script, or future web/mobile interface follows identical business rules:

- Functions:
  - fn_get_livestock_id (Lookup): Translates a human-readable tag_code (e.g., SH-BULK-0001) into its internal livestock_id primary key.
  - fn_total_milk_yield (Calculation): Computes total milk produced (morning_liters + evening_liters) for a given animal or farm over a date range.
  - fn_is_valid_dose (Validation): Verifies that a vaccine dose_ml falls within safe veterinary bounds before any insert or update occurs.
  - fn_farm_herd_count (Calculation/Lookup): Returns the active headcount of livestock on a farm to support stocking-density and feed planning.
- Procedures:
  - prc_record_milk: Validates milking dates and volumes, computes daily total liters (OUT), normalizes evening liters (IN OUT), assigns quality grade (A/B/C), and inserts into MILK_PRODUCTION.
  - prc_update_health_status: Updates LIVESTOCK.health_status and atomically writes the transition (old_status -> new_status) into AUDIT_LOG.
  - prc_record_vaccination: Validates animal existence and dosage via functions, records the immunization in VACCINATIONS, and returns the calculated next booster date (OUT).
  - prc_bulk_quarantine_audit: Uses an explicit cursor with BULK COLLECT and FORALL to scan QUARANTINED/SICK livestock and batch-insert compliance review entries into AUDIT_LOG.

Keeping this logic in the database eliminates duplicate validation across applications, guarantees atomic audit logging alongside status updates, and prevents corrupt records even when data is loaded via SQL scripts.

---

## 2. Surviving Future Column Data Type or Size Changes

All parameters, local variables, and record structures are anchored to database columns using %TYPE and %ROWTYPE rather than hardcoded scalar sizes:

- Example: p_tag_code IN livestock.tag_code%TYPE, v_livestock_id livestock.livestock_id%TYPE, and v_rec livestock%ROWTYPE.
- If LIVESTOCK.tag_code later expands from VARCHAR2(30) to VARCHAR2(60) or MILK_PRODUCTION.morning_liters changes precision, every PL/SQL subprogram automatically adapts upon recompilation without manual signature edits or ORA-06502 value/size truncation errors.

---

## 3. Avoiding Hardcoded Business Values That May Change

Operational thresholds that change over time are isolated from procedural logic:

- Package Specification Constants (pkg_smart_herd): Thresholds such as c_grade_a_min_liters CONSTANT NUMBER := 18, c_grade_b_min_liters CONSTANT NUMBER := 12, c_min_vaccine_dose_ml CONSTANT NUMBER := 0.5, c_max_vaccine_dose_ml CONSTANT NUMBER := 25, and c_default_booster_days CONSTANT PLS_INTEGER := 120 are declared once in the package specification.
- Parameter Defaults: Procedures accept optional parameters with defaults (e.g., p_booster_days IN PLS_INTEGER DEFAULT pkg_smart_herd.c_default_booster_days) so farm managers can override standard intervals without modifying source code.

---

## 4. Oracle Errors & User-Friendly Exception Translation

Every subprogram traps both predefined Oracle exceptions and user-defined business exceptions, translating technical codes into clear messages via RAISE_APPLICATION_ERROR(-20001 .. -20099, ...):

| Subprogram | Condition / Exception | Oracle / Custom Error | User-Friendly Message Returned |
| :--- | :--- | :--- | :--- |
| fn_get_livestock_id | Blank tag / Unknown tag (NO_DATA_FOUND) / Multiple rows (TOO_MANY_ROWS) | -20001 / -20002 / -20003 | Clear message stating tag cannot be empty or was not found |
| prc_record_milk | Negative liters / Future date / Duplicate animal+date (DUP_VAL_ON_INDEX) | -20010 / -20011 / -20012 | Explains invalid volume, future milking date, or duplicate daily entry |
| prc_update_health_status | Invalid status (CHECK violation ORA-02290) / Unknown animal (NO_DATA_FOUND) | -20020 / -20021 | Lists allowed statuses (HEALTHY, SICK, QUARANTINED) or missing animal |
| prc_record_vaccination | Dose outside safe range / Invalid FK (ORA-02291) | -20030 / -20031 | Explains valid dosage limits (0.5-25 ml) or missing parent livestock |
| All subprograms | Unexpected runtime failure (WHEN OTHERS) | -20099 | Identifies the subprogram name alongside SQLERRM for safe debugging |

---

## 5. Transaction Control (COMMIT Placement & SAVEPOINT)

- Caller-Controlled Commits: Core single-record procedures (prc_record_milk, prc_update_health_status, prc_record_vaccination) do not execute COMMIT internally. Leaving transaction boundaries to the calling block or application allows multiple related steps (e.g., recording a veterinary diagnosis, administering a vaccine, and updating health status to QUARANTINED) to succeed or fail as a single atomic unit of work.
- Savepoints & Batch Commits: Multi-step workflows and test scripts use SAVEPOINT before risky operations so partial failures can ROLLBACK TO <savepoint> without losing earlier valid work, while the standalone batch job prc_bulk_quarantine_audit commits only after all FORALL audit inserts succeed (rolling back completely on error).

---

## 6. Window-Function Insights & Business Decisions

1. Top-Producing Livestock Ranking (RANK() / DENSE_RANK()): Ranks female cattle by total milk output within each farm and breed, enabling farm managers to identify elite breeding stock and prioritize high-grade feed rations.
2. Day-over-Day Yield Comparison (LAG()): Compares each animal's current daily milk output against its previous milking session; an abrupt drop (>25%) flags early subclinical mastitis or nutritional stress for immediate veterinary inspection.
3. Cumulative Farm Production (SUM(...) OVER (PARTITION BY farm_id ORDER BY milking_date)): Tracks running milk totals per farm across the month, helping cooperative logistics teams schedule tanker pickups and forecast dairy revenue.
4. Next Scheduled Checkup Gap (LEAD()): Measures days between consecutive veterinary visits per animal to detect herds falling behind routine preventive care schedules.

---

## 7. Proving Zero Compilation Errors

After running every DDL/PL/SQL script in I_20251SEN137_APHRODIS_HERD_DB, compilation health is verified directly from the Oracle data dictionary:

SELECT object_name, object_type, status
  FROM user_objects
 WHERE object_type IN ('FUNCTION', 'PROCEDURE', 'PACKAGE', 'PACKAGE BODY')
 ORDER BY object_type, object_name;

SELECT name, type, line, position, text
  FROM user_errors
 ORDER BY name, sequence;

All objects must return STATUS = VALID and user_errors must return 0 rows (documented in screenshots/).

---

## 8. Naming Conventions & Why They Matter

| Object / Element | Prefix | Example |
| :--- | :--- | :--- |
| Procedure | prc_ | prc_record_milk |
| Function | fn_ | fn_get_livestock_id |
| Package | pkg_ | pkg_smart_herd |
| Explicit Cursor | cur_ | cur_quarantined_herd |
| Collection / Record Type | t_ | t_livestock_tab |
| User-Defined Exception | e_ | e_invalid_dose |
| Constant | c_ | c_grade_a_min_liters |
| Parameter (IN, OUT, IN OUT) | p_ | p_tag_code, p_total_liters |
| Local Variable | v_ | v_livestock_id |

Consistent prefixes prevent naming collisions between PL/SQL variables and table column names inside SQL WHERE clauses (avoiding silent self-comparison bugs), make parameter directions and data structures immediately readable, and simplify maintenance across the team.
