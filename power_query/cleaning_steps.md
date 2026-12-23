# Power Query cleaning steps (Dataflow Gen2)

Steps in the order they make sense. The exact step names are in the Applied steps screenshot (`screenshots/06_applied_steps_and_lakehouse_destination.png`).

## Source

1. Get data, Lakehouse connector, `lh_SupplyChain`, Files, `supply_chain_deliveries_raw.csv`.

## Structure

2. Home, Remove rows, Remove top rows: `1` (the title row).
3. Transform, Use first row as headers.
4. Dates are read as day/month/year. Check a few rows against the raw file.

## Duplicates

5. Select all columns, Remove duplicates. Row count goes from 1,015 to 1,000.

## Text clean-up

6. Carrier: Trim, Clean, Capitalise each word, then Replace values for each short or odd name. Tick **Match entire cell contents** each time, so a name that already contains the text is not changed twice. Result: 4 carriers.
7. Destination_State: Trim, Clean, UPPERCASE, then Replace values (whole cell) for each full name:

| Find | Replace with |
|---|---|
| NEW SOUTH WALES | NSW |
| VICTORIA | VIC |
| QUEENSLAND | QLD |
| SOUTH AUSTRALIA | SA |
| WESTERN AUSTRALIA | WA |
| TASMANIA | TAS |
| NORTHERN TERRITORY | NT |
| AUSTRALIAN CAPITAL TERRITORY | ACT |

Result: 8 state codes.

8. Service_Level: Replace values, find `null`, replace with `Unknown`, whole cell.

## Numbers

9. Freight_Cost_AUD: Replace values, find `$`, replace with nothing (not a whole-cell match). Then replace `N/A` with `null` (whole cell). Then change type to Decimal number. Check Keep errors returns 0 rows.
10. Weight_kg: custom column `Weight_kg_clean`:

```
if [Weight_kg] <= 0 then null else [Weight_kg]
```

Change type to Decimal number, remove the old column, rename to `Weight_kg`.

## New columns

11. `Days_To_Deliver` (Whole number):

```
Duration.Days([Delivered_Date] - [Ship_Date])
```

12. `Date_Error_Flag` (Whole number). The null check comes first because comparing a blank date returns null, and an `if` on null raises an error:

```
if [Days_To_Deliver] = null then 0 else if [Days_To_Deliver] < 0 then 1 else 0
```

13. `Is_late` (Whole number):

```
if [Delivered_Date] = null or [Date_Error_Flag] = 1 then null else if [Delivered_Date] > [Promised_Date] then 1 else 0
```

14. `Days_late` (Whole number). `Number.Max` does not exist in Power Query, so `List.Max` of a list is used:

```
if [Delivered_Date] = null or [Date_Error_Flag] = 1 then null else List.Max({0, Duration.Days([Delivered_Date] - [Promised_Date])})
```

## Publish

15. Rename the query `fact_Deliveries`.
16. Data destination: Lakehouse, `lh_SupplyChain`, new table `fact_Deliveries`, update method Replace. Every column needs a type (a column of type "Any" cannot be loaded).
17. Save and run. Check the table in the Lakehouse, then run `sql/checks.sql`.

## Checking tips

- Use typed rule filters (Number filters, Text filters) for counts. The column profile and the ticked filter list only read part of the data.
- Filter steps stack. Delete each one before trying the next.
- Group by is the reliable way to confirm the number of distinct carriers and states.
