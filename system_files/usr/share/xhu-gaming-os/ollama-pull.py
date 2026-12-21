#!/usr/bin/python3
"""Laddar ner en Ollama-modell och skriver ut förlopp som '@@PULL modell klart totalt'."""
import json
import sys
import time
import urllib.request

model = sys.argv[1]
body = json.dumps({"model": model, "name": model, "stream": True}).encode()
req = urllib.request.Request(
    "http://127.0.0.1:11434/api/pull",
    data=body,
    headers={"Content-Type": "application/json"},
)

layers = {}
last = 0.0
with urllib.request.urlopen(req) as resp:
    for raw in resp:
        raw = raw.strip()
        if not raw:
            continue
        d = json.loads(raw)
        if "error" in d:
            print(f"@@ERROR Kunde inte ladda ner {model}: {d['error']}", flush=True)
            sys.exit(1)
        digest = d.get("digest")
        if digest and d.get("total"):
            layers[digest] = (d.get("completed", 0), d["total"])
        done = d.get("status") == "success"
        now = time.time()
        if done or now - last > 0.5:
            c = sum(v[0] for v in layers.values())
            t = sum(v[1] for v in layers.values())
            if done and t:
                c = t
            print(f"@@PULL {model} {c} {t}", flush=True)
            last = now
        if done:
            break
print(f"{model}: klar", flush=True)
