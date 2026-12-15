# Foreign Key Decision Table — DairyGuard

**Student:** NAHIMANA Melissa | **ID:** 29686 | **Group:** I | **Project:** DairyGuard

## Referential action reference

| Rule | Oracle support | What happens when the parent changes | When and why to apply it |
|---|---|---|---|
| ON DELETE CASCADE | Supported | Child rows are automatically deleted when the parent row is deleted | When children have no meaning without the parent (deliveries → quality_tests, farmers → farmer_payouts) |
| ON DELETE SET NULL | Supported (FK column must be nullable) | Child FK is set to NULL when the parent row is deleted | When children must survive parent deletion but the link is optional (deliveries → audit_log) |
| NO ACTION / RESTRICT | NO ACTION is Oracle's default (no clause written). The RESTRICT keyword is not supported in Oracle; it exists in MySQL and PostgreSQL | Parent delete is rejected if any child row references it | When children must always have a valid parent (farmers → cooperatives, deliveries → farmers, deliveries → cooling_tanks, quality_tests → grades) |
| ON UPDATE CASCADE | Not supported in Oracle (available in MySQL, PostgreSQL, SQL Server) | — | — |

**How DairyGuard handles key updates:** Oracle does not support ON UPDATE CASCADE. We never modify surrogate PKs after insertion. If a parent key needs to change, the correct procedure is: insert a new parent row → update child FKs → delete the old parent. Our identity PKs never change, so update-cascade is not needed.

## Foreign-key decision table

| FK name | Child table | Parent table | Rule chosen | Why this rule |
|---|---|---|---|---|
| fk_farmers_coop | FARMERS | COOPERATIVES | NO ACTION | A farmer must always belong to a valid cooperative; deleting a cooperative with farmers is blocked until farmers are reassigned |
| fk_cooling_tanks_coop | COOLING_TANKS | COOPERATIVES | NO ACTION | A cooperative with tanks cannot be deleted until tanks are decommissioned |
| fk_deliveries_farmer | DELIVERIES | FARMERS | NO ACTION | Delivery history must never be lost even if a farmer record is deactivated |
| fk_deliveries_tank | DELIVERIES | COOLING_TANKS | NO ACTION | Historical delivery records must remain intact even if a tank is retired |
| fk_quality_tests_delivery | QUALITY_TESTS | DELIVERIES | ON DELETE CASCADE | A quality test cannot exist without its delivery — deleting a delivery should clean its test |
| fk_quality_tests_grade | QUALITY_TESTS | GRADES | NO ACTION | Grades are lookup values; a grade used by any test must not be deleted |
| fk_farmer_payouts_farmer | FARMER_PAYOUTS | FARMERS | ON DELETE CASCADE | Payout history is meaningless without its farmer — cascade ensures consistency |
| fk_audit_log_delivery | AUDIT_LOG | DELIVERIES | ON DELETE SET NULL | Audit trail must be preserved even if a delivery is deleted; the link becomes NULL |