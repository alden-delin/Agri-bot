import os
import requests
import base64
import logging
from schemas import SupportedLanguage
from dotenv import load_dotenv

load_dotenv()

logger = logging.getLogger(__name__)

GOOGLE_API_KEY = os.getenv("GOOGLE_API_KEY")

if not GOOGLE_API_KEY:
    raise EnvironmentError("GOOGLE_API_KEY is not set in .env")

LANGUAGE_CODE_MAP = {
    SupportedLanguage.English: "en-IN",
    SupportedLanguage.Hindi: "hi-IN",
    SupportedLanguage.Malayalam: "ml-IN",
    SupportedLanguage.Tamil: "ta-IN",
    SupportedLanguage.Kannada: "kn-IN",
    SupportedLanguage.Telugu: "te-IN",
}


def speech_to_text(audio_bytes: bytes, language: SupportedLanguage) -> dict:
    """Convert audio bytes to text using Google Speech-to-Text API."""

    if not audio_bytes:
        return {"transcript": "", "error": "No audio received"}

    language_code = LANGUAGE_CODE_MAP.get(language, "en-IN")
    logger.info("STT request | language=%s | code=%s", language, language_code)

    # Encode audio to base64
    audio_base64 = base64.b64encode(audio_bytes).decode("utf-8")

    url = f"https://speech.googleapis.com/v1/speech:recognize?key={GOOGLE_API_KEY}"

    payload = {
        "config": {
            "encoding": "MP3",
            "languageCode": language_code,
            "enableAutomaticPunctuation": True,
            "useEnhanced": True,        # better accuracy
            "model": "phone_call",      # good for mobile + noisy environments
        },
        "audio": {
            "content": audio_base64
        }
    }

    try:
        response = requests.post(url, json=payload, timeout=15)

        if response.status_code != 200:
            logger.error("Google STT error: %s", response.text)
            return {"transcript": "", "error": f"STT Error: {response.text}"}

        data = response.json()

        # Extract transcript
        results = data.get("results", [])

        if not results:
            return {"transcript": "", "error": "Could not understand audio, please try again"}

        transcript = results[0]["alternatives"][0]["transcript"]
        confidence = results[0]["alternatives"][0].get("confidence", None)

        logger.info("Transcript: %s | Confidence: %s", transcript, confidence)

        return {"transcript": transcript, "confidence": confidence, "error": None}

    except requests.RequestException as e:
        logger.error("STT request failed: %s", str(e))
        return {"transcript": "", "error": str(e)}