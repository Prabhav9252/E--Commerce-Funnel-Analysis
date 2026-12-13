"""
Generate a synthetic e-commerce funnel dataset.

10,000 users move through Browse -> Add to Cart -> Checkout -> Purchase.
At each stage a user continues with a fixed probability, otherwise they drop off.

Usage:
    python src/generate_data.py                    # random data
    python src/generate_data.py --seed 42          # reproducible data
    python src/generate_data.py --out my_file.csv

NOTE: data/raw/funnel_analysis_data.csv (the file all results in this repo are
based on) was generated WITHOUT a seed. Regenerating gives slightly different
numbers, so the default output file name below does not overwrite it.
"""
import argparse
import random
from datetime import timedelta
from pathlib import Path

import pandas as pd
from faker import Faker

STAGES = ["Browse", "Add to Cart", "Checkout", "Purchase"]
# Probability of continuing at each stage, given the user reached it
PROBABILITIES = {"Browse": 1.0, "Add to Cart": 0.7, "Checkout": 0.5, "Purchase": 0.3}

DEVICES = ["Mobile", "Desktop", "Tablet"]
REGIONS = ["North", "South", "East", "West"]
CHANNELS = ["Google Ads", "Organic", "Email", "Social Media"]
CATEGORIES = ["Electronics", "Fashion", "Home", "Beauty", "Sports"]


def generate(n_users: int = 10_000) -> pd.DataFrame:
    fake = Faker()
    rows = []
    for i in range(1, n_users + 1):
        user_id, session_id = f"USR{i:05d}", f"SES{i:05d}"
        event_time = fake.date_time_between(start_date="-30d", end_date="now")

        for stage in STAGES:
            if random.random() < PROBABILITIES[stage]:
                rows.append({
                    "User_ID": user_id,
                    "Session_ID": session_id,
                    "Event": stage,
                    "Timestamp": event_time.strftime("%Y-%m-%d %H:%M:%S"),
                    "Device": random.choice(DEVICES),
                    "Region": random.choice(REGIONS),
                    "Channel": random.choice(CHANNELS),
                    "Product_Category": random.choice(CATEGORIES),
                    "Revenue": round(random.uniform(200, 2000), 2) if stage == "Purchase" else 0,
                    "Bounce_Flag": "No" if stage == "Purchase" else "Yes",
                })
                event_time += timedelta(minutes=random.randint(2, 5))  # 2-5 min between events
            else:
                break  # user dropped off, no further stages

    df = pd.DataFrame(rows)
    # A session that purchased is not a bounce: mark ALL its rows 'No'
    buyers = df.loc[df["Event"] == "Purchase", "User_ID"]
    df.loc[df["User_ID"].isin(buyers), "Bounce_Flag"] = "No"
    return df


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawTextHelpFormatter)
    parser.add_argument("--users", type=int, default=10_000)
    parser.add_argument("--seed", type=int, default=None, help="set for reproducible data")
    parser.add_argument("--out", default="data/raw/funnel_analysis_data_regenerated.csv")
    args = parser.parse_args()

    if args.seed is not None:
        random.seed(args.seed)
        Faker.seed(args.seed)

    data = generate(args.users)
    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    data.to_csv(out, index=False)
    print(f"Generated {len(data):,} rows for {args.users:,} users -> {out}")
