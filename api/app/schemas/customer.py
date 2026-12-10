
from datetime import datetime

from pydantic import BaseModel, ConfigDict


class CustomerResponse(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    customer_id: int
    customer_name: str
    city: str | None = None
    state: str | None = None
    gender: str | None = None
    created_at: datetime
    updated_at: datetime


class CustomerListResponse(BaseModel):
    total_records: int
    limit: int
    offset: int
    data: list[CustomerResponse]
