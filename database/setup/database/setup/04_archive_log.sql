-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Archive logging is a CDB-wide setting: the redo stream is shared across all PDBs.
-- A single PDB cannot have its own archive log mode; SYSDBA in CDB$ROOT must change it,
-- requiring a restart (SHUTDOWN IMMEDIATE -> STARTUP MOUNT -> ALTER DATABASE ARCHIVELOG -> ALTER DATABASE OPEN).

SELECT log_mode FROM v$database;

-- Local installation only (do NOT run on a shared lab server):
-- SHUTDOWN IMMEDIATE;
-- STARTUP MOUNT;
-- ALTER DATABASE ARCHIVELOG;
-- ALTER DATABASE OPEN;
-- SELECT log_mode FROM v$database;
