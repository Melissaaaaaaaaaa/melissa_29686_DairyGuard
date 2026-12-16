-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Purpose: Extend AUDIT_LOG with Phase VI columns (user_name, table_name, operation, result).

ALTER TABLE audit_log ADD (
    user_name    VARCHAR2(100),
    table_name   VARCHAR2(60),
    operation    VARCHAR2(20),
    result       VARCHAR2(10)
);

-- Verify the new columns
SELECT column_name, data_type, data_length, nullable
  FROM user_tab_columns
 WHERE table_name = 'AUDIT_LOG'
 ORDER BY column_id;