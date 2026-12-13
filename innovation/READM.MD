# SmartHerd Innovation Portal — User & Connection Guide

## Overview
SmartHerd Innovation Portal (innovation/app.py) is an interactive web application connected to the live Oracle Pluggable Database **I_20251SEN137_APHRODIS_HERD_DB** for the **SmartHerd** capstone project (**Aphrodis Senga**, Student ID: **20251SEN137**, **Group I**, Course: **INSY 8311**). It allows authorized users to sign in, view herd and farm records, inspect schema tables and PKG_SMART_HERD signatures, execute PL/SQL functions and procedures against the database, and monitor DML audit logs while respecting database-enforced rules[cite: 6, 9, 10].

## Sign In & Role-Locked Access
* **Sign In (Role-Locked):** Users enter their registered **Username** and **Account PIN** on the Sign In tab. Each account is tied to its assigned role (**Veterinarian**, **Farm Clerk**, or **System Admin**).
* **Sign Up:** New users can create an account by providing their full name, username, role, and PIN before signing in.
* **Oracle PDB Credentials at Sign In or Sidebar:** Users can optionally supply their Oracle PDB username, password (<your_password>), and DSN/service name to connect directly to I_20251SEN137_APHRODIS_HERD_DB.
* **Role Views:**
  * **Veterinarian:** Reviews pending veterinary alerts, updates animal health status, participates in team chat, and views team directory.
  * **Farm Clerk:** Manages active and removed livestock (Died / Sold), records milk production and vaccinations, reports health issues, sends vet notifications, and uses team chat.
  * **System Admin:** Views system-wide herd and milk totals, manages DML policy modes, holidays, and audit logs, switches role views for oversight, and accesses live Oracle PDB inspection, PL/SQL execution, and table browsing[cite: 6, 9, 10].

## Tools & Versions Used
* **Python:** Python 3.x (tested with Python 3.15 environment)
* **Streamlit:** Interactive web interface (streamlit)
* **python-oracledb:** Oracle Database driver (oracledb) for connecting to Oracle PDB I_20251SEN137_APHRODIS_HERD_DB
* **pandas:** DataFrame formatting and CSV export for audit records
* **Oracle Database / SQL Developer:** Backend Pluggable Database (I_20251SEN137_APHRODIS_HERD_DB), PKG_SMART_HERD, USER_TABLES, USER_ARGUMENTS, and Phase VI auditing objects[cite: 6, 9, 10]

## Connecting to Oracle PDB (I_20251SEN137_APHRODIS_HERD_DB)
Never commit real passwords or secrets to GitHub. Use environment variables or placeholders such as <your_password> in local setup instructions[cite: 10].

* **Target PDB:** I_20251SEN137_APHRODIS_HERD_DB
* **Host / Port / Service:** localhost:1521/I_20251SEN137_APHRODIS_HERD_DB (or your configured Oracle service/DSN)
* **Environment Variables (Recommended):**
  * SMARTHERD_DB_USER=<your_db_username>
  * SMARTHERD_DB_PASS=<your_password>
  * SMARTHERD_DB_DSN=localhost:1521/I_20251SEN137_APHRODIS_HERD_DB
* **Database Rules Enforcement:** Business and security rules (such as restricted days/holidays, privilege checks, and audit logging) are enforced in the Oracle database and PL/SQL layer; the portal displays results and audit records from the PDB rather than bypassing database rules[cite: 6, 10].

## How to Run
1. Ensure your Oracle PDB **I_20251SEN137_APHRODIS_HERD_DB** is running and your schema objects (FARMS, LIVESTOCK, PKG_SMART_HERD, and Phase VI tables/triggers) have been created and committed.
2. Open a terminal in the project root directory and install the required Python packages (streamlit, oracledb, pandas).
3. Set your environment variables using <your_password> (do not save real secrets in tracked files):
   * Windows (Command Prompt):
     set SMARTHERD_DB_USER=<your_db_username>
     set SMARTHERD_DB_PASS=<your_password>
     set SMARTHERD_DB_DSN=localhost:1521/I_20251SEN137_APHRODIS_HERD_DB
4. Launch the portal:
   streamlit run innovation/app.py
5. Open the local browser URL shown by Streamlit (typically http://localhost:8501), sign in with your portal account, and connect to the Oracle PDB[cite: 6, 7, 10].

## Screenshots (innovation/screenshots/)
Store meaningful screenshots in innovation/screenshots/ showing the running portal and PDB name (I_20251SEN137_APHRODIS_HERD_DB)[cite: 9, 10]:
* innovation/screenshots/01_login_screen.png — Portal Sign In / Sign Up view.
* innovation/screenshots/02_connected_pdb_table_browser.png — Connected Oracle PDB status and live table browser (such as LIVESTOCK or FARMS).
* innovation/screenshots/03_plsql_execution_and_audit.png — Live PKG_SMART_HERD execution output and audit log records[cite: 6, 9, 10].