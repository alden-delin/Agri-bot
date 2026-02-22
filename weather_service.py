import requests

def interpret_weather_code(code: int) -> str:
    weather_map = {
        0: "Clear Sky",
        1: "Mainly Clear",
        2: "Partly Cloudy",
        3: "Overcast",
        61: "Rain",
        95: "Thunderstorm"
    }
    return weather_map.get(code, "Unknown")


def get_weather(latitude: float, longitude: float):
    url = "https://api.open-meteo.com/v1/forecast"

    params = {
        "latitude": latitude,
        "longitude": longitude,
        "current_weather": True,
        "hourly": "relative_humidity_2m",
        "daily": "temperature_2m_max,temperature_2m_min,precipitation_probability_max",
        "forecast_days": 3,
        "timezone": "auto"
    }

    try:
        response = requests.get(url, params=params, timeout=10)

        if response.status_code != 200:
            return {"error": response.text}

        data = response.json()

        return {
            "current": {
                "temperature": data["current_weather"]["temperature"],
                "condition": interpret_weather_code(data["current_weather"]["weathercode"]),
                "wind_speed": data["current_weather"]["windspeed"],
                "humidity": data["hourly"]["relative_humidity_2m"][0]
            },
            "forecast": [
                {
                    "max_temp": data["daily"]["temperature_2m_max"][i],
                    "min_temp": data["daily"]["temperature_2m_min"][i],
                    "rain_probability": data["daily"]["precipitation_probability_max"][i]
                }
                for i in range(3)
            ]
        }

    except requests.RequestException as e:
        return {"error": str(e)}