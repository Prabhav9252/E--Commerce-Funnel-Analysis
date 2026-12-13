# Power BI dashboard

`Funnel_Dashboard.pbix` is a 3-page report built on `data/raw/funnel_analysis_data.csv`.

| Page | Contents |
|---|---|
| 1. Executive overview | KPI cards, funnel chart, drop-off by stage, 4 slicers (date, region, device, channel) |
| 2. Drop-off diagnostics | Device and channel breakdowns (treemap), conversion trend |
| 3. Customer behaviour | Product-category performance, session trend |

The report uses 15+ DAX measures, including `Sessions`, `Total browse`, `Total Add to cart`, `Total checkout`, `Total Purchase`, `Conversion Rate`, `Drop Off Rate` and `Bounce Rate`.

## Open it
Open `Funnel_Dashboard.pbix` in Power BI Desktop. If it asks for the data source, point it at `data/raw/funnel_analysis_data.csv`.

## Screenshots
Add page screenshots here and link them from the main README:

```
dashboard/screenshots/page1_overview.png
dashboard/screenshots/page2_diagnostics.png
dashboard/screenshots/page3_behaviour.png
```

## Check before publishing
- Bounce rate should be defined **per session** (a session that never purchased), which gives 89.2%. The raw `Bounce_Flag` column gives about 80% if counted per row.
- Every user has a single session, so a "returning users %" measure will be 0%. Remove it or note why.
