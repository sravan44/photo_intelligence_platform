"""
Minimal FastAPI stub for image embeddings (1536-d). Replace with a real vision model in production.
"""

import hashlib
import math
import random

from fastapi import FastAPI, File, UploadFile

app = FastAPI(title="Photo Intelligence ML", version="0.1.0")

DIM = 1536


def _pseudo_vector(seed: bytes) -> list[float]:
    rng = random.Random(int.from_bytes(seed[:8], "big"))
    vec = [rng.gauss(0, 1) for _ in range(DIM)]
    norm = math.sqrt(sum(x * x for x in vec)) or 1.0
    return [x / norm for x in vec]


@app.get("/health")
def health():
    return {"status": "ok"}


@app.post("/embed")
async def embed(file: UploadFile = File(...)):
    data = await file.read()
    seed = hashlib.sha256(data).digest()
    vector = _pseudo_vector(seed)
    return {"vector": vector, "meta": {"dimensions": DIM, "seed": seed.hex()[:16]}}
