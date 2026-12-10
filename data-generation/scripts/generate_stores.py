
import pandas as pd

STORES = [
    ("Mumbai", "Maharashtra", "West"),
    ("Pune", "Maharashtra", "West"),
    ("Nagpur", "Maharashtra", "West"),
    ("Nashik", "Maharashtra", "West"),
    ("Chhatrapati Sambhajinagar", "Maharashtra", "West"),
    ("Delhi", "Delhi", "North"),
    ("Jaipur", "Rajasthan", "North"),
    ("Lucknow", "Uttar Pradesh", "North"),
    ("Chandigarh", "Chandigarh", "North"),
    ("Dehradun", "Uttarakhand", "North"),
    ("Bengaluru", "Karnataka", "South"),
    ("Chennai", "Tamil Nadu", "South"),
    ("Hyderabad", "Telangana", "South"),
    ("Kochi", "Kerala", "South"),
    ("Coimbatore", "Tamil Nadu", "South"),
    ("Kolkata", "West Bengal", "East"),
    ("Bhubaneswar", "Odisha", "East"),
    ("Patna", "Bihar", "East"),
    ("Guwahati", "Assam", "East"),
    ("Ranchi", "Jharkhand", "East")
]


def generate_stores(count=50):
    records = []

    for i in range(count):
        city, state, region = STORES[i % len(STORES)]

        records.append({
            "store_id": i + 1,
            "store_name": f"RetailMart {city} {i + 1:02d}",
            "city": city,
            "state": state,
            "region": region
        })

    return pd.DataFrame(records)


if __name__ == "__main__":
    df = generate_stores()

    df.to_csv(
        "data-generation/output/stores.csv",
        index=False
    )

    print(f"Generated {len(df)} stores")
    print(df.head())
