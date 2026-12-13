# Data dictionary

`data/raw/funnel_analysis_data.csv`: 21,663 rows, 10 columns, one row per funnel event. No nulls, no duplicate rows.

| Column | Type | Description |
|---|---|---|
| `User_ID` | text | Unique user (`USR00001` … `USR10000`). Each user has exactly one session. |
| `Session_ID` | text | Unique session (`SES00001` … `SES10000`). |
| `Event` | text | Funnel stage: `Browse`, `Add to Cart`, `Checkout` or `Purchase`. |
| `Timestamp` | datetime | When the event happened (1–31 Oct 2025). Events in a session are 2–5 minutes apart. |
| `Device` | text | `Mobile`, `Desktop` or `Tablet`. |
| `Region` | text | `North`, `South`, `East` or `West`. |
| `Channel` | text | Acquisition channel: `Google Ads`, `Organic`, `Email` or `Social Media`. |
| `Product_Category` | text | `Electronics`, `Fashion`, `Home`, `Beauty` or `Sports`. |
| `Revenue` | number | Order value in $ (200–2,000). Non-zero only on `Purchase` rows. |
| `Bounce_Flag` | text | `No` for every row of a session that purchased, `Yes` otherwise. |

## Derived fields (created in the notebook)

| Field | Meaning |
|---|---|
| `Max_Funnel_Stage` | Deepest stage a session reached. |
| `Session_Duration_Min` | Last event time minus first event time, in minutes. |
| `Conversion_Rate` | Sessions reaching a stage ÷ sessions that browsed × 100. |
| `Drop_Off_Rate` | 1 − sessions at this stage ÷ sessions at the **previous** stage. |
| `AOV` | Total revenue ÷ number of purchases. |
| `Bounce rate` | Share of sessions that never purchased (89.2%). |
