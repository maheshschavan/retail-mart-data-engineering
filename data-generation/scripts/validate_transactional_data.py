
from pathlib import Path
import pandas as pd


OUTPUT_DIR = (
    Path(__file__).resolve().parents[2]
    / "data-generation"
    / "output"
)


def load_table(name):
    return pd.read_csv(OUTPUT_DIR / f"{name}.csv")


def main():
    orders = load_table("orders")
    details = load_table("order_details")
    payments = load_table("payments")
    inventory = load_table("inventory")
    returns = load_table("returns")

    customers = load_table("customers")
    products = load_table("products")
    stores = load_table("stores")

    print("\nTRANSACTIONAL ROW COUNTS")

    for name, df in {
        "orders": orders,
        "order_details": details,
        "payments": payments,
        "inventory": inventory,
        "returns": returns
    }.items():
        print(f"{name}: {len(df):,}")

    print("\nPRIMARY KEY CHECKS")

    primary_keys = {
        "orders": (orders, "order_id"),
        "order_details": (details, "order_detail_id"),
        "payments": (payments, "payment_id"),
        "inventory": (inventory, "inventory_id"),
        "returns": (returns, "return_id")
    }

    for name, (df, column) in primary_keys.items():
        print(
            f"{name} duplicate IDs:",
            df[column].duplicated().sum()
        )

    print("\nFOREIGN KEY CHECKS")

    foreign_keys = [
        ("order customer IDs", orders.customer_id, customers.customer_id),
        ("order store IDs", orders.store_id, stores.store_id),
        ("detail order IDs", details.order_id, orders.order_id),
        ("detail product IDs", details.product_id, products.product_id),
        ("payment order IDs", payments.order_id, orders.order_id),
        ("inventory store IDs", inventory.store_id, stores.store_id),
        ("inventory product IDs", inventory.product_id, products.product_id),
        ("return detail IDs", returns.order_detail_id, details.order_detail_id)
    ]

    for name, child, parent in foreign_keys:
        print(f"Invalid {name}:", (~child.isin(parent)).sum())

    print("\nBUSINESS RULE CHECKS")

    return_check = returns.merge(
        details[["order_detail_id", "quantity"]],
        on="order_detail_id",
        how="left"
    )

    print(
        "Invalid return quantities:",
        (
            (return_check.return_quantity <= 0)
            | (return_check.return_quantity > return_check.quantity)
        ).sum()
    )

    print(
        "Invalid order detail quantities:",
        (details.quantity <= 0).sum()
    )

    print(
        "Negative inventory:",
        (inventory.stock_quantity < 0).sum()
    )

    print(
        "Negative payment amounts:",
        (payments.payment_amount < 0).sum()
    )

    calculated_totals = (
        details.groupby("order_id")["line_total"]
        .sum()
        .reindex(orders.order_id)
        .reset_index(drop=True)
    )

    recorded_totals = orders["total_amount"].reset_index(drop=True)

    print(
        "Order total mismatches:",
        (~calculated_totals.round(2).eq(recorded_totals.round(2))).sum()
    )

    print("\nVALIDATION COMPLETED")


if __name__ == "__main__":
    main()
