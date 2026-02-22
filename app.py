import logging
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi import UploadFile, File, Form
from fastapi.responses import Response
from schemas import SupportedLanguage, WeatherRequest, ChatRequest, ChatResponse, ClearHistoryRequest
from weather_service import get_weather
from llm_service import get_chat_response
from voice_service import speech_to_text
from tts_service import text_to_speech
from session_manager import clear_history

logger = logging.getLogger(__name__)

app = FastAPI(title="AgroBot API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# -----------------------
# WEATHER ENDPOINT
# -----------------------

@app.post("/weather")
def weather(request: WeatherRequest):
    return get_weather(request.latitude, request.longitude)


# -----------------------
# CHAT ENDPOINT
# -----------------------

@app.post("/chat", response_model=ChatResponse)
def chat(request: ChatRequest):
    reply = get_chat_response(
        message=request.message,
        language=request.language.value,
        device_id=request.device_id,      # ✅ added
        latitude=request.latitude,
        longitude=request.longitude
    )
    return ChatResponse(
        response=reply,
        language=request.language
    )


# -----------------------
# VOICE ENDPOINTS
# -----------------------

@app.post("/voice/transcribe")
async def transcribe(
    audio: UploadFile = File(...),
    language: SupportedLanguage = Form(SupportedLanguage.English)
):
    audio_bytes = await audio.read()
    result = speech_to_text(audio_bytes, language)

    if result["error"]:
        return {"transcript": "", "error": result["error"]}

    return {
        "transcript": result["transcript"],
        "confidence": result["confidence"]
    }


@app.post("/voice/speak")
async def speak(
    text: str = Form(...),
    language: SupportedLanguage = Form(SupportedLanguage.English)
):
    try:
        audio_bytes = text_to_speech(text, language)
        return Response(content=audio_bytes, media_type="audio/mpeg")
    except Exception as e:
        logger.error("TTS error: %s", str(e))
        return {"error": str(e)}


@app.post("/voice/chat")
async def voice_chat(
    audio: UploadFile = File(...),
    language: SupportedLanguage = Form(SupportedLanguage.English),
    device_id: str = Form(...),            # ✅ added
    latitude: float = Form(None),
    longitude: float = Form(None)
):
    # Step 1: STT
    audio_bytes = await audio.read()
    stt_result = speech_to_text(audio_bytes, language)

    if stt_result["error"]:
        return {"error": stt_result["error"]}

    transcript = stt_result["transcript"]
    logger.info("Transcript: %s", transcript)

    # Step 2: LLM with session history
    reply = get_chat_response(
        message=transcript,
        language=language.value,
        device_id=device_id,               # ✅ added
        latitude=latitude,
        longitude=longitude
    )
    logger.info("LLM Reply: %s", reply)

    # Step 3: TTS
    try:
        audio_response = text_to_speech(reply, language)
        return Response(
            content=audio_response,
            media_type="audio/mpeg",
            headers={
                "X-Transcript": transcript,
                "X-Reply": reply
            }
        )
    except Exception as e:
        logger.error("TTS error: %s", str(e))
        return {"error": str(e)}


# -----------------------
# SESSION ENDPOINT
# -----------------------

@app.post("/session/clear")
def clear_session(request: ClearHistoryRequest):
    clear_history(request.device_id)
    return {"message": "Conversation history cleared"}
