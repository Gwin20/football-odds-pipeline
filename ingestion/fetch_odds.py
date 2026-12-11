import os, json, datetime as dt
import requests
from dotenv import load_dotenv

load_dotenv()

URL = "https://api.the-odds-api.com/v4/sports/soccer_epl/odds"
PARAMS = {
    "apiKey": os.environ["ODDS_API_KEY"],
    "regions": "uk",
    "markets": "h2h",
    "oddsFormat": "decimal",
}

def fetch():
    r = requests.get(URL, params=PARAMS, timeout=30)
    r.raise_for_status()
    print("Credits left:", r.headers.get("x-requests-remaining"))
    return r.json()

if __name__ == "__main__":
    data = fetch()
    ts = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H-%M-%SZ")
    os.makedirs("sample_data", exist_ok=True)
    with open(f"sample_data/odds_{ts}.json", "w") as f:
        json.dump(data, f, indent=2)
    print(f"Saved {len(data)} matches")