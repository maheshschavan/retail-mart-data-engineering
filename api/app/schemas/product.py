
from datetime import datetime
from decimal import Decimal

from pydantic import BaseModel, ConfigDict


class ProductResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    product_id: int
    product_name: str
    category_id: int
    category_name: str
    supplier_id: int
    brand: str | None = None
    price: Decimal
    cost: Decimal
    created_at: datetime
    updated_at: datetime


class ProductListResponse(BaseModel):
    total_records: int
    limit: int
    offset: int
    data: list[ProductResponse]
