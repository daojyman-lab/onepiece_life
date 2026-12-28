"""Spleeter 4stems 체크포인트를 브라우저용 8비트 가중치로 바꾼다.

원본: https://github.com/deezer/spleeter/releases/download/v1.4.0/4stems.tar.gz (MIT)
사용: pip install tensorflow-cpu && python convert_spleeter.py <체크포인트 폴더> <출력 폴더>
용량의 대부분인 큰 커널만 출력 채널마다 배율을 둔 int8로, 나머지는 오차를 줄이려 float32로 저장한다.
"""
import json
import sys
from pathlib import Path

import numpy as np
import tensorflow as tf

src, out = sys.argv[1], Path(sys.argv[2])
out.mkdir(parents=True, exist_ok=True)
ckpt = tf.train.load_checkpoint(f"{src}/model")


def name(base, i):
    return base if i == 0 else f"{base}_{i}"


for n, stem in enumerate(["vocals", "drums", "bass", "other"]):
    blob, entries = bytearray(), []

    def put(key, arr, transpose=False):
        entry = {"name": key, "shape": list(arr.shape), "offset": len(blob)}
        if arr.size > 300_000:
            axis = 2 if transpose else 3  # 출력 채널 축
            other = tuple(a for a in range(4) if a != axis)
            scale = np.maximum(np.abs(arr).max(axis=other), 1e-12) / 127
            shape = [1] * 4
            shape[axis] = -1
            q = np.clip(np.round(arr / scale.reshape(shape)), -127, 127).astype(np.int8)
            entry.update(dtype="int8", scale=[float(f"{v:.7g}") for v in scale], axis=axis)
            blob.extend(q.tobytes())
        else:
            entry["dtype"] = "float32"
            blob.extend(arr.astype("<f4").tobytes())
        blob.extend(b"\0" * (-len(blob) % 4))
        entries.append(entry)

    for i in range(7):
        for part in ("kernel", "bias"):
            put(f"conv{i}/{part}", ckpt.get_tensor(f"{name('conv2d', n * 7 + i)}/{part}"))
    for i in range(6):
        for part in ("kernel", "bias"):
            put(f"up{i}/{part}", ckpt.get_tensor(f"{name('conv2d_transpose', n * 6 + i)}/{part}"), True)
    for i in range(12):
        for part in ("gamma", "beta", "moving_mean", "moving_variance"):
            put(f"bn{i}/{part}", ckpt.get_tensor(f"{name('batch_normalization', n * 12 + i)}/{part}"))
    (out / f"{stem}.bin").write_bytes(blob)
    (out / f"{stem}.json").write_text(json.dumps(entries, separators=(",", ":")))
    print(stem, len(blob))
