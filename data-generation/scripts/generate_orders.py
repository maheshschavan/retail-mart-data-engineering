
from pathlib import Path

import numpy as np
import pandas as pd
import yaml


PROJECT_ROOT = Path(__file__).resolve().parents[2]
CONFIG_PATH = PROJECT_ROOT / "data-generation" / "config" / "config.yaml"
OUTPUT_DIR = PROJECT_ROOT / "data-generation" / "output"


def load_config():
    with open(CONFIG_PATH, "r", encoding="utf-8") as file:
        return yaml.safe_load(file)


def random_timestamps(rng, start_date, end_date, count):
    start = np.datetime64(start_date, "s")
    end = np.datetime64(end_date, "s")

    seconds = int((end - start) / np.timedelta64(1, "s"))

    offsets = rng.integers(0, seconds + 1, size=count)

    return pd.to_datetime(start + offsets.astype("timedelta64[s]"))


def generate_transactional_data():
    config = load_config()
    rng = np.random.default_rng(config["seed"])

    row_counts = config["row_counts"]
    start_date = config["date_range"]["start_date"]
    end_date = config["date_range"]["end_date"]

    # Load master data
    customers = pd.read_csv(OUTPUT_DIR / "customers.csv")
    products = pd.read_csv(OUTPUT_DIR / "products.csv")
    stores = pd.read_csv(OUTPUT_DIR / "stores.csv")

    customer_ids = customers["customer_id"].to_numpy()
    product_ids = products["product_id"].to_numpy()
    store_ids = stores["store_id"].to_numpy()
    product_prices = products["price"].to_numpy()

    # -------------------------------------------------
    # 1. ORDERS
    # -------------------------------------------------
    order_count = row_counts["orders"]

    order_dates = random_timestamps(
        rng, start_date, end_date, order_count
    )

    orders = pd.DataFrame({
        "order_id": np.arange(1, order_count + 1),
        "customer_id": rng.choice(customer_ids, order_count),
        "store_id": rng.choice(store_ids, order_count),
        "order_date": order_dates,
        "order_status": rng.choice(
            ["Delivered", "Processing", "Cancelled"],
            size=order_count,
            p=[0.80, 0.15, 0.05]
        ),
        "created_at": order_dates,
        "updated_at": order_dates + pd.to_timedelta(
            rng.integers(0, 6, size=order_count), unit="D"
        ),
        "is_deleted": False
    })

    # -------------------------------------------------
    # 2. ORDER DETAILS
    # -------------------------------------------------
    min_lines = row_counts["order_details_min_per_order"]
    max_lines = row_counts["order_details_max_per_order"]

    lines_per_order = rng.integers(
        min_lines, max_lines + 1, size=order_count
    )

    order_detail_order_ids = np.repeat(
        orders["order_id"].to_numpy(),
        lines_per_order
    )

    detail_count = len(order_detail_order_ids)

    selected_product_positions = rng.integers(
        0, len(product_ids), size=detail_count
    )

    selected_product_ids = product_ids[selected_product_positions]
    quantities = rng.integers(1, 6, size=detail_count)

    unit_prices = product_prices[selected_product_positions]

    discount_rates = rng.choice(
        [0.00, 0.05, 0.10, 0.15],
        size=detail_count,
        p=[0.55, 0.20, 0.20, 0.05]
    )

    discount_amounts = np.round(
        quantities * unit_prices * discount_rates, 2
    )

    order_details = pd.DataFrame({
        "order_detail_id": np.arange(1, detail_count + 1),
        "order_id": order_detail_order_ids,
        "product_id": selected_product_ids,
        "quantity": quantities,
        "unit_price": np.round(unit_prices, 2),
        "discount_amount": discount_amounts
    })

    order_details["line_total"] = np.round(
        order_details["quantity"] * order_details["unit_price"]
        - order_details["discount_amount"],
        2
    )

    # Calculate order total from its detail lines
    order_totals = (
        order_details.groupby("order_id")["line_total"]
        .sum()
        .reindex(orders["order_id"])
        .to_numpy()
    )

    orders["total_amount"] = np.round(order_totals, 2)

    # -------------------------------------------------
    # 3. PAYMENTS
    # -------------------------------------------------
    payment_count = row_counts["payments"]

    if payment_count != order_count:
        raise ValueError(
            "This initial generator expects one payment per order. "
            "Set payments equal to orders in config.yaml."
        )

    payment_status = np.where(
        orders["order_status"].to_numpy() == "Cancelled",
        "Failed",
        "Completed"
    )

    payment_amounts = np.where(
        payment_status == "Completed",
        orders["total_amount"].to_numpy(),
        0.0
    )

    payments = pd.DataFrame({
        "payment_id": np.arange(1, payment_count + 1),
        "order_id": orders["order_id"].to_numpy(),
        "payment_method": rng.choice(
            ["UPI", "Credit Card", "Debit Card", "Cash", "Net Banking"],
            size=payment_count,
            p=[0.40, 0.20, 0.15, 0.15, 0.10]
        ),
        "payment_amount": np.round(payment_amounts, 2),
        "payment_status": payment_status,
        "updated_at": orders["updated_at"].to_numpy(),
        "is_deleted": False
    })

    # -------------------------------------------------
    # 4. INVENTORY
    # -------------------------------------------------
    inventory_count = row_counts["inventory"]

    possible_combinations = len(store_ids) * len(product_ids)

    if inventory_count > possible_combinations:
        raise ValueError(
            f"Inventory count cannot exceed {possible_combinations:,} "
            "unique store-product combinations."
        )

    # Each sampled combination is unique
    combinations = rng.choice(
        possible_combinations,
        size=inventory_count,
        replace=False
    )

    store_positions = combinations // len(product_ids)
    product_positions = combinations % len(product_ids)

    inventory = pd.DataFrame({
        "inventory_id": np.arange(1, inventory_count + 1),
        "store_id": store_ids[store_positions],
        "product_id": product_ids[product_positions],
        "stock_quantity": rng.integers(
            0, 501, size=inventory_count
        ),
        "updated_at": random_timestamps(
            rng, start_date, end_date, inventory_count
        )
    })

    # -------------------------------------------------
    # 5. RETURNS
    # -------------------------------------------------
    return_count = row_counts["returns"]

    # Only delivered order lines can be returned
    delivered_order_ids = set(
        orders.loc[
            orders["order_status"] == "Delivered", "order_id"
        ]
    )

    eligible_details = order_details[
        order_details["order_id"].isin(delivered_order_ids)
    ].copy()

    if return_count > len(eligible_details):
        raise ValueError(
            "Return count exceeds the number of eligible delivered "
            "order-detail lines."
        )

    returned_details = eligible_details.sample(
        n=return_count,
        random_state=config["seed"]
    ).reset_index(drop=True)

    order_date_lookup = orders.set_index("order_id")["order_date"]

    original_order_dates = pd.to_datetime(
        returned_details["order_id"].map(order_date_lookup)
    )

    days_after_order = rng.integers(1, 31, size=return_count)

    return_dates = (
        original_order_dates
        + pd.to_timedelta(days_after_order, unit="D")
    )

    returns = pd.DataFrame({
        "return_id": np.arange(1, return_count + 1),
        "order_detail_id": returned_details["order_detail_id"],
        "return_date": return_dates,
        "return_quantity": [
            rng.integers(1, quantity + 1)
            for quantity in returned_details["quantity"]
        ],
        "return_reason": rng.choice(
            [
                "Damaged",
                "Wrong Product",
                "Quality Issue",
                "Size Issue",
                "Customer Changed Mind"
            ],
            size=return_count
        ),
        "updated_at": return_dates
    })

    # -------------------------------------------------
    # SAVE CSV FILES
    # -------------------------------------------------
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

    datasets = {
        "orders": orders,
        "order_details": order_details,
        "payments": payments,
        "inventory": inventory,
        "returns": returns
    }

    for table_name, dataframe in datasets.items():
        file_path = OUTPUT_DIR / f"{table_name}.csv"

        dataframe.to_csv(file_path, index=False)

        print(
            f"Generated {table_name}.csv: "
            f"{len(dataframe):,} rows"
        )

    print("\nAll transactional datasets generated successfully.")


if __name__ == "__main__":
    generate_transactional_data()
