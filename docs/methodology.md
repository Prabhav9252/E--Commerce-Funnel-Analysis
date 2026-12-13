# Methodology

## 1. Data
Synthetic data from `src/generate_data.py`. At each stage a user continues with a fixed probability (Add to Cart 70%, Checkout 50%, Purchase 30%) or leaves. Device, region, channel and category are random picks; purchase value is uniform between $200 and $2,000.

## 2. Cleaning and checks
- 0 null values, 0 duplicate rows.
- `Timestamp` converted to datetime; date, hour, weekday and week number extracted.
- 10,000 unique users and 10,000 unique sessions (one session per user).

## 3. Session-level table
Event data has several rows per session, so it is collapsed to one row per session: first/last timestamp (for duration), the list of events, the first row's device/region/channel/category, the revenue, and **the deepest funnel stage reached**.

## 4. Funnel logic
A session that reached Checkout also passed Browse and Add to Cart, so each stage counts sessions that reached **at least** that stage:

```
Add to Cart = sessions whose deepest stage is Add to Cart, Checkout or Purchase
Checkout    = sessions whose deepest stage is Checkout or Purchase
Purchase    = sessions whose deepest stage is Purchase
```

- **Conversion rate** = stage sessions ÷ Browse sessions.
- **Drop-off rate** = 1 − stage sessions ÷ *previous* stage sessions (`shift(1)` in pandas, `LAG()` in SQL). Comparing to the previous stage, not to Browse, is what makes it a stage-to-stage drop-off.

## 5. Segment analysis
For channel, region, device and category: sessions, purchases, conversion rate, revenue and AOV. A chi-square test checks whether differences between segments are bigger than chance.

## 6. Time analysis
Daily and hourly sessions and conversion rate, based on session start time.

## 7. Revenue what-if
`abandoned checkouts × 10% win-back × average order value` = 2,444 × 0.10 × $1,089 ≈ $266K. The 10% is an assumption, not a measured recovery rate.

## 8. Validation
The SQL in `sql/funnel_queries.sql` reproduces the notebook's funnel, KPIs, channel table and what-if figure exactly.
