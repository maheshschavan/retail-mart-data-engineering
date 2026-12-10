
import pandas as pd
from faker import Faker


def generate_suppliers(count=500, seed=42):
    Faker.seed(seed)
    fake = Faker("en_IN")

    records = []

    for supplier_id in range(1, count + 1):
        records.append({
            "supplier_id": supplier_id,
            "supplier_name": fake.company(),
            "city": fake.city()
        })

    return pd.DataFrame(records)


if __name__ == "__main__":
    df = generate_suppliers()

    df.to_csv(
        "data-generation/output/suppliers.csv",
        index=False
    )

    print(f"Generated {len(df)} suppliers")
    print(df.head())
