-- Name: NAHIMANA Melissa | Student ID: 29686 | Group: I | Project: DairyGuard
-- Purpose: Add current_volume column to cooling_tanks — needed for tank volume tracking.
-- Run as: MELISSA_ADMIN in PDB i_29686_melissa_dairyguard_db

ALTER TABLE cooling_tanks ADD (current_volume NUMBER(10) DEFAULT 0 NOT NULL);

-- Confirm the column exists
SELECT column_name, data_type, data_length, nullable
  FROM user_tab_columns
 WHERE table_name = 'COOLING_TANKS'
   AND column_name = 'CURRENT_VOLUME';