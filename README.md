@'
# 🐄 SmartHerd: Modern Livestock Management & Veterinary Care System

## Student & Project Information
- **Project Title:** SmartHerd: Modern Livestock Management & Veterinary Care System
- **Name:** Aphrodis Senga
- **Student ID:** 20251SEN137
- **Group:** [Specify your Group, e.g., Group I 
- **Course:** INSY 8311 & Database Development with PL/SQL
- **Instructor:** Eric Maniraguha
- **Institution:** Adventist University of Central Africa (AUCA)
- **Pluggable Database (PDB):**`I_20251SEN137_APHRODIS_HERD_DB
- **GitHub Account:** aphroseng

---

## 1. Problem Statement & Objectives

### Problem Statement
Livestock farmers often struggle with manual record-keeping of animal health, feeding schedules, milk production, and veterinary care. This lack of centralized tracking leads to undetected diseases, delayed treatments, inaccurate yield monitoring, and unlogged or unauthorized changes to operational records.

### Objectives
- **Main Objective:** To design and implement a robust Oracle relational database with PL/SQL automation and an interactive innovation layer to manage livestock herds, farm operations, and veterinary services efficiently.
- **Specific Objectives:**
  1. Build normalized relational database tables (3NF) to store data on farms, animals, staff, milk/health logs, and veterinary visits.
  2. Implement PL/SQL stored procedures, functions, and packages to automate data recording, validation, and herd analytics.
  3. Enforce strict business and security rules using database triggers, access controls, bind variables, and autonomous audit logging.

---

## 2. Data Source
- **Source / Dataset Link:** [Add raw dataset URL or source reference; raw files stored in `data/raw/`]
- **Licence:** [Specify dataset licence, e.g., Open / Academic / Synthetic Farm Dataset]
- **Size:** [Specify dataset size, e.g., record count and file size in MB/KB]
- **Dataset Documentation:** See [Dataset Card](data/dataset_card.md) (`data/dataset_card.md`).

---

## 3. Business Process & Database Design

### Phase I — Business Process Modeling
- **Selected Business Process:** Livestock Record-Keeping and Health Management.
- **Process Purpose & Objectives:** Track animal registration, monitor health issues, automate notifications to veterinarians, and maintain accurate database records for livestock operations and decision-making.
- **Actors Involved:** Farmer / Farm Clerk, SmartHerd System (Oracle PDB & PL/SQL), and Veterinarian.
- **Modeling Tool Used:** BPMN.io (`demo.bpmn.io`)
- **Published Diagram Link:** [https://github.com/aphroseng/aphrodis_20251SEN137_SMARTHERD/blob/main/docs/business_process/diagram.pdf.svg]
- **Supporting Documentation:**
  - `docs/business_process/business_process_diagram.pdf`
  - `docs/business_process/business_process_explanation.pdf`

### Phase II — Database Design (3NF)
- **Entity-Relationship Diagram (ERD):** Stored at `docs/design/erd.png` (and normalization notes in `docs/design/normalization.md`).
- **Data Dictionary:** See [Data Dictionary](docs/design/data_dictionary.md) (`docs/design/data_dictionary.md`).
- **Core Entities:**
  - **Farms & Pens:** Farm locations and housing units.
  - **Livestock (Herd):** Tag codes (`SH-COW-001`, `SH-GOAT-012`), species, breeds, ages, weights, and health/quarantine status.
  - **Staff & Roles:** Farm workers, veterinarians, administrators, and assigned roles.
  - **Veterinarians & Consultations:** Clinical alerts, veterinary visits, and treatment notes.
  - **Milk, Health & Vaccination Logs:** Daily milk yields, health issues, and vaccination records.
  - **Governance & Audit Tables (`HOLIDAYS`, `PHASE6_AUDIT_LOG`):** Holiday dates and autonomous DML audit entries (`ALLOWED` / `DENIED`).

---

## 4. PL/SQL, Triggers & Security Summary

### Procedures, Functions & Package (`PKG_SMART_HERD`)
- **Functions:** `FN_TOTAL_MILK_YIELD`, `FN_FARM_HERD_COUNT`, `FN_GET_LIVESTOCK_ID`, `FN_IS_VALID_DOSE`, and `FN_SAFE_FIND_LIVESTOCK` (supports yield calculations, herd metrics, tag resolution, dosage checks, and safe lookups).
- **Procedures:** `PRC_RECORD_MILK`, `PRC_RECORD_VACCINATION`, `PRC_BULK_QUARANTINE_AUDIT` (plus clinical/logging procedures such as `RECORD_VET_VISIT` and `LOG_FEEDING`) for validated writes and batch processing.
- **Package & Cursors:** `PKG_SMART_HERD` groups related routines and uses cursors/aggregations for structured processing.

### Triggers, Auditing & Security Measures
- **DML Restriction Triggers & Audit Log:** Restricts unauthorized `INSERT`, `UPDATE`, and `DELETE` operations on restricted days (weekdays/holidays) while allowing permitted windows, writing every `ALLOWED` or `DENIED` attempt with user, timestamp, table, operation, and status into `PHASE6_AUDIT_LOG` via autonomous transactions.
- **Access Control:** Enforces database privileges/roles on `I_20251SEN137_APHRODIS_HERD_DB` and role-locked views in the portal so unauthorized actions are blocked.
- **SQL Injection Prevention:** Uses parameterized queries and bind variables (such as in `FN_SAFE_FIND_LIVESTOCK`) to neutralize injection attempts (e.g., `' OR '1'='1`).
- **Innovation Security:** Connects to the real Oracle PDB using runtime credentials/environment variables (never hardcoded passwords in GitHub) and relies on PL/SQL procedures and database triggers rather than bypassing database rules in the UI.

---

## 5. Innovation Deliverable

See the [Innovation Folder](innovation/) (`innovation/`):
- **Tool Used:** Python with **Streamlit**, **Pandas**, and **`python-oracledb`**, connected directly to PDB `I_20251SEN137_APHRODIS_HERD_DB`.
- **What It Does:** Provides role-locked workspaces (**System Admin**, **Veterinarian**, **Farm Clerk**), live KPIs and herd/milk summaries, dynamic discovery and execution of `PKG_SMART_HERD` functions and procedures, live inspection of tables and `PHASE6_AUDIT_LOG`, and DML rule verification with CSV export.

---

## 6. Data Pipeline, Challenges & Future Work

### Data Pipeline (`docs/pipeline/data_pipeline.png`)
[https://github.com/aphroseng/aphrodis_20251SEN137_SMARTHERD/blob/main/docs/pipeline/pipeline_data.png]
The pipeline diagram saved at `docs/pipeline/data_pipeline.png` (and featured on Slide 9) covers all eight stages from raw data to final decisions:
1. **Data Source (Phases 0, II):** Raw source link, licence, size, and file in `data/raw/`.
2. **Quality Check & Design (Phase II):** Data quality findings in `data/dataset_card.md`, UNF to 3NF normalization, ERD, and data dictionary.
3. **Database (Phase III):** PDB `I_20251SEN137_APHRODIS_HERD_DB`, admin user, and tablespaces.
4. **Cleaning & Loading (Phase IV):** Data cleansing, type/date/tag standardization, and loading into tables.
5. **Business Logic (Phase V):** Stored procedures, functions, package `PKG_SMART_HERD`, cursors, and analytical/window queries.
6. **Rules, Security & Auditing (Phase VI):** DML triggers allowing/denying operations and logging to `PHASE6_AUDIT_LOG`.
7. **Innovation (Phase VII):** Streamlit application connected to the PDB reading data and invoking PL/SQL objects.
8. **Final Results (Phase VII):** Dashboards, audit logs, clinical alerts, and operational decisions.

### Challenges & Solutions
- **DML Policy & Testing Alignment:** Aligned weekday/holiday restriction checks and weekend policy modes so blocked operations produce clear `DENIED` audit records while permitted operations execute cleanly.
- **Live PL/SQL & Parameter Handling:** Configured dynamic inspection of `PKG_SMART_HERD` signatures and bind parameters from Python so functions and procedures execute reliably against the PDB.
- **Environment & Workflow Organization:** Standardized terminal navigation and repository paths so SQL scripts, screenshots, documentation, and the Streamlit app stay organized without exposing secrets.

### Future Work
- Add automated scheduled jobs (`DBMS_SCHEDULER`) for recurring herd health and low-yield alerts.
- Expand analytics with predictive health/milk-yield scoring and multi-farm role/row-level reporting for broader commercial deployment.

---

## 7. How to Run (Step-by-Step Execution Order)

> **Security Note:** Never commit real passwords or secrets to GitHub. Replace `<your_username>`, `<your_password>`, and `<your_dsn>` (e.g., `localhost:1521/I_20251SEN137_APHRODIS_HERD_DB`) at runtime.

1. **Create & Configure PDB (Phase III–IV):**
   Run setup scripts in `database/setup/` in order (`01_create_pdb.sql` through `05_verify.sql`) connected as an authorized DBA/admin user.
2. **Create Schema, Tables & Seed/Load Data (Phases II, IV–V):**
   Run table creation (`DDL`), cleaning/loading (`DML`), and reference/holiday setup scripts in `sql/` (or `database/`).
3. **Compile PL/SQL Objects & Triggers (Phase V–VI):**
   Compile scripts in `functions/`, `procedures/`, `packages/`, and `triggers/` (including `PKG_SMART_HERD`, `FN_SAFE_FIND_LIVESTOCK`, and DML audit triggers).
4. **Run Queries, Tests & Trace Checks (Phase VI):**
   Execute verification scripts in `queries/`, `tests/`, and `trace/` to confirm expected outputs, `DENIED`/`ALLOWED` audit logs, privilege enforcement, and SQL injection resistance.
5. **Launch the Innovation Portal (Phase VII):**
   ```powershell
   cd C:\Users\LENOVO\phase6\innovation
   pip install streamlit pandas oracledb
   streamlit run app.py
