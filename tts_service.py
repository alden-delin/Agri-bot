import os
import base64
import logging
import requests
from schemas import SupportedLanguage
from dotenv import load_dotenv

load_dotenv()

logger = logging.getLogger(__name__)

GOOGLE_API_KEY = os.getenv("GOOGLE_API_KEY")

if not GOOGLE_API_KEY:
    raise EnvironmentError("GOOGLE_API_KEY is not set in .env")

# Different native voice per language
VOICE_MAP = {
    SupportedLanguage.English:   {"languageCode": "en-IN", "name": "en-IN-Wavenet-D"},
    SupportedLanguage.Hindi:     {"languageCode": "hi-IN", "name": "hi-IN-Wavenet-D"},
    SupportedLanguage.Malayalam: {"languageCode": "ml-IN", "name": "ml-IN-Wavenet-A"},
    SupportedLanguage.Tamil:     {"languageCode": "ta-IN", "name": "ta-IN-Wavenet-D"},
    SupportedLanguage.Kannada:   {"languageCode": "kn-IN", "name": "kn-IN-Wavenet-A"},
    SupportedLanguage.Telugu:    {"languageCode": "te-IN", "name": "te-IN-Wavenet-D"},
}


def text_to_speech(text: str, language: SupportedLanguage) -> bytes:
    """Convert text to MP3 audio bytes using Google Text-to-Speech API."""

    if not text:
        raise ValueError("No text provided for TTS")

    voice = VOICE_MAP.get(language, VOICE_MAP[SupportedLanguage.English])
    logger.info("TTS request | language=%s | voice=%s", language, voice["name"])

    url = f"https://texttospeech.googleapis.com/v1/text:synthesize?key={GOOGLE_API_KEY}"

    payload = {
        "input": {
            "text": text
        },
        "voice": {
            "languageCode": voice["languageCode"],
            "name": voice["name"],
        },
        "audioConfig": {
            "audioEncoding": "MP3",
            "speakingRate": 0.9,  # slightly slower for farmers to understand clearly
            "pitch": 0.0
        }
    }

    try:
        response = requests.post(url, json=payload, timeout=15)

        if response.status_code != 200:
            logger.error("Google TTS error: %s", response.text)
            raise Exception(f"TTS Error: {response.text}")

        data = response.json()
        audio_base64 = data.get("audioContent", "")

        if not audio_base64:
            raise Exception("No audio content in TTS response")

        # Decode base64 to raw MP3 bytes
        audio_bytes = base64.b64decode(audio_base64)
        logger.info("TTS success | bytes=%d", len(audio_bytes))

        return audio_bytes

    except requests.RequestException as e:
        logger.error("TTS request failed: %s", str(e))
        raise Exception(f"TTS request failed: {str(e)}")