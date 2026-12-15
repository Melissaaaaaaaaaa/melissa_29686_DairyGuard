-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
ALTER SESSION SET CONTAINER = i_29686_melissa_dairyguard_db;

-- Create user only if it does not already exist in this PDB
DECLARE
  v_count NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_count
    FROM dba_users
   WHERE username = 'MELISSA_ADMIN';
  IF v_count = 0 THEN
    EXECUTE IMMEDIATE 'CREATE USER melissa_admin IDENTIFIED BY melissa';
  END IF;
END;
/

GRANT DBA TO melissa_admin;

SELECT username, account_status FROM dba_users WHERE username = 'MELISSA_ADMIN';
