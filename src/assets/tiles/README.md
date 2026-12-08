# 지도 타일

섬 지도(`src/ui/map/`)가 쓰는 타일이다. Kenney(www.kenney.nl)의 [Pixel Platformer](https://kenney.nl/assets/pixel-platformer) 묶음이며 CC0(퍼블릭 도메인)이다. 출처 표기는 의무가 아니지만 남겨 둔다.

| 파일 | 원본 | 내용 |
|---|---|---|
| `kenney-pixel-platformer.png` | `Tilemap/tilemap_packed.png` (18×18px, 20×9칸, 간격 없음) | 풀 · 모래 · 눈 덮인 땅, 흙, 물, 나무, 잔교 널, 팻말, 울타리, 문, 깃발, 상자, 풀꽃, 구름 |
| `kenney-pixel-platformer-backgrounds.png` | `Tilemap/tilemap-backgrounds_packed.png` (24×24px, 8×3칸) | 하늘 · 먼 산 · 땅 배경 (눈 · 사막 · 초록 세 가지) |

- 라이선스: Creative Commons Zero, CC0 — http://creativecommons.org/publicdomain/zero/1.0/
- 칸 번호는 `src/ui/map/tiles.ts`에 이름을 붙여 둔다. 새 타일을 쓰려면 거기에 먼저 이름을 단다.
- 집과 해군 기지 담벼락은 이 묶음에 없어서 `src/ui/map/drawMap.ts`가 코드로 그린다 (인물 도트처럼).
