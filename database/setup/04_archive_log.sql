-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Run as: SYSDBA in CDB$ROOT
-- Purpose: Check archive log mode and document CDB vs PDB scope.
--
-- Archive logging is a CDB-wide (container database) setting: the redo stream is shared
-- across all PDBs in the CDB. A single PDB cannot have its own archive log mode,
-- so this must be changed by SYSDBA at CDB$ROOT and requires a restart
-- (SHUTDOWN IMMEDIATE -> STARTUP MOUNT -> ALTER DATABASE ARCHIVELOG -> ALTER DATABASE OPEN).

SELECT log_mode FROM v$database;

-- Enable ARCHIVELOG on this LOCAL installation only (steps shown as comments,
-- because they require a restart of the whole CDB; do NOT run on a shared lab server):
-- SHUTDOWN IMMEDIATE;
-- STARTUP MOUNT;
-- ALTER DATABASE ARCHIVELOG;
-- ALTER DATABASE OPEN;
-- SELECT log_mode FROM v$database;
