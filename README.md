# Tata 1mg Business Analysis — SQL + Power BI

An end-to-end analysis of Tata 1mg's medicine orders and lab bookings (Jan 2025 – Oct 2026) using **MySQL** for analysis and **Power BI** for dashboarding. The project covers 29,998 medicine orders and 11,565 lab bookings, and includes a full root-cause investigation into a monthly revenue decline.

## Dashboard

### Page 1 — Business Overview
![Business Overview](screenshots/overview.png)

### Page 2 — Medicine Performance
![Medicine Performance](screenshots/medicine.png)

### Page 3 — Lab Performance
![Lab Performance](screenshots/lab.png)

## Key Findings

**Medicine business**
- Delivered medicine revenue of **₹3.26 crore** from 27,904 delivered orders (93.02% delivery rate), with an average order value of **₹1,168.70**.
- Monthly revenue grew from ₹11.94 lakh (Jan 2025) to ₹18.97 lakh (Oct 2026).
- **Root-cause investigation — September 2026 revenue decline (-6.02%):**
  - Sales volume fell only **0.41%**, so volume was not the cause.
  - Average selling price (ASP) fell **5.62%** (₹316.45 → ₹298.65).
  - Individual product prices were unchanged, ruling out price cuts.
  - Quantified product-mix impact was **-₹17.82**, almost exactly matching the actual ASP decline of **-₹17.80** — proving the decline was driven by a shift in product sales mix (lower-priced products gaining share), not pricing.
  - Out-of-stock-affected orders also doubled, from 2.12% to 4.13% of delivered orders.

**Lab business**
- **87.83%** of 11,565 lab bookings were collected; 6.21% missed and 5.97% rescheduled.
- Delhi has the highest booking volume (2,188), followed by Bengaluru (1,598) and Mumbai (1,432) — the top 3 cities contribute ~45% of bookings.
- Malaria Antigen (83.73%) and Full Body Checkup Basic (83.96%) have the lowest collection rates.
- **Full Body Checkup Basic in Bengaluru on Fridays** is the weakest spot — only **53.85%** collected. Drill-downs by phlebotomist, weekday, test and time slot showed the problem is specific to this test and day, not one phlebotomist.

## Tools & Skills

- **MySQL** — CTEs, window functions (LAG), joins, conditional aggregation, product-mix impact quantification
- **Power BI** — data modelling, DAX measures, date table, slicers, KPI cards, combo/bar/donut charts
- **Business analysis** — hypothesis-driven root-cause investigation, KPI definition, recommendations

## Project Files

| File | Description |
|---|---|
| [`sql/tata1mg_queries.sql`](sql/tata1mg_queries.sql) | All 20 SQL queries (10 medicine tasks + 10 lab tasks) |
| [`powerbi/tata1mg_dax_measures.dax`](powerbi/tata1mg_dax_measures.dax) | All DAX measures and the DimDate calculated table |
| [`powerbi/dashboard.pdf`](powerbi/dashboard.pdf) | Exported 3-page Power BI dashboard |
| [`report/Tata_1mg_Project_Findings.pdf`](report/Tata_1mg_Project_Findings.pdf) | Full findings report with queries, results and recommendations |
| [`screenshots/`](screenshots/) | Dashboard page screenshots |

## Recommendations

- Monitor product-level quantity share and ASP monthly to catch unfavourable mix shifts early.
- Strengthen inventory planning to reduce out-of-stock-affected orders.
- Fix the Bengaluru Friday Full Body Checkup Basic collection problem (rostering, slot capacity, reminders).
- Improve Delhi's collection rate (86.38%) given its high booking volume.

---

**Arsh Bhimani** · [GitHub](https://github.com/ArshBhimani) · [LinkedIn](https://www.linkedin.com/in/arsh-bhimani-7ab829223/) · [Portfolio](https://arshbhimani.github.io)
