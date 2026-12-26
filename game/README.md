# 항해록 Godot 시험판

Godot 4.4.1에서 이 폴더의 `project.godot`를 가져온 뒤 F5로 실행합니다. 저장 데이터와 엔진, Windows 실행 파일은 포함하지 않습니다.

## 그래픽

[출처 및 사용 조건](art/SOURCES.md)에 따라 Ninja Adventure의 CC0 그래픽을 포함했습니다. Cainos 원본을 설치하지 않아도 기본 게임은 실행할 수 있습니다. 일부 소품과 아이콘이 생략되며, 전체 그래픽 테스트와 Windows 빌드에는 다음 파일이 필요합니다.

- [Pixel Art Top Down Basic](https://cainos.itch.io/pixel-art-top-down-basic)에서 `TX Plant with Shadow.png`와 `TX Props with Shadow.png`를 `art/terrain/`에 넣습니다.
- [Pixel Art Icon Pack RPG](https://cainos.itch.io/pixel-art-icon-pack-rpg)의 개별 PNG를 `art/icons/`에 넣습니다. 필요한 파일명은 Arrow, Axe, Beer, Book, Bow, Bread, Chest, Fish Steak, Golden Coin, Golden Sword, Hammer, Heart, Iron Helmet, Iron Shield, Iron Sword, Knife, Map, Red Potion, Scroll, Skull, Torch, Wooden Staff입니다.

## 확인

이 폴더에서 `godot --headless --script test_life.gd --quit-after 120`으로 유년기부터 결말까지의 자동 시험을 실행합니다. Windows용 전체 시험 스크립트는 저장소 루트의 `tools/verify-godot.ps1`이며, 엔진 콘솔 실행 파일을 `game/.engine/`에서 찾습니다.
