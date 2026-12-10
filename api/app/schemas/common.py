from pydantic import BaseModel, ConfigDict


class APIResponse(BaseModel):
    status: str = "success"
    message: str


class PaginatedResponse(BaseModel):
    total_records: int
    limit: int
    offset: int
