# Limitations

Being upfront about these is part of the analysis.

1. **Synthetic data.** The funnel shape comes from probabilities set in the generator. The project demonstrates method and reporting, not real customer behaviour.
2. **Attributes change within a session.** The generator re-picks device, region, channel and category for every event, so in about 80–88% of multi-event sessions these values differ between rows. The analysis takes each session's *first* (Browse) row. Real data would have one value per session.
3. **No segment effects by construction.** Because attributes are random, segment differences are noise. Statistical tests confirm it (p = 0.58–0.80). Differences are reported, not acted on.
4. **One session per user.** There are no repeat visits, so retention and returning-user metrics are not meaningful.
5. **The $266K is a what-if.** The 10% win-back rate is an assumption; real campaigns could do better or worse.
6. **Short window, small daily samples.** 31 days and about 330 sessions per day make daily and hourly percentages noisy.
7. **Reference CSV is unseeded.** Regenerating the data gives slightly different numbers.
