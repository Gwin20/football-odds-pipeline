import os, json, datetime as dt
import requests, boto3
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

def upload(data):
    now = dt.datetime.now(dt.timezone.utc)
    key = f"raw/odds/soccer_epl/dt={now:%Y-%m-%d}/{now:%H-%M-%S}.json"
    boto3.client("s3").put_object(
        Bucket=os.environ["S3_BUCKET"],
        Key=key,
        Body=json.dumps(data),
        ContentType="application/json",
    )
    print(f"Uploaded {len(data)} matches to s3://{os.environ['S3_BUCKET']}/{key}")

if __name__ == "__main__":
    upload(fetch())