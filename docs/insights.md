# Insights and recommendations

## What the data shows
1. **Checkout → Purchase is the steepest drop (69.4%).** Of 3,524 sessions that reached checkout, 2,444 did not buy. Earlier stages lose 29.4% (Browse → Cart) and 50.1% (Cart → Checkout).
2. **Overall conversion is 10.80%** (1,080 orders), with $1,176,405.78 revenue and a $1,089.26 average order value.
3. **Segment differences are small.** Channel, region, device and category conversion all fall between 10.2% and 11.4%, and a chi-square test finds no significant difference (p = 0.58–0.80).
4. **Daily and hourly swings are consistent with chance.** With about 330 sessions a day, a daily conversion range of 6.3–14.9% is within normal random variation, so it is not used for recommendations.

## Recommendations (in order of impact)
1. **Fix the checkout step first.** Audit the payment flow: fewer form fields, more payment options, visible delivery costs and trust signals. This is the largest single leak.
2. **Run a cart-recovery campaign** (email or push reminder) for abandoned checkouts. At a 10% win-back and a $1,089 order, that is about $266K; each extra 1 point of win-back is about $26.6K.
3. **Don't re-allocate budget on this data.** Channel and region gaps are not significant. Re-test on real data before shifting spend.
4. **Measure properly on real data.** Track checkout sub-steps (address, payment method, payment failure) to find *why* people leave.

## What I would do next with real data
- Break checkout into sub-steps and add payment-failure reasons.
- Add retention and repeat-purchase analysis (this dataset has one session per user, so it cannot be done here).
- A/B test the checkout redesign and measure the real uplift against the 10% assumption.
