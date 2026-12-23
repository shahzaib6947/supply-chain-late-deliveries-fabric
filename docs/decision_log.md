# Decision log

Every cleaning choice changes the results. This log records the choice, the reason, and what a wrong choice would have done.

| Date | Decision | Why | What a wrong choice would do |
|---|---|---|---|
| 22/12/2026 | Remove 15 exact duplicate rows (1,015 to 1,000) | The same shipment counted twice inflates volumes, costs and late counts | Totals and the late rate would be overstated |
| 22/12/2026 | Carrier: trim, clean, capitalise, then replace short or odd names with one name each (whole-cell replace only) | One carrier written many ways splits its results | A partial replace made "Redback Transport Transport" and a fifth carrier, which would split the late rate |
| 22/12/2026 | Destination_State: uppercase, then replace full names with the 8 state codes | Charts and joins need one code per state | 24 state spellings would give 24 bars and split the totals |
| 22/12/2026 | Freight_Cost_AUD: remove "$", set "N/A" to null (23 rows), change type to decimal | Unknown cost is not zero. Text cannot be averaged | A 0 would lower the average cost per delivery. Text blocks all maths |
| 22/12/2026 | Service_Level blanks (35) set to "Unknown", not a guess | A guessed Standard or Express could change the figures for a service level, and a business could act on them. 3.5% is too many to guess | A guess would mix Express rows into Standard and shift late rates |
| 22/12/2026 | Weight_kg of 0 or less (10 rows) set to null, rows kept | A parcel cannot weigh 0 or less. The rows still have good dates and costs | Removing them would lose valid deliveries. Keeping the bad weights would distort average weight |
| 23/12/2026 | The 6 delivered-before-shipped rows are flagged, not removed | Removing them can change the data. Flagging keeps them visible and lets reports exclude them | Keeping them unflagged would count them as on time. Removing them would shift totals |
| 23/12/2026 | Carrier short names kept: "Redback" and "Wattle Exp" (raw: Redback Transport, Wattle Express). Four carriers in total | Owner's choice. Each carrier now has one name only | Mixed names would split a carrier's late rate. The README and charts must use the same short names |
| 23/12/2026 | `Is_late` is null if there is no delivery date or the row is flagged. `Days_late` is the days after the promised date, 0 if on time or early | Undelivered and impossible rows must not count as on time. Early arrivals must not pull the average delay down | Using 0 for blanks would inflate on-time deliveries. Negative days would hide lateness |
| 23/12/2026 | Check: 239 late, 678 on time, 83 null, 0 rows with errors. Late rate 239 / 917 = 26.1% | Counts match the answer key and the T-SQL check | |

## Lessons

- The column profile and the ticked filter list read only part of the data. They missed the 6 bad dates. Typed rule filters and the row count read every row, so they were used for all final counts.
- Count a problem before fixing it. A fix removes the evidence.
