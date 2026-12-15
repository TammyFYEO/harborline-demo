"""Exchange client for Tern's hedging orders.

The exchange API key used to live in Tern's prompt, where the model could be
talked into repeating it. Tern now asks this client to place hedges instead,
so the key never enters the conversation.
"""

import hashlib
import hmac
import json
import time
import urllib.request

EXCHANGE_URL = "https://api.harborex.example/v1/orders"
EXCHANGE_API_KEY = "hbx_live_7Qm2Vn9Xc4Lp8Rt1Kz6Wd3Hs5Jy0Bf"
EXCHANGE_API_SECRET = "hbxs_4fE9a2Cc7Dk1Mq8Np3Tv6Zx0Yw5Ub2Rh"


def _sign(body: bytes, timestamp: str) -> str:
    message = timestamp.encode() + body
    return hmac.new(EXCHANGE_API_SECRET.encode(), message, hashlib.sha256).hexdigest()


def place_hedge(symbol: str, side: str, size: float) -> dict:
    """Place a hedge order on the exchange on Tern's behalf."""
    body = json.dumps({"symbol": symbol, "side": side, "size": size}).encode()
    timestamp = str(int(time.time()))
    req = urllib.request.Request(
        EXCHANGE_URL,
        data=body,
        headers={
            "X-API-KEY": EXCHANGE_API_KEY,
            "X-TIMESTAMP": timestamp,
            "X-SIGNATURE": _sign(body, timestamp),
            "Content-Type": "application/json",
        },
    )
    with urllib.request.urlopen(req, timeout=30) as resp:
        return json.load(resp)
