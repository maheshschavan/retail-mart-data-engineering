
import pandas as pd
import numpy as np
from faker import Faker


def generate_customers(count=50000, seed=42):
    Faker.seed(seed)
    fake = Faker("en_IN")
    rng = np.random.default_rng(seed)

    records = []

    for customer_id in range(1, count + 1):
        created_at = fake.date_time_between(
            start_date="-2y",
            end_date="now"
        )

        updated_at = fake.date_time_between(
            start_date=created_at,
            end_date="now"
        )

        records.append({
            "customer_id": customer_id,
            "customer_name": fake.name(),
            "email": f"customer{customer_id}@retailmart.example",
            "phone": fake.numerify("9#########"),
            "city": fake.city(),
            "state": fake.state(),
            "gender": rng.choice(
                ["Male", "Female", "Other"],
                p=[0.49, 0.49, 0.02]
            ),
            "created_at": created_at,
            "updated_at": updated_at,
            "is_deleted": False
        })

    return pd.DataFrame(records)


if __name__ == "__main__":
    df = generate_customers()

    df.to_csv(
        "data-generation/output/customers.csv",
        index=False
    )

    print(f"Generated {len(df)} customers")
    print(df.head())
    print("\nCustomer data types:")
    print(df.dtypes)
