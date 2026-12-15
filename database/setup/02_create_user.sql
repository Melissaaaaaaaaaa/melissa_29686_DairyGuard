-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Run as: SYSDBA in CDB$ROOT (switches into the PDB)
-- Purpose: Create the PDB admin user and grant DBA role.

ALTER SESSION SET CONTAINER = i_29686_melissa_dairyguard_db;

CREATE USER melissa_admin IDENTIFIED BY melissa;
GRANT DBA TO melissa_admin;

-- Verify the user exists in the PDB
SELECT username, account_status FROM dba_users WHERE username = 'MELISSA_ADMIN';
