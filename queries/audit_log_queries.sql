-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Phase VI audit log queries - reporting on BLOCK_RULE events.

SET FEEDBACK ON
SET LINESIZE 200 PAGESIZE 100

-- 1) All BLOCK_RULE events ordered by time (most recent first)
SELECT audit_id,
       user_name,
       TO_CHAR(event_time, 'YYYY-MM-DD HH24:MI:SS') AS ts,
       table_name,
       operation,
       result,
       SUBSTR(reason, 1, 70) AS reason_short
  FROM audit_log
 WHERE event_type = 'BLOCK_RULE'
 ORDER BY audit_id DESC;

-- 2) Summary by result (ALLOWED / DENIED)
SELECT result, COUNT(*) AS event_count
  FROM audit_log
 WHERE event_type = 'BLOCK_RULE'
 GROUP BY result;

-- 3) Count per user
SELECT user_name, COUNT(*) AS event_count
  FROM audit_log
 WHERE event_type = 'BLOCK_RULE'
 GROUP BY user_name
 ORDER BY event_count DESC;

-- 4) Count per table
SELECT table_name, COUNT(*) AS event_count
  FROM audit_log
 WHERE event_type = 'BLOCK_RULE'
 GROUP BY table_name
 ORDER BY event_count DESC;

-- 5) Denied events today (for the manager's daily review)
SELECT audit_id,
       user_name,
       TO_CHAR(event_time, 'HH24:MI:SS') AS ts,
       table_name,
       operation,
       SUBSTR(reason, 1, 70) AS reason_short
  FROM audit_log
 WHERE event_type = 'BLOCK_RULE'
   AND result = 'DENIED'
   AND TRUNC(event_time) = TRUNC(SYSDATE)
 ORDER BY audit_id DESC;

-- 6) Allowed events - successful DML
SELECT audit_id,
       user_name,
       TO_CHAR(event_time, 'YYYY-MM-DD HH24:MI:SS') AS ts,
       table_name,
       operation,
       result
  FROM audit_log
 WHERE event_type = 'BLOCK_RULE'
   AND result = 'ALLOWED'
 ORDER BY audit_id DESC
 FETCH FIRST 20 ROWS ONLY;

-- 7) Recent events for a specific table (DELIVERIES)
SELECT audit_id,
       user_name,
       TO_CHAR(event_time, 'YYYY-MM-DD HH24:MI:SS') AS ts,
       operation,
       result,
       SUBSTR(reason, 1, 70) AS reason_short
  FROM audit_log
 WHERE event_type = 'BLOCK_RULE'
   AND table_name = 'DELIVERIES'
 ORDER BY audit_id DESC
 FETCH FIRST 20 ROWS ONLY;