# Interview guide (for me)

## 30-second pitch
"I built a funnel analysis on 10,000 simulated shopping sessions. I generated the data in Python, cleaned it in pandas, and measured how many people drop at each step from browsing to buying. The biggest leak was checkout: 69% of people who reached it didn't buy. I sized that as roughly $266K if we won back 10% of them, cross-checked the numbers in SQL, and built a Power BI dashboard for it."

## Key terms in plain words
| Term | Plain meaning |
|---|---|
| Funnel | The steps a shopper goes through: browse, add to cart, checkout, buy. |
| Conversion rate | Out of everyone who started, how many reached this step. 1,080 of 10,000 bought = 10.8%. |
| Drop-off rate | Out of the people at the *previous* step, how many didn't make it to this one. |
| AOV | Average order value: total revenue ÷ number of orders. |
| Bounce | A session that never ended in a purchase. |

## Questions I should expect

**Why synthetic data?** I wanted a clean dataset I could control and share publicly. The funnel shape is by design, so the value is in the method; the same code works on real event data.

**How did you count each stage?** Each session gets the deepest stage it reached. A session that purchased also passed the earlier stages, so a stage counts everyone who reached it *or went further*.

**How is drop-off different from conversion?** Conversion compares a stage to the start (Browse). Drop-off compares it to the previous stage. Checkout converts at 35% of Browse, but 69% of checkout sessions drop before buying.

**Where does $266K come from?** 2,444 abandoned checkouts × 10% win-back × $1,089 average order. The 10% is an assumption, so it's a what-if, not a forecast.

**Do the channel or region differences matter?** No. The spread is about one point and a chi-square test says it's not significant (p = 0.58–0.80). That's expected because the generator assigns them randomly. On real data I'd test it before moving budget.

**What are the weaknesses?** Synthetic data; device, region and channel change mid-session; one session per user so no retention analysis; daily swings are within normal random variation. (All in `docs/limitations.md`.)

**What would you do with real data?** Break checkout into sub-steps (address, payment method, payment failure), add retention analysis, and A/B test a checkout fix against the 10% assumption.

**Show me this in SQL.** `sql/funnel_queries.sql`: group events by session with `MAX(CASE …)` to get each session's deepest stage, count sessions that reached each stage, and use `LAG()` for the stage-to-stage drop-off.

## If asked "did you build this yourself?"
Be straight: "I followed a guided tutorial for the structure, then ran the analysis myself, fixed issues I found, added the SQL cross-check and the statistical test, and documented the limits." Then be ready to walk through any cell in the notebook.
