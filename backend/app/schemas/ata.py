from datetime import date

from pydantic import BaseModel, Field

from app.schemas.common import OrmModel


class AtaCreate(BaseModel):
    numero_ata: str = Field(min_length=1, max_length=50)
    processo_administrativo: str = Field(min_length=1, max_length=100)
    orgao_gerenciador: str = Field(min_length=1, max_length=255)
    data_publicacao: date
    vigencia_meses: int = Field(gt=0)


class AtaUpdate(BaseModel):
    numero_ata: str | None = Field(default=None, min_length=1, max_length=50)
    processo_administrativo: str | None = Field(default=None, min_length=1, max_length=100)
    orgao_gerenciador: str | None = Field(default=None, min_length=1, max_length=255)
    data_publicacao: date | None = None
    vigencia_meses: int | None = Field(default=None, gt=0)


class AtaResponse(OrmModel):
    id: int
    numero_ata: str
    processo_administrativo: str
    orgao_gerenciador: str
    data_publicacao: date
    vigencia_meses: int
