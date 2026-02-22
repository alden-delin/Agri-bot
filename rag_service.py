import requests
from bs4 import BeautifulSoup

def fetch_url_content(url: str) -> str:
    try:
        response = requests.get(url, timeout=10)
        soup = BeautifulSoup(response.text, "html.parser")

        # Remove scripts & styles
        for script in soup(["script", "style"]):
            script.decompose()

        text = soup.get_text(separator=" ", strip=True)

        # Limit text size to avoid token overflow
        return text[:8000]

    except Exception:
        return ""