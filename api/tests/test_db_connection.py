
from sqlalchemy import text

from app.database.session import engine


def test_database_connection():
    with engine.connect() as connection:
        result = connection.execute(
            text("""
                SELECT
                    current_database() AS database_name,
                    current_user AS database_user,
                    version() AS postgres_version
            """)
        )

        row = result.fetchone()

        print("Database:", row.database_name)
        print("User:", row.database_user)
        print("PostgreSQL:", row.postgres_version)

        assert row.database_name == "retailmart_db"
