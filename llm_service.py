import os
import logging
from openai import OpenAI
from dotenv import load_dotenv
from weather_service import get_weather
from rag_service import fetch_url_content
from session_manager import get_history, add_message

load_dotenv()

if not os.getenv("OPENAI_API_KEY"):
    raise EnvironmentError("OPENAI_API_KEY is not set in .env")

client = OpenAI(api_key=os.getenv("OPENAI_API_KEY"))

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

AGRICULTURE_URLS = [
    "https://www.agriindiatoday.in/",
    "https://www.agriwelfare.gov.in/",
]

SYSTEM_PROMPT = """
You are AgroBot, an intelligent agriculture assistant for farmers.

You will ALWAYS receive real-time weather data.
You MUST use the weather information to answer.
Do NOT ask the user for weather.
Give direct, practical farming advice.
Keep language simple.
Always respond in the language specified by the user.

IMPORTANT:
If you are confident in your answer, respond normally.
If you are NOT confident or do not have enough information, respond with exactly: NEED_MORE_INFO
Nothing else, just NEED_MORE_INFO.
"""

SYSTEM_PROMPT_WITH_RAG = """
You are AgroBot, an intelligent agriculture assistant for farmers.

You will ALWAYS receive real-time weather data and additional reference content from agriculture websites.
You MUST use both the weather information and the reference content to answer.
Do NOT ask the user for weather.
Give direct, practical farming advice.
Keep language simple.
Always respond in the language specified by the user.
"""


def format_weather_block(weather: dict) -> str:
    if "error" in weather:
        return f"Weather unavailable: {weather['error']}"

    current = weather["current"]
    forecast = weather["forecast"]

    forecast_lines = "\n".join([
        f"  Day {i+1}: Max {f['max_temp']}°C, Min {f['min_temp']}°C, Rain Chance {f['rain_probability']}%"
        for i, f in enumerate(forecast)
    ])

    return (
        f"Current Conditions:\n"
        f"  Temperature: {current['temperature']}°C\n"
        f"  Condition: {current['condition']}\n"
        f"  Wind Speed: {current['wind_speed']} km/h\n"
        f"  Humidity: {current['humidity']}%\n\n"
        f"3-Day Forecast:\n{forecast_lines}"
    )


def fetch_rag_content(question: str) -> str:
    logger.info("Fetching RAG content from %d URLs", len(AGRICULTURE_URLS))
    combined = ""
    for url in AGRICULTURE_URLS:
        content = fetch_url_content(url)
        if content:
            combined += f"\n\n--- Source: {url} ---\n{content}"
    return combined.strip()


def call_openai(system: str, messages: list) -> str:
    """Reusable OpenAI call with full message history."""
    response = client.chat.completions.create(
        model="gpt-4o-mini",
        messages=[{"role": "system", "content": system}] + messages,
        temperature=0.2
    )
    return response.choices[0].message.content.strip()


def get_chat_response(
    message: str,
    language: str,
    device_id: str,          
    latitude=None,
    longitude=None
) -> str:
    logger.info("New request | device=%s | lat=%s, lon=%s", device_id, latitude, longitude)

    # Step 1: Build weather block
    weather_block = "No weather data available."
    if latitude is not None and longitude is not None:
        raw_weather = get_weather(latitude, longitude)
        weather_block = format_weather_block(raw_weather)

    # Step 2: Build current user message with weather injected
    user_message = f"""Language: {language}

WEATHER DATA:
{weather_block}

Farmer Question:
{message}

IMPORTANT:
Use the weather data above in your answer.
If you are not confident, respond with exactly: NEED_MORE_INFO
"""

    # Step 3: Add user message to history
    add_message(device_id, "user", user_message)

    # Step 4: First attempt — without RAG
    history = get_history(device_id)
    logger.info("Calling OpenAI (attempt 1 - no RAG)")
    answer = call_openai(SYSTEM_PROMPT, history)

    # Step 5: If not confident, fetch RAG and try again
    if answer.strip() == "NEED_MORE_INFO":
        logger.info("OpenAI not confident, fetching RAG content...")
        rag_content = fetch_rag_content(message)

        if rag_content:
            # Replace last user message with RAG enriched version
            rag_message = f"""Language: {language}

WEATHER DATA:
{weather_block}

REFERENCE CONTENT FROM AGRICULTURE WEBSITES:
{rag_content}

Farmer Question:
{message}

IMPORTANT:
Use the weather data and reference content above to answer.
"""
            history[-1] = {"role": "user", "content": rag_message}
            logger.info("Calling OpenAI (attempt 2 - with RAG)")
            answer = call_openai(SYSTEM_PROMPT_WITH_RAG, history)
        else:
            logger.warning("RAG content empty, falling back to generic response")
            answer = "I'm sorry, I don't have enough information to answer that question right now. Please consult your local agriculture officer."

    # Step 6: Save assistant reply to history
    add_message(device_id, "assistant", answer)

    logger.info("Final answer: %s", answer)
    return answer