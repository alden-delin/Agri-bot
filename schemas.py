from pydantic import BaseModel
from typing import Optional
from enum import Enum


class WeatherRequest(BaseModel):
    latitude: float
    longitude: float


class SupportedLanguage(str, Enum):
    English = "English"
    Hindi = "Hindi"
    Malayalam = "Malayalam"
    Tamil = "Tamil"
    Kannada = "Kannada"
    Telugu = "Telugu"


class ChatRequest(BaseModel):
    message: str
    language: SupportedLanguage
    device_id: str                    # ✅ new
    latitude: Optional[float] = None
    longitude: Optional[float] = None


class ChatResponse(BaseModel):
    response: str
    language: SupportedLanguage


class ClearHistoryRequest(BaseModel):
    device_id: str                    