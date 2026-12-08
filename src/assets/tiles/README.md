# 지도 타일

섬 지도(`src/ui/map/`)가 쓰는 16×16 타일 묶음이다. 모두 Kenney(www.kenney.nl)가 만든 CC0(퍼블릭 도메인) 자료다. 출처 표기는 의무가 아니지만 남겨 둔다.

| 파일 | 원본 | 내용 |
|---|---|---|
| `kenney-tiny-town.png` | [Tiny Town 1.1](https://kenney.nl/assets/tiny-town)의 `Tilemap/tilemap_packed.png` (12×11칸) | 풀밭, 흙길, 나무, 집 지붕 · 벽 · 문, 울타리, 성벽 |
| `kenney-rpg-urban.png` | [RPG Urban Pack 1.0](https://kenney.nl/assets/rpg-urban-pack)의 `Tilemap/tilemap_packed.png` (27×18칸) | 돌 광장, 돌로 두른 부두 물, 가로등, 상자 · 벤치 |
| `kenney-roguelike-sea.png` | [Roguelike RPG Pack](https://kenney.nl/assets/roguelike-rpg-pack)의 `roguelikeSheet_transparent.png`에서 일곱 칸만 잘라 붙임 (7×1칸) | 바닷물 두 가지, 모래, 나무 바닥(잔교), 돌 바닥 |

- 원본은 칸 사이 간격이 없는 `packed` 판을 그대로 썼다. Roguelike 시트만 간격 1px 원본(57×31칸)에서 `(0,0) (1,0) (8,0) (5,2) (6,2) (5,3) (9,0)` 칸을 잘랐다.
- 라이선스: Creative Commons Zero, CC0 — http://creativecommons.org/publicdomain/zero/1.0/
- 칸 번호는 `src/ui/map/tiles.ts`에 이름을 붙여 둔다. 새 타일을 쓰려면 거기에 먼저 이름을 단다.
- 픽셀 크기를 16px로 맞춰 두었다. 다른 묶음을 섞을 때도 16px 판을 고른다.
