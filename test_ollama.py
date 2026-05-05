#!/usr/bin/env python3
"""Quick smoke-test for a locally running Ollama instance."""

import json
import sys
import urllib.request
import urllib.error

OLLAMA_URL = "http://localhost:11434"
MODEL = "tinyllama"
PROMPT = "Say hello and tell me what model you are in one sentence."


def check_server():
    try:
        with urllib.request.urlopen(f"{OLLAMA_URL}/api/tags", timeout=5) as r:
            data = json.loads(r.read())
        models = [m["name"] for m in data.get("models", [])]
        print(f"[OK] Ollama server is running. Available models: {models or 'none'}")
        return models
    except urllib.error.URLError as e:
        print(f"[FAIL] Cannot reach Ollama at {OLLAMA_URL}: {e}")
        sys.exit(1)


def run_inference(model: str, prompt: str) -> str:
    payload = json.dumps({"model": model, "prompt": prompt, "stream": False}).encode()
    req = urllib.request.Request(
        f"{OLLAMA_URL}/api/generate",
        data=payload,
        headers={"Content-Type": "application/json"},
    )
    with urllib.request.urlopen(req, timeout=60) as r:
        return json.loads(r.read())["response"].strip()


def main():
    print("=== Ollama local setup test ===\n")

    models = check_server()

    if MODEL not in models and f"{MODEL}:latest" not in models:
        print(f"[WARN] Model '{MODEL}' not found. Run: ollama pull {MODEL}")
        sys.exit(1)

    print(f"[OK] Model '{MODEL}' is available.\n")
    print(f"Prompt: {PROMPT}")
    print("Running inference...")

    response = run_inference(MODEL, PROMPT)
    print(f"\nResponse: {response}\n")
    print("[PASS] Ollama is set up and working correctly.")


if __name__ == "__main__":
    main()
