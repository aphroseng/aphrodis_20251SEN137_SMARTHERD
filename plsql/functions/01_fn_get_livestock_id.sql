/*
  Project     : SmartHerd
  Course      : INSY 8311 - Database Development with PL/SQL
  Author      : Aphrodis Senga
  Student ID  : 20251SEN137
  Group       : Group I
  PDB         : I_20251SEN137_APHRODIS_HERD_DB
  Schema      : APHRODIS_ADMIN
  File        : plsql/functions/01_fn_get_livestock_id.sql
  Description : Look up livestock_id from tag_code.
*/

CREATE OR REPLACE FUNCTION fn_get_livestock_id (
    p_tag_code IN livestock.tag_code%TYPE
) RETURN livestock.livestock_id%TYPE
IS
    v_livestock_id livestock.livestock_id%TYPE;
    e_blank_tag    EXCEPTION;
BEGIN
    IF p_tag_code IS NULL OR TRIM(p_tag_code) IS NULL THEN
        RAISE e_blank_tag;
    END IF;

    SELECT livestock_id
      INTO v_livestock_id
      FROM livestock
     WHERE tag_code = UPPER(TRIM(p_tag_code));

    RETURN v_livestock_id;
EXCEPTION
    WHEN e_blank_tag THEN
        RAISE_APPLICATION_ERROR(-20001, 'SmartHerd Error: Tag code cannot be empty.');
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20002, 'SmartHerd Error: Livestock not found for tag ' || p_tag_code);
    WHEN TOO_MANY_ROWS THEN
        RAISE_APPLICATION_ERROR(-20003, 'SmartHerd Error: Duplicate tag code found for ' || p_tag_code);
    WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR(-20099, 'SmartHerd Error in fn_get_livestock_id: ' || SQLERRM);
END fn_get_livestock_id;
/
