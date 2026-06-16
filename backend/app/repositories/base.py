import math
from dataclasses import dataclass
from typing import Generic, TypeVar

from sqlalchemy import Select, func, select
from sqlalchemy.orm import Session

T = TypeVar("T")


@dataclass
class PageResult(Generic[T]):
    items: list[T]
    total: int
    page: int
    size: int
    pages: int


def paginate(
    db: Session,
    stmt: Select[tuple[T]],
    page: int,
    size: int,
) -> PageResult[T]:
    page = max(page, 1)
    size = min(max(size, 1), 100)

    count_stmt = select(func.count()).select_from(stmt.subquery())
    total = db.scalar(count_stmt) or 0

    items = list(db.scalars(stmt.offset((page - 1) * size).limit(size)).all())
    pages = math.ceil(total / size) if total > 0 else 0

    return PageResult(
        items=items,
        total=total,
        page=page,
        size=size,
        pages=pages,
    )
