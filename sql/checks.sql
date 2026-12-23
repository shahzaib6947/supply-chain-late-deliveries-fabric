-- Checks for the Lakehouse table fact_Deliveries
-- Run on the SQL analytics endpoint (lh_SupplyChain) in Microsoft Fabric. T-SQL.
-- Expected results are in the comments.

-- 1. Row count. Expected: 1000
SELECT COUNT(*) AS row_count
FROM fact_Deliveries;

-- 2. Is_late groups. Expected: 0 = 678, NULL = 83, 1 = 239 (total 1000)
SELECT Is_late, COUNT(*) AS n
FROM fact_Deliveries
GROUP BY Is_late;

-- 3. Late rate on delivered shipments with a usable date.
-- COUNT(Is_late) ignores nulls, so the bottom number is 917. Expected: 26.1
SELECT CAST(100.0 * SUM(CASE WHEN Is_late = 1 THEN 1 ELSE 0 END) / COUNT(Is_late) AS DECIMAL(5, 1)) AS late_rate_pct
FROM fact_Deliveries;

-- 4. Rows flagged as delivered before shipped. Expected: 0 = 994, 1 = 6
SELECT Date_Error_Flag, COUNT(*) AS n
FROM fact_Deliveries
GROUP BY Date_Error_Flag;

-- 5. Carriers. Expected: 4 rows, counts add up to 1000
SELECT Carrier, COUNT(*) AS n
FROM fact_Deliveries
GROUP BY Carrier;

-- 6. States. Expected: 8 rows, counts add up to 1000
SELECT Destination_State, COUNT(*) AS n
FROM fact_Deliveries
GROUP BY Destination_State;

-- 7. Nulls that were set on purpose.
-- Expected: null_cost = 23, null_weight = 10, unknown_service = 35
SELECT
    SUM(CASE WHEN Freight_Cost_AUD IS NULL THEN 1 ELSE 0 END) AS null_cost,
    SUM(CASE WHEN Weight_kg IS NULL THEN 1 ELSE 0 END) AS null_weight,
    SUM(CASE WHEN Service_Level = 'Unknown' THEN 1 ELSE 0 END) AS unknown_service
FROM fact_Deliveries;

-- 8. No rows with an impossible weight left. Expected: 0
SELECT COUNT(*) AS bad_weights
FROM fact_Deliveries
WHERE Weight_kg <= 0;
