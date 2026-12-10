
import pandas as pd
import numpy as np
from faker import Faker


def generate_products(
    count=5000,
    category_count=20,
    supplier_count=500,
    seed=42
):
    Faker.seed(seed)
    fake = Faker("en_IN")
    rng = np.random.default_rng(seed)

    records = []

    for product_id in range(1, count + 1):
        price = round(
            float(rng.uniform(50, 50000)),
            2
        )

        cost = round(
            price * float(rng.uniform(0.45, 0.85)),
            2
        )

        records.append({
            "product_id": product_id,
            "product_name": fake.catch_phrase(),
            "category_id": int(
                rng.integers(1, category_count + 1)
            ),
            "supplier_id": int(
                rng.integers(1, supplier_count + 1)
            ),
            "brand": fake.company(),
            "price": price,
            "cost": cost,
            "updated_at": fake.date_time_between(
                start_date="-1y",
                end_date="now"
            ),
            "is_deleted": False
        })

    return pd.DataFrame(records)


if __name__ == "__main__":
    df = generate_products()

    df.to_csv(
        "data-generation/output/products.csv",
        index=False
    )

    print(f"Generated {len(df)} products")
    print(df.head())
    print("\nProduct data types:")
    print(df.dtypes)
