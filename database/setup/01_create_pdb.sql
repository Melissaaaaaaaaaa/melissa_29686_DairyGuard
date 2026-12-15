-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Run as: SYSDBA in CDB$ROOT
-- Purpose: Create the DairyGuard pluggable database and open it.

CREATE PLUGGABLE DATABASE i_29686_melissa_dairyguard_db
  ADMIN USER melissa_admin IDENTIFIED BY melissa
  FILE_NAME_CONVERT = (
    'C:\ORACLEAPP\ORADATA\ORCL\',
    'C:\ORACLEAPP\ORADATA\I_29686_MELISSA_DAIRYGUARD_DB\'
  );

ALTER PLUGGABLE DATABASE i_29686_melissa_dairyguard_db OPEN;
ALTER PLUGGABLE DATABASE i_29686_melissa_dairyguard_db SAVE STATE;

-- Verify it exists and is OPEN READ WRITE
SELECT name, open_mode FROM v$pdbs WHERE name = 'I_29686_MELISSA_DAIRYGUARD_DB';
