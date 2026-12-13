# E-commerce funnel analysis

An end-to-end funnel analysis on 10,000 simulated shopping sessions: generate the data in Python, analyse it in pandas and SQL, and report it in Excel and Power BI.

**The question:** where do shoppers drop out between browsing and buying, and what is fixing that worth?

![Overall funnel conversion rates](images/funnel_conversion_rates.png)

## Results at a glance

| Metric | Value |
|---|---|
| Sessions analysed | 10,000 (1–31 Oct 2025) |
| Overall conversion (Browse → Purchase) | **10.80%** (1,080 orders) |
| Biggest drop-off | **Checkout → Purchase: 69.4%** (2,444 of 3,524 sessions) |
| Total revenue / average order value | $1,176,405.78 / $1,089.26 |
| What-if: win back 10% of abandoned checkouts | **≈ $266K** extra revenue |

| Stage | Sessions | % of Browse | Drop-off vs previous stage |
|---|---:|---:|---:|
| Browse | 10,000 | 100.0% | n/a |
| Add to Cart | 7,059 | 70.6% | 29.4% |
| Checkout | 3,524 | 35.2% | 50.1% |
| Purchase | 1,080 | 10.8% | **69.4%** |

> **Read this first:** the data is synthetic. The stage probabilities (70% / 50% / 30%) were set in the generator, so the funnel shape is by design. The point of this project is the analysis method and the reporting, which would run unchanged on real event data. See [docs/limitations.md](docs/limitations.md).

## How it fits together

```mermaid
flowchart LR
    A[src/generate_data.py] --> B[(data/raw/funnel_analysis_data.csv)]
    B --> C[notebooks/01_funnel_analysis.ipynb]
    B --> D[sql/funnel_queries.sql]
    C --> E[reports/funnel_analysis_report.xlsx]
    C --> F[images/funnel_conversion_rates.png]
    B --> G[dashboard/Funnel_Dashboard.pbix]
```

1. **Generate:** simulate users moving through Browse → Add to Cart → Checkout → Purchase.
2. **Clean and prepare:** check nulls and duplicates, parse timestamps, build a session-level table with the deepest stage each session reached.
3. **Analyse:** funnel counts, conversion and stage-to-stage drop-off; cuts by channel, region, device, category, day and hour.
4. **Cross-check in SQL:** the same funnel in plain SQL; results match the notebook.
5. **Report:** a 7-sheet Excel workbook and a 3-page Power BI dashboard.

## Findings

- **The leak is at checkout.** 69.4% of sessions that reach checkout don't buy, the steepest drop in the funnel.
- **Sizing it:** winning back just 10% of those 2,444 abandoned checkouts at the $1,089 average order is worth about $266K. This is a what-if, not a forecast.
- **Segments barely differ.** Conversion by channel, region, device and category sits in a narrow 10.2–11.4% band, and the differences are not statistically significant (chi-square p = 0.58–0.80). The takeaway: the problem is the checkout step for everyone, not one segment.

| Cut | Highest | Lowest |
|---|---|---|
| Channel | Organic 11.19% | Email 10.20% |
| Region | South 11.25% | West 10.38% |
| Device | Desktop 11.17% | Tablet 10.38% |
| Category | Beauty 11.43% | Electronics 10.17% |

Full write-up with recommendations: [docs/insights.md](docs/insights.md).

## Repository structure

```
funnel-analysis/
├── README.md
├── requirements.txt
├── LICENSE
├── data/raw/funnel_analysis_data.csv     # reference dataset (21,663 events)
├── src/generate_data.py                  # synthetic data generator
├── notebooks/01_funnel_analysis.ipynb    # full analysis, executed, with charts
├── sql/funnel_queries.sql                # the same funnel in SQL
├── reports/funnel_analysis_report.xlsx    # 7-sheet business report
├── dashboard/                            # Power BI file and notes
├── images/                               # charts used in this README
└── docs/
    ├── data_dictionary.md
    ├── methodology.md
    ├── insights.md
    ├── limitations.md
    └── interview_guide.md
```

## Run it yourself

```bash
git clone https://github.com/<your-username>/funnel-analysis.git
cd funnel-analysis
python -m venv .venv && source .venv/bin/activate    # Windows: .venv\Scripts\activate
pip install -r requirements.txt

jupyter lab notebooks/01_funnel_analysis.ipynb       # run all cells
```

Optional: regenerate the data (`python src/generate_data.py --seed 42`). The reference CSV was generated without a seed, so a fresh file gives slightly different numbers and is saved under a different name.

To run the SQL, load the CSV into a table called `events` in SQLite, PostgreSQL or MySQL and run `sql/funnel_queries.sql`.

## Tech stack

Python (pandas, NumPy, Matplotlib, Seaborn, Plotly, Faker) · SQL · Excel (openpyxl) · Power BI (DAX) · Jupyter

## Author

**Prabhav Gupta**: [LinkedIn](https://www.linkedin.com/in/<your-handle>) · [GitHub](https://github.com/<your-username>)

Released under the [MIT License](LICENSE).
