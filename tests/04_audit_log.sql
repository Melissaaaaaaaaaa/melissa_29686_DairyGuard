-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Phase VI test: show audit log entries (allowed + denied) with user, table, operation, result.

SET FEEDBACK ON
SET LINESIZE 200 PAGESIZE 100

SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name FROM dual;

PROMPT ============================================================
PROMPT Audit log - most recent 30 BLOCK_RULE events
PROMPT ============================================================
SELECT audit_id,
       user_name,
       TO_CHAR(event_time, 'YYYY-MM-DD HH24:MI:SS') AS event_ts,
       table_name,
       operation,
       result,
       SUBSTR(reason, 1, 70) AS reason_short
  FROM audit_log
 WHERE event_type = 'BLOCK_RULE'
 ORDER BY audit_id DESC
 FETCH FIRST 30 ROWS ONLY;

PROMPT ============================================================
PROMPT Counts by result (ALLOWED vs DENIED)
PROMPT ============================================================
SELECT result, COUNT(*) AS cnt
  FROM audit_log
 WHERE event_type = 'BLOCK_RULE'
 GROUP BY result;

PROMPT ============================================================
PROMPT Counts per user
PROMPT ============================================================
SELECT user_name, result, COUNT(*) AS cnt
  FROM audit_log
 WHERE event_type = 'BLOCK_RULE'
 GROUP BY user_name, result
 ORDER BY user_name, result;

PROMPT ============================================================
PROMPT Counts per table / operation
PROMPT ============================================================
SELECT table_name, operation, result, COUNT(*) AS cnt
  FROM audit_log
 WHERE event_type = 'BLOCK_RULE'
 GROUP BY table_name, operation, result
 ORDER BY table_name, operation, result;