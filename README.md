# Supply Chain Late Deliveries: Stage 1, Clean the Data

I took a messy delivery file, cleaned it in Power Query Online (Microsoft Fabric), and checked the result with T-SQL.

> **Learning project on invented data.** The dataset was created for practice, with realistic mistakes planted in it. It is not real company data, and nothing here is a real business result.

## The question

**Which routes and carriers cause late deliveries, and what do they cost?**

You cannot trust a late-delivery rate if the data under it is messy. So stage 1 is about making the data trustworthy. The answer to the question comes in the next stages.

## At a glance

| | |
|---|---|
| Starting point | 1,015 rows, 12 columns, with errors |
| End point | 1,000 clean rows, 16 columns, in a Fabric Lakehouse |
| Problems fixed | 9 types |
| Late rate on this practice data | **26.1%** (239 late out of 917 usable delivered shipments) |

## What was wrong, and what I did

| Problem | How many | What I did |
|---|---|---|
| Duplicate shipments | 15 | Removed them |
| Carrier names typed many ways (4 carriers, 14 spellings) | 117 rows | Made one name per carrier |
| State names typed many ways (8 states, 24 spellings) | 77 rows | Made one code per state |
| Freight cost with a "$" sign stored as text | 49 rows | Removed the sign, made it a number |
| Freight cost of "N/A" | 23 rows | Left blank, not zero |
| Weight of zero or less | 10 rows | Left blank, kept the row |
| Blank service level | 35 rows | Labelled "Unknown" |
| Delivered before it was shipped | 6 rows | Flagged, not deleted |
| Title row above the headers | 1 row | Removed it |

Every choice, and what a wrong choice would have done, is in the [decision log](docs/decision_log.md).

## Before and after

**Before:** the column profile shows the mess.

![Column profile before cleaning](screenshots/02_before_cleaning_column_profile.png)

**The hidden problem:** 6 deliveries are dated before they were shipped. The column profile did not show them. I found them with a typed filter.

![Six deliveries dated before shipping](screenshots/03_six_deliveries_before_shipping.png)

**After:** the same columns once cleaned.

![Column quality after cleaning](screenshots/05_after_cleaning_column_quality.png)

**Proof:** a T-SQL check on the Lakehouse table matches the counts I expected.

![T-SQL check of late deliveries](screenshots/09_tsql_check_is_late_counts.png)

## The new columns

| Column | Meaning |
|---|---|
| `Days_To_Deliver` | Days from ship date to delivered date |
| `Date_Error_Flag` | 1 if the delivery was dated before shipping |
| `Is_late` | 1 late, 0 on time, blank if not delivered or flagged |
| `Days_late` | Days after the promised date (0 if on time) |

Results from the Lakehouse: 239 late, 678 on time, 83 blank (77 not yet delivered and 6 flagged).

## Tools

- Microsoft Fabric (trial): Dataflow Gen2 (Power Query Online) and a Lakehouse
- Power Query M for the new columns
- T-SQL for the checks
- Claude, for planning and reviewing the steps

## What is in this repository

| Folder | What it holds |
|---|---|
| [data](data) | The raw CSV and the clean CSV |
| [docs](docs) | Decision log and data dictionary |
| [power_query](power_query) | The cleaning steps and formulas |
| [sql](sql) | The T-SQL checks |
| [screenshots](screenshots) | A picture of each step |

## How I used AI

- Claude created the invented dataset, suggested the cleaning steps and reviewed my work.
- I checked every count twice: with a typed filter in Power Query, then with T-SQL.
- Claude got one function name wrong (`Number.Max`; the right one is `List.Max`). The column profile also missed the 6 bad dates until I tested them myself.
- Only invented data was shared with AI. No personal, client or employer data.

## Limits

- The data is invented, so the 26.1% late rate says nothing about any real carrier.
- The late rate leaves out 77 undelivered shipments and 6 flagged rows.
- Two carrier names were shortened: "Redback" and "Wattle Exp".

## Next stages

1. Model the data in Power BI.
2. Write DAX measures: late percentage, average delay, cost per delivery, cost of late deliveries.
3. Build the report: late deliveries by route and carrier, and what they cost.
