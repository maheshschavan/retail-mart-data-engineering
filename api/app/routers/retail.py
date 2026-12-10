
from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy import text
from sqlalchemy.orm import Session

from app.database.session import get_db
from app.schemas.category import CategoryResponse
from app.schemas.customer import (
    CustomerResponse,
    CustomerListResponse
)
from app.schemas.product import (
    ProductResponse,
    ProductListResponse
)
from app.schemas.order import (
    OrderResponse,
    OrderListResponse
)
from app.schemas.summary import RetailSummaryResponse


from app.dependencies.auth import get_current_client

router = APIRouter(
    prefix="/api/v1",
    tags=["Retail Data"],
    dependencies=[Depends(get_current_client)]
)


@router.get("/categories", response_model=list[CategoryResponse])
def get_categories(
    db: Session = Depends(get_db)
):
    query = text("""
        SELECT
            category_id,
            category_name,
            created_at,
            updated_at
        FROM retail.categories
        ORDER BY category_id
    """)

    return db.execute(query).mappings().all()



@router.get(
    "/customers",
    response_model=CustomerListResponse
)
def get_customers(
    limit: int = Query(default=20, ge=1, le=100),
    offset: int = Query(default=0, ge=0),
    search: str | None = Query(default=None, max_length=150),
    db: Session = Depends(get_db)
):
    count_query = text("""
        SELECT COUNT(*)
        FROM retail.customers
        WHERE is_deleted = FALSE
          AND (
              CAST(:search AS TEXT) IS NULL
              OR customer_name ILIKE '%' || CAST(:search AS TEXT) || '%'
          )
    """)

    total_records = db.execute(
        count_query,
        {"search": search}
    ).scalar_one()

    data_query = text("""
        SELECT
            customer_id,
            customer_name,
            city,
            state,
            gender,
            created_at,
            updated_at
        FROM retail.customers
        WHERE is_deleted = FALSE
          AND (
              CAST(:search AS TEXT) IS NULL
              OR customer_name ILIKE '%' || CAST(:search AS TEXT) || '%'
          )
        ORDER BY customer_id
        LIMIT :limit OFFSET :offset
    """)

    customers = db.execute(
        data_query,
        {
            "search": search,
            "limit": limit,
            "offset": offset
        }
    ).mappings().all()

    return {
        "total_records": total_records,
        "limit": limit,
        "offset": offset,
        "data": customers
    }



@router.get(
    "/products",
    response_model=ProductListResponse
)
def get_products(
    limit: int = Query(default=20, ge=1, le=100),
    offset: int = Query(default=0, ge=0),
    category_id: int | None = Query(default=None, ge=1),
    search: str | None = Query(default=None, max_length=200),
    db: Session = Depends(get_db)
):
    filters = """
        WHERE p.is_deleted = FALSE
          AND (
              CAST(:category_id AS BIGINT) IS NULL
              OR p.category_id = CAST(:category_id AS BIGINT)
          )
          AND (
              CAST(:search AS TEXT) IS NULL
              OR p.product_name ILIKE '%' || CAST(:search AS TEXT) || '%'
              OR p.brand ILIKE '%' || CAST(:search AS TEXT) || '%'
          )
    """

    count_query = text("""
        SELECT COUNT(*)
        FROM retail.products p
    """ + filters)

    parameters = {
        "category_id": category_id,
        "search": search
    }

    total_records = db.execute(
        count_query,
        parameters
    ).scalar_one()

    data_query = text("""
        SELECT
            p.product_id,
            p.product_name,
            p.category_id,
            c.category_name,
            p.supplier_id,
            p.brand,
            p.price,
            p.cost,
            p.created_at,
            p.updated_at
        FROM retail.products p
        INNER JOIN retail.categories c
            ON p.category_id = c.category_id
    """ + filters + """
        ORDER BY p.product_id
        LIMIT :limit OFFSET :offset
    """)

    products = db.execute(
        data_query,
        {
            **parameters,
            "limit": limit,
            "offset": offset
        }
    ).mappings().all()

    return {
        "total_records": total_records,
        "limit": limit,
        "offset": offset,
        "data": products
    }


@router.get(
    "/orders",
    response_model=OrderListResponse
)
def get_orders(
    limit: int = Query(default=20, ge=1, le=100),
    offset: int = Query(default=0, ge=0),
    customer_id: int | None = Query(default=None, ge=1),
    order_status: str | None = Query(default=None, max_length=30),
    db: Session = Depends(get_db)
):
    filters = """
        WHERE is_deleted = FALSE
          AND (
              CAST(:customer_id AS BIGINT) IS NULL
              OR customer_id = CAST(:customer_id AS BIGINT)
          )
          AND (
              CAST(:order_status AS VARCHAR(30)) IS NULL
              OR order_status = CAST(:order_status AS VARCHAR(30))
          )
    """

    parameters = {
        "customer_id": customer_id,
        "order_status": order_status
    }

    count_query = text("""
        SELECT COUNT(*)
        FROM retail.orders
    """ + filters)

    total_records = db.execute(
        count_query,
        parameters
    ).scalar_one()

    data_query = text("""
        SELECT
            order_id,
            customer_id,
            store_id,
            order_date,
            order_status,
            total_amount,
            created_at,
            updated_at
        FROM retail.orders
    """ + filters + """
        ORDER BY order_id DESC
        LIMIT :limit OFFSET :offset
    """)

    orders = db.execute(
        data_query,
        {
            **parameters,
            "limit": limit,
            "offset": offset
        }
    ).mappings().all()

    return {
        "total_records": total_records,
        "limit": limit,
        "offset": offset,
        "data": orders
    }


@router.get(
    "/summary",
    response_model=RetailSummaryResponse
)
def get_retail_summary(
    db: Session = Depends(get_db)
):
    query = text("""
        SELECT
            (
                SELECT COUNT(*)
                FROM retail.customers
                WHERE is_deleted = FALSE
            ) AS total_customers,

            (
                SELECT COUNT(*)
                FROM retail.products
                WHERE is_deleted = FALSE
            ) AS total_products,

            (
                SELECT COUNT(*)
                FROM retail.orders
                WHERE is_deleted = FALSE
            ) AS total_orders,

            (
                SELECT COUNT(*)
                FROM retail.categories
            ) AS total_categories,

            (
                SELECT COUNT(*)
                FROM retail.stores
                WHERE is_active = TRUE
            ) AS total_stores,

            (
                SELECT COUNT(*)
                FROM retail.suppliers
                WHERE is_deleted = FALSE
            ) AS total_suppliers,

            (
                SELECT COUNT(*)
                FROM retail.order_details od
                INNER JOIN retail.orders o
                    ON od.order_id = o.order_id
                WHERE o.is_deleted = FALSE
            ) AS total_order_lines,

            (
                SELECT COALESCE(SUM(total_amount), 0)
                FROM retail.orders
                WHERE is_deleted = FALSE
                  AND order_status = 'Delivered'
            ) AS total_revenue
    """)

    result = db.execute(query).mappings().one()

    return result
