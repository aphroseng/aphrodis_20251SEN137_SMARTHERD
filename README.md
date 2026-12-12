@'
# 🐄 SmartHerd: Modern Livestock Management & Veterinary Care System

## Student Information
- **Name:** Aphrodis Senga
- **Student ID:** 20251SEN137
- **Course:** INSY 8311 & Database Development with PL/SQL
- **Institution:** Adventist University of Central Africa (AUCA)
- **Pluggable Database (PDB):** `I_20251SEN137_APHRODIS_HERD_DB`
- **GitHub Account:** `aphroseng`

---

## 1. Problem Statement
Livestock farmers often struggle with manual record-keeping of animal health, feeding schedules, and veterinary care. This lack of centralized tracking leads to undetected diseases, delayed treatments, and significant economic losses in the livestock sector.

## 2. Objectives
- **Main Objective:** To design and implement a robust Oracle relational database with PL/SQL automation to manage livestock herds, farm operations, and veterinary services efficiently.
- **Specific Objectives:**
  1. Build normalized relational database tables (3NF) to store data on farms, animals, staff, and veterinary visits.
  2. Implement PL/SQL stored procedures and functions to automate data recording and health monitoring.
  3. Enforce strict business and security rules using database triggers.

## 3. Planned Tables & Implemented Schema Objects
- **Farms & Pens:** Stores information about farm locations and housing units.
- **Livestock (Herd):** Tracks individual animals, tag codes (`SH-COW-001`, `SH-GOAT-012`), breeds, ages, weights, and health status.
- **Staff & Roles:** Manages farm workers and their assigned responsibilities.
- **Veterinarians & Consultations:** Records details of visiting vets and treatment notes.
- **Health, Milk & Vaccination Logs:** Tracks medical treatments, milk production yields, diseases, and vaccination schedules.
- **Governance & Auditing Tables (`HOLIDAYS`, `PHASE6_AUDIT_LOG`):** Supports Phase VI business-rule enforcement and autonomous DML auditing (`ALLOWED` / `DENIED`).

---

## 4. Phase I - Business Process Modeling
- **Selected Business Process:** Livestock Record-Keeping and Health Management.
- **Process Purpose & Objectives:** To track animal registration, monitor health issues, automate notifications to veterinarians, and maintain accurate database records for livestock operations and management decision-making.
- **Actors Involved:** Farmer, SmartHerd System (Database), and Veterinarian.
- **Modeling Tool Used:** BPMN.io (demo.bpmn.io)
- **Published Diagram Link:** [https://github.com/aphroseng/aphrodis_20251SEN137_SMARTHERD/blob/main/docs/business_process/diagram.pdf.svg]
- **Supporting Documentation:** The detailed process explanation and diagram are stored in the repository under
  - `docs/business_process/business_process_diagram.pdf`
  - `docs/business_process/business_process_explanation.pdf`

---

## 5. PL/SQL Features, Package (`PKG_SMART_HERD`) & Security Rules
- **Stored Procedures (`RECORD_VET_VISIT`, `LOG_FEEDING`, `PRC_RECORD_MILK`, `PRC_RECORD_VACCINATION`, `PRC_BULK_QUARANTINE_AUDIT`):** Automates the insertion of daily farm logs, milk yields, vaccinations, quarantine audits, and veterinary interventions.
- **Functions (`FN_TOTAL_MILK_YIELD`, `FN_FARM_HERD_COUNT`, `FN_GET_LIVESTOCK_ID`, `FN_IS_VALID_DOSE`, `FN_SAFE_FIND_LIVESTOCK`):** Calculates animal health scores, herd counts, and overall productivity metrics while protecting lookups against SQL injection (`' OR '1'='1`).
- **Triggers & Autonomous Auditing:** Enforces business rules across weekdays, weekends, and public holidays (`HOLIDAYS`), recording every `ALLOWED` or `DENIED` DML attempt in `PHASE6_AUDIT_LOG`.
- **Packages & Cursors:** Bundles related procedures and functions inside `PKG_SMART_HERD` for efficient batch processing and parameter discovery via `USER_ARGUMENTS`.

---

## 6. System Architecture (Phase VII)

```text
+-------------------------------------------------------------------+
|                 STREAMLIT WEB PORTAL (innovation/app.py)          |
|  - Role-Locked Access: Veterinarian | Farm Clerk | System Admin   |
|  - Dynamic PL/SQL Package Discovery & Parameter Binding           |
|  - Live DML Policy Simulator, Team Chat & CSV Audit Export        |
+---------------------------------+---------------------------------+
                                  |
                        python-oracledb (Thin/Thick)
                                  |
                                  v
+-------------------------------------------------------------------+
|         ORACLE MULTITENANT PDB: I_20251SEN137_APHRODIS_HERD_DB    |
|  +-----------------------------+-------------------------------+  |
|  | Core Relational Schema      | Security & Auditing Layer     |  |
|  | - FARMS & USERS             | - HOLIDAYS                    |  |
|  | - LIVESTOCK                 | - PHASE6_AUDIT_LOG            |  |
|  | - MILK_PRODUCTION           | - DML Restriction Triggers    |  |
|  | - VACCINATIONS              | - PKG_SMART_HERD (PL/SQL)     |  |
|  | - VET_ALERTS                | - FN_SAFE_FIND_LIVESTOCK      |  |
|  +-----------------------------+-------------------------------+  |
+-------------------------------------------------------------------+
