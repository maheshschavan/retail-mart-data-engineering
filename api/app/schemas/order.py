
from datetime import datetime
from decimal import Decimal

from pydantic import BaseModel, ConfigDict


class OrderResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    order_id: int
    customer_id: int
    store_id: int
    order_date: datetime
    order_status: str
    total_amount: Decimal
    created_at: datetime
    updated_at: datetime


class OrderListResponse(BaseModel):
    total_records: int
    limit: int
    offset: int
    data: list[OrderResponse]
