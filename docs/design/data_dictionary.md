# Data Dictionary — DairyGuard (Logical Design)

## COOPERATIVES
| Column | Meaning | Required | Unique |
|---|---|---|---|
| coop_id | Cooperative/MCC identifier | Y | Y |
| coop_name | Cooperative name | Y | Y |
| district | District location | Y | N |
| sector | Sector location | Y | N |
| manager_role | Role of manager (no PII) | Y | N |

## FARMERS
| Column | Meaning | Required | Unique |
|---|---|---|---|
| farmer_id | Farmer identifier | Y | Y |
| farmer_code | Anonymised farmer code | Y | Y |
| coop_id | Cooperative FK | Y | N |
| active | Active membership flag | Y | N |

## COOLING_TANKS
| Column | Meaning | Required | Unique |
|---|---|---|---|
| tank_id | Tank identifier | Y | Y |
| coop_id | Cooperative FK | Y | N |
| max_capacity_l | Maximum tank capacity (litres) | Y | N |
| target_temp_c | Target cooling temperature (°C) | Y | N |

## DELIVERIES
| Column | Meaning | Required | Unique |
|---|---|---|---|
| delivery_id | Delivery identifier | Y | Y |
| delivery_date | Date of delivery | Y | N |
| session | AM/PM session | Y | N |
| farmer_id | Farmer FK | Y | N |
| tank_id | Tank FK | Y | N |
| volume_litres | Batch volume (litres) | Y | N |

## QUALITY_TESTS
| Column | Meaning | Required | Unique |
|---|---|---|---|
| test_id | Test identifier | Y | Y |
| delivery_id | Delivery FK | Y | N |
| ph | pH value | Y | N |
| temperature_c | Temperature (°C) | Y | N |
| taste_code | Taste code (0/1) | Y | N |
| odor_code | Odour code (0/1) | Y | N |
| fat_code | Fat code (0/1) | Y | N |
| turbidity_code | Turbidity code (0/1) | Y | N |
| colour_value | Colour value (240–255) | Y | N |
| grade_id | Grade FK | Y | N |

## GRADES
| Column | Meaning | Required | Unique |
|---|---|---|---|
| grade_id | Grade identifier | Y | Y |
| grade_code | low/medium/high | Y | Y |
| description | Grade description | Y | N |

## FARMER_PAYOUTS
| Column | Meaning | Required | Unique |
|---|---|---|---|
| payout_id | Payout identifier | Y | Y |
| farmer_id | Farmer FK | Y | N |
| billing_month | Month/year of payout | Y | N |
| accepted_litres | Total accepted litres | Y | N |
| grade_a_bonus | Bonus amount (RWF) | N | N |
| net_amount | Net payout (RWF) | Y | N |
| status | Paid/Pending | Y | N |

## AUDIT_LOG
| Column | Meaning | Required | Unique |
|---|---|---|---|
| audit_id | Audit identifier | Y | Y |
| delivery_id | Delivery FK (nullable) | N | N |
| event_type | Incident/override type | Y | N |
| reason | Reason text | Y | N |
| event_time | Timestamp | Y | N |
| actor_role | Role performing action | Y | N |