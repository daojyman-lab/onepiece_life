"""SwiftF0 ONNX 모델에서 가중치를 꺼내 nets.js가 읽는 형식으로 저장한다. 값은 바꾸지 않는다(float32).

원본: https://pypi.org/project/swift-f0/ 0.3.0 의 swift_f0/model.onnx (MIT)
사용: pip install onnx numpy && python convert_swiftf0.py <model.onnx> <출력 폴더>
"""
import json
import sys
from pathlib import Path

import numpy as np
import onnx
from onnx import numpy_helper

graph = onnx.load(sys.argv[1]).graph
out = Path(sys.argv[2])
out.mkdir(parents=True, exist_ok=True)
const = {i.name: numpy_helper.to_array(i) for i in graph.initializer}
for n in graph.node:
    if n.op_type == "Constant":
        const[n.output[0]] = numpy_helper.to_array(n.attribute[0].t)

blob, entries = bytearray(), []


def put(name, arr):
    arr = np.ascontiguousarray(arr, dtype="<f4")
    entries.append({"name": name, "shape": list(arr.shape), "offset": len(blob)})
    blob.extend(arr.tobytes())


# 해상도가 다른 세 스펙트럼(1024, 2048, 512)의 창과 필터뱅크. 필터뱅크는 0이 아닌 곳만 담는다.
windows = [const[i] for n in graph.node if n.op_type == "Mul" for i in n.input if i in const and const[i].ndim == 1 and const[i].size in (512, 1024, 2048)]
banks = [(const[n.input[1]], const[n.input[2]]) for n in graph.node if n.op_type == "ScatterElements"]
eps = [const[n.input[1]] for n in graph.node if n.op_type == "Add" and n.input[1] in const and const[n.input[1]].ndim == 0 and 0 < const[n.input[1]] < 1e-4]
assert len(windows) == len(banks) == len(eps) == 3
for i in range(3):
    put(f"window{i}", windows[i])
    put(f"bank{i}/index", banks[i][0])
    put(f"bank{i}/value", banks[i][1])
put("eps", np.array(eps))
for i, n in enumerate(n for n in graph.node if n.op_type == "Conv"):
    kernel = const[n.input[1]]
    if kernel.ndim == 3:
        kernel = kernel[:, :, None]
    put(f"conv{i}/kernel", kernel.transpose(2, 3, 1, 0))
    put(f"conv{i}/bias", const[n.input[2]])
put("hz", next(const[n.input[0]] for n in graph.node if n.op_type == "GreaterOrEqual"))
(out / "model.bin").write_bytes(blob)
(out / "model.json").write_text(json.dumps(entries, separators=(",", ":")))
print(len(blob), "bytes")
