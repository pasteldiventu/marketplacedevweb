from pydantic import BaseModel, EmailStr, Field

from app.schemas.common import OrmModel


class FornecedorCreate(BaseModel):
    cnpj: str = Field(min_length=14, max_length=18)
    razao_social: str = Field(min_length=1, max_length=255)
    telefone: str | None = Field(default=None, max_length=20)
    email: EmailStr | None = None


class FornecedorUpdate(BaseModel):
    cnpj: str | None = Field(default=None, min_length=14, max_length=18)
    razao_social: str | None = Field(default=None, min_length=1, max_length=255)
    telefone: str | None = Field(default=None, max_length=20)
    email: EmailStr | None = None


class FornecedorResponse(OrmModel):
    id: int
    cnpj: str
    razao_social: str
    telefone: str | None
    email: str | None
