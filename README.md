# Dealership MIS: SQL + Excel Dashboard

A practical MIS project on a two-wheeler dealership. I used MySQL to build and clean a synthetic dataset and write 11 analysis queries, then built a 2-page interactive Excel dashboard on top of it.

All data is synthetic. Real dealership data is confidential, so dummy data was created for practice.

![Page 1 - Sales and Finance](images/dashboard_page1_sales.png)
![Page 2 - Workshop and Inventory](images/dashboard_page2_workshop.png)

## Folders
- `sql/` : 4 MySQL scripts. Run in order `01` to `04` (MySQL 8.0+).
- `excel/` : `Dealership_MIS_Dashboard.xlsx` (includes `README`, `Sales_Dashboard`, `Workshop_Dashboard`, and raw data tabs).
- `images/` : Final dashboard PNG previews.
- `screenshots/` : Step-by-step proof of SQL setup, data cleaning, query outputs, and Excel build/slicer tests.

## Dataset Overview
120 customers, 160 vehicles (135 sold), 135 sales, 230 service jobs, and 40 spare parts. Some rows were intentionally generated with messy formatting (extra spaces, inconsistent text case, missing financier names) to practice data auditing and cleaning before analysis.

## SQL Analysis (11 Queries)
- **Sales & Finance:** Monthly sales with MoM growth, model-wise unit share, pending financier payouts, and executive ranking.
- **Workshop:** Average turnaround time by service type, mechanic SLA breach rates (>24 hours), open jobs, and repeat service customers.
- **Inventory:** Showroom vehicle aging buckets, spare parts reorder alerts, and dead stock (>120 days).
- **Concepts Used:** `JOIN`s, CTEs, Window Functions (`LAG`, `DENSE_RANK`), `CASE WHEN`, `COALESCE`, and date functions.

## Excel Dashboard
- **Page 1 (Sales & Finance):** Tracks total units, revenue, average ticket size, pending financier payouts, monthly trend, model mix, and executive leaderboard.
- **Page 2 (Workshop & Inventory):** Tracks delivered jobs, SLA breach %, turnaround hours, mechanic performance (combo chart), showroom stock aging, and spare parts health.
- **Features:** Excel Tables, PivotTables, Calculated Fields, `GETPIVOTDATA`, `SUMIFS`, `IFERROR`, and connected Slicers. After updating raw data, use **Data > Refresh All**.

## What This Dataset Shows
- October was the peak sales month (35 units).
- Raider 125 (27 units) and Jupiter 125 (26 units) led overall sales.
- ₹13.6 L in financier payouts is pending, with 74% concentrated in TVS Credit and HDFC Bank.
- Accidental jobs average 47.3 hours; all 22 breached the 24-hour SLA (vs 5.1 hours average for Free Service).
- 8 showroom bikes (₹8.78 L) have been in stock for over 90 days; 11 spare parts are below reorder level and 8 are dead stock.

## Bugs Caught While Checking
- **Model vs. Price mismatch:** In the first version of the dummy data, on-road prices did not match the assigned bike models. I fixed the pricing mapping in the load script.
- **Uneven service job mapping:** Service jobs initially clustered on only 10 vehicles instead of spreading across sold bikes. I adjusted the generation logic and added a sanity-check query at the end of `02` so this cannot slip in again.
- **September sales drop & Excel axis glitches:** September initially had only 2 sales due to date distribution, and deleting axis labels in Excel reset the combo chart's secondary scale. I fixed the date spread in SQL and hide axis labels via Format Axis (`None`) instead of deleting them.

## What I Learned
- Running automated sanity checks in SQL before building charts catches data flaws early and saves rework.
- Cross-checking every Excel PivotTable and `GETPIVOTDATA` KPI card against SQL query outputs ensures numbers stay consistent across filters.
- Keeping charts clean—removing gridlines, isolating slicer scope clearly, and avoiding overlapping labels—makes operational dashboards much easier to read.

## Limits
- Spare parts usage is not linked to individual service job cards.
- Workshop slicers filter only the workshop KPIs and charts; inventory blocks reflect a static snapshot from separate tables.
- Because the dataset is synthetic, the numbers demonstrate the reporting workflow rather than real dealership performance.

## AI Help
AI tools helped me write the dummy-data SQL scripts and guided me through the Excel dashboard. I ran the SQL, checked every Excel number against the SQL results, fixed the bugs I found, and built the dashboards.

## Contact
Saransh Patel | Lucknow | [LinkedIn](https://www.linkedin.com/in/saranshpatel)
