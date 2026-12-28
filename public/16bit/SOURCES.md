# 16비트 음악 변환기의 외부 자료

| 위치 | 출처 | 라이선스 | 바꾼 점 |
|---|---|---|---|
| `models/spleeter/` | [Spleeter 4stems v1.4.0](https://github.com/deezer/spleeter/releases/tag/v1.4.0), Deezer SA | MIT (`models/spleeter/LICENSE`) | `tools/16bit/convert_spleeter.py`로 큰 커널만 8비트로 줄임. 공식 예제곡에서 원본 출력 대비 오차 약 −42dB |
| `models/basic-pitch/` | [@spotify/basic-pitch 1.0.1](https://github.com/spotify/basic-pitch-ts), Spotify AB | Apache-2.0 (`models/basic-pitch/LICENSE`) | 없음. `engine.js`의 `polyphonic`은 이 패키지의 음표 생성 방식을 옮긴 것 |
| `models/swift-f0/` | [swift-f0 0.3.0](https://github.com/lars76/swift-f0), Lars Nieradzik | MIT (`models/swift-f0/LICENSE`) | `tools/16bit/convert_swiftf0.py`로 가중치만 꺼냄. 계산은 `nets.js`의 `melody`와 `engine.js`의 `multiSpectra`로 옮김 |
| `vendor/` | [TensorFlow.js 4.22.0](https://github.com/tensorflow/tfjs), Google LLC | Apache-2.0 (`vendor/LICENSE`) | 소스맵 주석만 제거 |

가상악기와 드럼 소리는 코드로 합성한다. 상용 게임에서 추출한 샘플은 쓰지 않는다.
