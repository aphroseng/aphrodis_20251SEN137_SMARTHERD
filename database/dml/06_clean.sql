/*
  Project     : SmartHerd
  Course      : INSY 8311 - Database Development with PL/SQL
  Author      : Aphrodis Senga (20251SEN137)
  PDB         : I_20251SEN137_APHRODIS_HERD_DB
  Schema      : APHRODIS_ADMIN
  File        : database/dml/04_seed_bulk_data.sql
*/

SET SERVEROUTPUT ON;

DECLARE
    TYPE t_id_tab IS TABLE OF NUMBER;
    v_farm_ids      t_id_tab;
    v_livestock_ids t_id_tab;
    v_farm_cnt      PLS_INTEGER;
    v_livestock_cnt PLS_INTEGER;
    v_farm_id       NUMBER;
    v_livestock_id  NUMBER;
    v_milking_date  DATE;
    v_gender        VARCHAR2(10);
    v_status        VARCHAR2(30);
    v_grade         VARCHAR2(10);
BEGIN
    -- 1. Ensure at least 12 farms exist
    FOR i IN 1 .. 12 LOOP
        BEGIN
            INSERT INTO farms (farm_name, location, owner_name)
            VALUES (
                'SmartHerd Farm ' || TO_CHAR(i, 'FM00'),
                CASE MOD(i, 4)
                    WHEN 0 THEN 'Nyagatare, Eastern Province'
                    WHEN 1 THEN 'Musanze, Northern Province'
                    WHEN 2 THEN 'Huye, Southern Province'
                    ELSE 'Rwamagana, Eastern Province'
                END,
                'Farm Manager ' || i
            );
        EXCEPTION
            WHEN DUP_VAL_ON_INDEX THEN
                NULL;
        END;
    END LOOP;

    SELECT farm_id
      BULK COLLECT INTO v_farm_ids
      FROM farms
     ORDER BY farm_id;

    v_farm_cnt := v_farm_ids.COUNT;

    -- 2. Insert 160 livestock rows (unique tag_code)
    FOR i IN 1 .. 160 LOOP
        v_farm_id := v_farm_ids(MOD(i - 1, v_farm_cnt) + 1);
        v_gender  := CASE WHEN MOD(i, 2) = 0 THEN 'F' ELSE 'M' END;
        v_status  := CASE MOD(i, 5)
                         WHEN 0 THEN 'QUARANTINED'
                         WHEN 1 THEN 'SICK'
                         ELSE 'HEALTHY'
                     END;

        BEGIN
            INSERT INTO livestock (
                farm_id, tag_code, species, breed, birth_date, gender, health_status
            )
            VALUES (
                v_farm_id,
                'SH-TAG-' || TO_CHAR(i, 'FM0000'),
                'Cattle',
                CASE MOD(i, 3)
                    WHEN 0 THEN 'Friesian'
                    WHEN 1 THEN 'Jersey'
                    ELSE 'Ayrshire'
                END,
                DATE '2021-01-01' + MOD(i * 17, 1000),
                v_gender,
                v_status
            );
        EXCEPTION
            WHEN DUP_VAL_ON_INDEX THEN
                NULL;
        END;
    END LOOP;

    SELECT livestock_id
      BULK COLLECT INTO v_livestock_ids
      FROM livestock
     ORDER BY livestock_id;

    v_livestock_cnt := v_livestock_ids.COUNT;

    -- 3. Insert 180 vet_records rows
    FOR i IN 1 .. 180 LOOP
        v_livestock_id := v_livestock_ids(MOD(i - 1, v_livestock_cnt) + 1);

        INSERT INTO vet_records (
            livestock_id, visit_date, diagnosis, treatment, vet_name, next_checkup
        )
        VALUES (
            v_livestock_id,
            TRUNC(SYSDATE) - MOD(i, 60),
            CASE MOD(i, 3)
                WHEN 0 THEN 'Hoof check'
                WHEN 1 THEN 'Udder screening'
                ELSE 'Routine health exam'
            END,
            'Standard veterinary care',
            'Dr. Claire Uwimana',
            CASE WHEN MOD(i, 2) = 0 THEN TRUNC(SYSDATE) + 14 ELSE NULL END
        );
    END LOOP;

    -- 4. Insert 180 vaccinations rows (dose_ml > 0)
    FOR i IN 1 .. 180 LOOP
        v_livestock_id := v_livestock_ids(MOD(i - 1, v_livestock_cnt) + 1);

        INSERT INTO vaccinations (
            livestock_id, vaccine_name, dose_ml, date_given, next_due_date, administered_by
        )
        VALUES (
            v_livestock_id,
            CASE WHEN MOD(i, 2) = 0 THEN 'FMD Vaccine' ELSE 'Anthrax Vaccine' END,
            3.00 + MOD(i, 3),
            TRUNC(SYSDATE) - MOD(i, 40),
            TRUNC(SYSDATE) + 120,
            'Dr. Eric Habimana'
        );
    END LOOP;

    -- 5. Insert milk_production rows across distinct dates (unique livestock_id + milking_date)
    FOR i IN 1 .. 400 LOOP
        v_livestock_id := v_livestock_ids(MOD(i - 1, v_livestock_cnt) + 1);
        v_milking_date := TRUNC(SYSDATE) - (FLOOR((i - 1) / v_livestock_cnt) + 1);
        v_grade        := CASE MOD(i, 3)
                            WHEN 0 THEN 'A'
                            WHEN 1 THEN 'B'
                            ELSE 'C'
                          END;

        BEGIN
            INSERT INTO milk_production (
                livestock_id, milking_date, morning_liters, evening_liters, quality_grade
            )
            VALUES (
                v_livestock_id,
                v_milking_date,
                ROUND(6 + MOD(i * 3, 10) + 0.5, 2),
                ROUND(5 + MOD(i * 2, 8) + 0.25, 2),
                v_grade
            );
        EXCEPTION
            WHEN DUP_VAL_ON_INDEX THEN
                NULL;
        END;
    END LOOP;

    -- 6. Insert 160 audit_log rows
    FOR i IN 1 .. 160 LOOP
        v_livestock_id := v_livestock_ids(MOD(i - 1, v_livestock_cnt) + 1);

        INSERT INTO audit_log (
            table_name, record_id, old_status, new_status
        )
        VALUES (
            'LIVESTOCK',
            v_livestock_id,
            'HEALTHY',
            CASE MOD(i, 5)
                WHEN 0 THEN 'QUARANTINED'
                WHEN 1 THEN 'SICK'
                ELSE 'HEALTHY'
            END
        );
    END LOOP;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Bulk seeding completed successfully.');
END;
/



SELECT 'FARMS' AS table_name, COUNT(*) AS row_count FROM farms
UNION ALL
SELECT 'LIVESTOCK', COUNT(*) FROM livestock
UNION ALL
SELECT 'VET_RECORDS', COUNT(*) FROM vet_records
UNION ALL
SELECT 'VACCINATIONS', COUNT(*) FROM vaccinations
UNION ALL
SELECT 'MILK_PRODUCTION', COUNT(*) FROM milk_production
UNION ALL
SELECT 'AUDIT_LOG', COUNT(*) FROM audit_log;