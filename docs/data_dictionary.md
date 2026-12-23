# Data dictionary: fact_Deliveries (clean table, 1,000 rows, 16 columns)

One row is one shipment from a distribution centre to a destination city.

| Column | Type | Meaning | Notes |
|---|---|---|---|
| Shipment_ID | Text | Unique shipment code, for example SHP-00373 | 1,000 unique values |
| Ship_Date | Date | Date the shipment left | |
| Promised_Date | Date | Date delivery was promised | |
| Delivered_Date | Date | Date delivery happened | Null for In Transit and Cancelled (77 rows) |
| Origin_DC | Text | Distribution centre it left from | Sydney DC, Melbourne DC, Brisbane DC |
| Destination_City | Text | City it was going to | 16 cities |
| Destination_State | Text | State or territory code | NSW, VIC, QLD, SA, WA, TAS, NT, ACT |
| Carrier | Text | Carrier name | Coastline Couriers, Outback Linehaul, Redback, Wattle Exp |
| Service_Level | Text | Standard or Express | "Unknown" for 35 rows where it was blank |
| Freight_Cost_AUD | Decimal | Freight cost in Australian dollars | Null for 23 rows (was "N/A") |
| Status | Text | Delivered, In Transit or Cancelled | |
| Days_To_Deliver | Whole number | Delivered_Date minus Ship_Date | Null if no delivery date. Negative for the 6 flagged rows |
| Weight_kg | Decimal | Parcel weight in kilograms | Null for 10 rows (was 0 or negative) |
| Date_Error_Flag | Whole number | 1 if delivered before it was shipped, else 0 | 6 rows are 1 |
| Is_late | Whole number | 1 if delivered after the promised date, 0 if not | Null if not delivered or flagged (83 rows) |
| Days_late | Whole number | Days after the promised date, 0 if on time or early | Null if not delivered or flagged (83 rows) |
