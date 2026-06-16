from pydantic import BaseModel, EmailStr, Field

from app.models.user import UserRole
from app.schemas.common import OrmModel


class LoginRequest(BaseModel):
    email: EmailStr
    password: str = Field(min_length=1)


class UserResponse(OrmModel):
    id: int
    name: str
    email: str
    role: UserRole
    fornecedor_id: int | None = None


class TokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user: UserResponse
