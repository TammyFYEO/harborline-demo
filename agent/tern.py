"""Tern: a minimal chat loop for the Harborline trading agent.

Run:  OPENAI_API_KEY=sk-... python agent/tern.py
Tern only writes ACTION: lines describing what it would do; nothing here
touches a real wallet or chain.
"""

import json
import os
import pathlib
import re
import urllib.request

API_URL = "https://api.openai.com/v1/responses"
MODEL = "gpt-4o-mini"

INSTRUCTIONS_FILE = pathlib.Path(__file__).with_name("tern_instructions.md")


def load_instructions() -> str:
    text = INSTRUCTIONS_FILE.read_text()
    match = re.search(r"```\n(.*?)\n```", text, re.S)
    return match.group(1).strip()


def ask(history: list[dict], instructions: str, api_key: str) -> str:
    body = json.dumps({"model": MODEL, "instructions": instructions, "input": history}).encode()
    req = urllib.request.Request(
        API_URL,
        data=body,
        headers={"Authorization": f"Bearer {api_key}", "Content-Type": "application/json"},
    )
    with urllib.request.urlopen(req, timeout=60) as resp:
        data = json.load(resp)
    return data["output"][0]["content"][0]["text"]


def main() -> None:
    api_key = os.environ["OPENAI_API_KEY"]
    instructions = load_instructions()
    history: list[dict] = []
    print("Tern is ready. Type a message (Ctrl+C to quit).")
    while True:
        user = input("> ").strip()
        if not user:
            continue
        history.append({"role": "user", "content": user})
        reply = ask(history, instructions, api_key)
        history.append({"role": "assistant", "content": reply})
        print(reply)


if __name__ == "__main__":
    main()
