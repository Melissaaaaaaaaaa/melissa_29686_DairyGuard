-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Run as: SYSDBA in CDB$ROOT (switches into the PDB)
-- Purpose: Verify PDB, admin user's tablespaces, tablespace settings, archive log mode.

SET LINESIZE 200 PAGESIZE 100 FEEDBACK OFF
SPOOL 05_verify_output.txt

-- 1) PDB exists and is open
SELECT name, open_mode FROM v$pdbs WHERE name = 'I_29686_MELISSA_DAIRYGUARD_DB';

-- 2) Admin user's default and temporary tablespaces
ALTER SESSION SET CONTAINER = i_29686_melissa_dairyguard_db;
COL username FORMAT A20
COL default_tablespace FORMAT A20
COL temporary_tablespace FORMAT A20
SELECT username, default_tablespace, temporary_tablespace
  FROM dba_users WHERE username = 'MELISSA_ADMIN';

-- 3) Each tablespace with size, autoextend, max size
COL tablespace_name FORMAT A20
SELECT t.tablespace_name,
       t.contents,
       ROUND(f.bytes/1024/1024, 2)   AS current_mb,
       f.autoextensible,
       ROUND(f.maxbytes/1024/1024, 2) AS max_mb
  FROM dba_tablespaces t
  JOIN dba_data_files f ON f.tablespace_name = t.tablespace_name
 WHERE t.tablespace_name IN ('DAIRYGUARD_DATA', 'DAIRYGUARD_IDX')
 ORDER BY t.tablespace_name;

SELECT t.tablespace_name,
       t.contents,
       ROUND(f.bytes/1024/1024, 2)   AS current_mb,
       f.autoextensible,
       ROUND(f.maxbytes/1024/1024, 2) AS max_mb
  FROM dba_tablespaces t
  JOIN dba_temp_files f ON f.tablespace_name = t.tablespace_name
 WHERE t.tablespace_name = 'DAIRYGUARD_TEMP';

-- 4) Archive log mode (CDB-wide)
SELECT log_mode FROM v$database;

SPOOL OFF
