# 풍경 타일

섬 풍경(`src/ui/vista/`)이 쓰는 타일이다. Kenney(www.kenney.nl)의 [Pixel Platformer](https://kenney.nl/assets/pixel-platformer) 묶음이며 CC0(퍼블릭 도메인)이다. 출처 표기는 의무가 아니지만 남겨 둔다.

| 파일 | 원본 | 내용 |
|---|---|---|
| `kenney-pixel-platformer.png` | `Tilemap/tilemap_packed.png` (18×18px, 20×9칸, 간격 없음) | 풀 · 모래 · 눈 덮인 땅, 흙, 물, 나무, 잔교 널, 팻말, 울타리, 문, 깃발, 상자, 풀꽃, 구름 |

- 라이선스: Creative Commons Zero, CC0 — http://creativecommons.org/publicdomain/zero/1.0/
- 칸 번호는 `src/ui/vista/tiles.ts`에 이름을 붙여 둔다. 새 타일을 쓰려면 거기에 먼저 이름을 단다.
- 집 · 배 · 산 · 날씨(눈 · 꽃잎 · 거품)는 이 묶음에 없어서 `src/ui/vista/drawVista.ts`가 코드로 그린다 (인물 도트처럼).
