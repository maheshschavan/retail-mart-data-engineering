
from decimal import Decimal

from pydantic import BaseModel


class RetailSummaryResponse(BaseModel):
    total_customers: int
    total_products: int
    total_orders: int
    total_categories: int
    total_stores: int
    total_suppliers: int
    total_order_lines: int
    total_revenue: Decimal
