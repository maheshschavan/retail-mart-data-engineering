
import pandas as pd

CATEGORIES = [
    "Electronics",
    "Fashion",
    "Groceries",
    "Home Appliances",
    "Furniture",
    "Beauty",
    "Personal Care",
    "Sports",
    "Books",
    "Toys",
    "Footwear",
    "Kitchen",
    "Automotive",
    "Stationery",
    "Jewellery",
    "Baby Products",
    "Pet Supplies",
    "Health",
    "Accessories",
    "Garden"
]


def generate_categories():
    return pd.DataFrame({
        "category_id": range(1, len(CATEGORIES) + 1),
        "category_name": CATEGORIES
    })


if __name__ == "__main__":
    df = generate_categories()

    df.to_csv(
        "data-generation/output/categories.csv",
        index=False
    )

    print(f"Generated {len(df)} categories")
    print(df.head())
