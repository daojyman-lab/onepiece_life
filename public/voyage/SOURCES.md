# 항해록 그래픽 기준

### 항로와 전투 초상화

동료 100명의 원화와 생성에 사용한 문구는 `art/portrait-drafts/crew/characters/`에 있다. 이미지 생성 도구로 종족과 나이, 성격, 체격이 다른 인물을 그렸다. `art/idle/crew-designs.json`에 동료 번호별로 배정한 원화 칸과 외형을 저장했다. 영입과 명단에는 정사각형 시트를, 전투 지원 버튼에는 전투용 시트를 사용한다. 동료 번호 순서대로 52번 칸부터 151번 칸까지 대응한다.

동물형에서 인간으로 바뀐 19명과 외형을 바꾼 기존 동료 7명은 `humanCell`로 초상화를 고른다. 0~27번은 `crew-human-1.png`부터 `crew-human-4.png`까지의 원화를 쓴다. 교체된 1, 6, 14, 17, 23, 26번은 비워 뒀다. 28~31번은 `crew-retouch.png`의 미즈토라, 라로벨, 노보루모리, 테츠오자와 순이다. 같은 폴더의 텍스트 파일에 원화별 생성 문구가 있다.

동료 18명의 수정 원화는 `crew-review-1.png`와 `crew-review-2.png`에 있다. 같은 이름의 `.txt`에 생성 문구를 기록했다. `art/portrait-drafts/crew/portrait-review.mjs`에서 동료 번호별로 이 원화를 우선 적용하고 축소한 초상화의 눈을 보정한다. `art/idle/crew-portrait-marks.mjs`는 같은 번호를 사용해 동작별 머리에 얼굴과 장신구를 그린다.

`node tools/sync-crew-appearance.mjs`로 동료의 대기와 전투 동작을 갱신한다. 아래 초상화 제작 명령은 영입 정보와 전투 표시 크기가 담긴 `crew_appearance.gd`도 갱신한다.

사용자가 제공한 캐릭터 도감과 참고 그림, 기존 전투 도트를 바탕으로 이미지 생성 도구로 초상화 원화를 만들었다. 보스 6명은 `art/portrait-drafts/wanted/`의 `poster`, `square`, `battle`에 있는 첫 시안의 크기별 원본을 사용한다. 나머지 보스 14명의 원화는 `art/portrait-drafts/live/masters/`의 `east.png`, `grand.png`, `emperors.png`에 있다.
같은 폴더의 `captain-long-1.png`부터 `captain-long-5.png`까지는 긴 머리 여성 주인공의 유년기, 출항과 10개 계열의 3단계 성장 모습이다. 같은 이름의 텍스트 파일에 생성 문구가 있다. `captain-first.png`는 인물 디자인 참고용이다.

초상화는 인물별로 최대 16색으로 줄이고 디더링했다. 작은 원형 화면에 맞춘 주인공 구도는 `art/portrait-drafts/live/framing.mjs`에 있다.

주인공 전투 도트는 `art/idle/hero.mjs`와 `art/idle/captain-ink.mjs`에서 그린다. `node tools/sync-captain-art.mjs --apply`로 유년기와 출항, 10개 계열의 3단계 성장 및 변신 6종을 갱신한다. 보스의 발, 포대, 실뭉치, 비늘은 `art/icons/targets.mjs`에서 그린다. `node art/icons/build.mjs --targets-only`로 원형과 체력이 절반 이하일 때의 손상 그림을 갱신한다.

`node art/portrait-drafts/live/build.mjs --manifest`로 수배서 192×128, 명단 64×64, 전투와 항해 상단 46×46 시트와 `portrait_index.gd`, 배포용 해시를 갱신한다. 변신 중에는 해당 형태의 전투 그림을 사용한다.

### 전투 카드

`cards/combat.png`는 192×72 픽셀의 전투 카드 그림을 한 줄에 21개씩 담은 시트다. 기존 도안을 바탕으로 OpenAI 이미지 생성 도구로 그린 만화풍 원화에 장면별 24색 팔레트와 4×4 베이어 디더링을 적용했다. 원화와 배치 정보는 `art/cards/cel/`에 있다. `./art/cards/build.ps1`이 현재 카드 목록과 전투 스타일에 맞춰 중복과 누락을 검사하고 시트, `card_frames.gd`, 배포용 해시, 로컬 도감을 생성한다.

전투 캐릭터와 청룡의 몸통, 앞발은 `battle_depth.gd`의 공통 윤곽선과 조명을 사용한다. 근해의 주인과 청룡은 바깥선을 따로 그리지 않고 각 부위의 색으로 실루엣을 만든다.

근해의 주인과 청룡의 전투 전용 시트 `giants/`는 제공받은 그림과 캐릭터 도감을 바탕으로 `art/idle/pen.mjs`로 그린다. `node tools/sync-giants.mjs`로 시트와 입의 타점, 아트 해시를 갱신한다. 기존 256×144 동작 시트는 보스마다 112프레임이다.

카이도 2단계의 가로 전투 화면은 `art/azure-stills/gate/battle.mjs`에서 A안의 성문과 청룡을 다시 그린다. `gate.png`에는 선장과 동료를 그려 넣지 않는다. 사용자가 제공한 정면 포효 구도를 바탕으로 `coil.mjs`에서 등뼈를 따라 비늘을 놓고 양옆을 휘감는 몸통을 `coils.png`에 512×144 크기로 저장한다. `neck.png`의 512×256 칸에는 `throat.mjs`의 목과 가슴(288×256), `reach.mjs`의 화면 왼쪽 앞발(320, 0에서 192×160)과 팔 윗부분(320, 160에서 192×96)이 들어간다. `crown.png`는 정면 머리와 갈기(512×256), `talons.png`는 화면 오른쪽 앞발과 불꽃(256×416)이다. `giant_backdrop.gd`와 `deck_figure.gd`는 같은 32프레임을 100ms마다 표시한다. 동작 줄이기를 켜면 첫 자세를 유지한다.

사용자가 제공한 추가 참고 그림 8장을 바탕으로 샴·부치(`officers-cats.mjs`), 한냐발·사디(`officers-prison.mjs`), 시류·반 오거(`officers-black.mjs`)를 그렸다. `art/idle/officers-drawn.mjs`에서 개별 동작과 효과를 연결한다. 전투 동작은 128×96, 대기는 같은 발 위치를 기준으로 64×72 영역을 잘라 사용한다.

사용자가 첨부한 `art/canon-stills/atlas.png`의 인물 가운데 보스전 조력자 17명의 동작을 추가했다. `art/idle/officers-*.mjs`에 인물별 관절과 무기, 자세, 기술과 등장 동작을 정의한다. 아래 일곱 가지 동기화 도구가 인물당 11개 동작 112프레임과 관련 좌표를 생성한다. 빅맘이 손에 든 불꽃을 별도 전투 표적으로 그린 소스는 `art/idle/boss-flame.mjs`에 있다. 신장 비율은 https://one-piece-analysis.net/height/ 의 자료를 기존 전투 화면에 맞춰 압축한다.

`forms/`는 사용자 제공 도감과 선장의 기존 직업별 동작을 바탕으로 코드로 그린 전투 변신 시트다. 루치의 표범 인수형, 카이도의 청룡형과 인수형, 선장 32종의 여섯 가지 동물계 지속 효과를 담았다. 카이도의 인수형은 사용자가 추가로 제공한 상반신과 전신 그림을 참고해 `art/idle/form-hybrid.mjs`에서 그린다. 128×96 크기 112장을 가로 16칸, 세로 7칸으로 배치한다. `node tools/sync-forms.mjs`로 시트, 타점, 아트 해시를 갱신한다.

`flourish/`의 236개 시트는 사용자 제공 도감과 기존 전투 도트를 바탕으로 그린 등장과 승리 동작이다. 캐릭터별로 128×96 크기의 등장 12장과 승리 12장을 배치한다. 직업, 무기와 성격에 따라 발 디딤, 손목 회전, 인사와 소품을 조절하며, `node tools/sync-flourish.mjs`로 시트와 장비 좌표를 생성한다.

`ultimates/`의 필살기 236종은 사용자 제공 도감과 기존 전투 도트를 바탕으로 무기와 체형에 맞춰 코드로 그린다. 각 시트는 128×96 크기의 16프레임이고, `ultfx/`의 효과 32종은 손과 무기의 위치를 따라 움직이다가 열 번째 프레임에 적중한다. 시트와 장비 좌표는 `node tools/sync-ultimates.mjs`로 생성한다.

`skills/`는 사용자 제공 도감과 기존 인물 코드에서 그린 236종의 기술 동작이다. 각 시트는 128×96 크기의 준비·발동·타격·복귀 12장으로 구성된다. `skillfx/`의 30종은 무기 끝, 타격 위치와 효과 범위에 맞춰 별도로 그린다. 두 레이어와 장비 좌표는 `node tools/sync-skills.mjs`로 다시 만든다.

- game/art/dot32 · 새로 그린 사이드뷰 32×32 투명 PNG 162개. 저장소 루트에서 node art/pixelcore/render32.mjs 실행. 소스와 1·3·4배 시트는 art/pixelcore에 있다. 열매와 같은 Pixelcore PNG 코덱을 사용한다.

- game/art/dot64/*.png · 사용자 제공 자료 중 다섯 번째 이미지의 비례와 복장을 기준으로 한 64×64 인물 13종이다. 강적 8명, 보스 3명, 적 동료 2명에게 연결된다. game/cast64.gd의 그림 범위와 얼굴 영역을 함께 사용한다. 전체 도감 36종과 재생성 방법은 [인물 도감](../../art/pixelcore/cast64/README.md)에 있다. game/art/dot32/canon-*.png는 이전 버전의 예비 그림이다.

- [Ninja Adventure](https://pixel-boy.itch.io/ninja-adventure-asset-pack) · Pixel-Boy, AAA · CC0. 주 그래픽 레퍼런스. 이전 시험판의 16픽셀 캐릭터 자료다. 현재 Windows 빌드는 이 스프라이트를 제외하며 전투 인물과 초상화는 DOT32 그림을 사용한다.
- [Pixel Art Top Down Basic](https://cainos.itch.io/pixel-art-top-down-basic) · Cainos · v1.2.3. 해안의 나무·석상에 사용한다.
- [Pixel Art Icon Pack RPG](https://cainos.itch.io/pixel-art-icon-pack-rpg) · Cainos. 이전 시험판에 사용했다.
- game/art/icons · 항해·전투·정비용 27종, 무기 61종, 출항 선물 30종, 유물과 항해 물품 64종, 선장 항해 전용 그림 30종을 담았다. 캐릭터와 같은 `art/idle/pen.mjs`로 32×32 투명 아이콘을 그린다. 저장소 루트에서 `node art/icons/build.mjs`로 그림과 `game/icon_data.gd`, 배포용 해시를 함께 갱신한다.
- game/art/fruits · 현행 열매 24종과 예전 저장에 쓰이는 10종을 `art/icons/fruits.mjs`에서 그린다. 기존 열매 ID와 발견 조건을 유지하며 위 명령으로 함께 생성한다.

Cainos 두 팩은 무료·상업 게임에 사용 및 수정 가능하며 에셋 재판매와 재배포는 금지된다. 공개 소스나 별도 에셋 묶음으로 Cainos 원본을 배포하지 않는다. 게임 그래픽은 최근접 필터로 렌더링한다. 항해는 기존 세로 지도, 전투는 측면 시점을 유지한다.

- Galmuri11 · Galmuri-OFL.md 참조.
- lantern.ogg · Sound로 제작한 오리지널 연주곡.

## 전투 대기 자세와 해상 전경

- 선장과 동료는 전투와 선술집, 해적단 관리, 재회 화면에서 같은 `idle/` 시트를 쓴다. 선장은 1장의 `child`에서 2장의 `sail` 또는 성향별 자세로 바뀐다. 이전 시험판의 `guard/captain.png`는 [원본과 변환 과정](../../art/pixelcore/guard-filter/README.md)을 위해 보존한다.

### 항해록 장별 배경

- `sea/light-*.png`는 [자체 제작 도트 렌더러](../../art/pixelcore/tidelight/build.mjs)로 그린 5개 장의 일반·결전 풍경, 발판과 시작 화면이다. 광원 처리에는 [Pixelcore 실험 영상](https://youtu.be/m7FC8VeJs-M?t=107)의 표면 방향과 광원 분리 방식을 참고했다. 영상과 외부 게임의 픽셀은 사용하지 않았다.
- `sea/place-*.png`는 [전투 장소 생성 코드](../../art/pixelcore/tidelight/locations.mjs)로 그린 800×336 배경 20장과 [전경 제작 코드](../../art/pixelcore/tidelight/landing.mjs)로 그린 같은 크기의 투명 발판 20장이다. [장소별 자료](../../art/pixelcore/tidelight/DECISIONS.md)에 공식 지명과 게임에서 각색한 부분을 정리했다. [Grand Battle Swan Colosseum](https://youtu.be/ZzQOLkEVvs4?t=103)의 전투 공간, Szadi art의 [Village Pack 1](https://szadiart.itch.io/sidescroll-worlds-village-pack1)과 [SideScroll Worlds 2 SET2](https://szadiart.itch.io/sidescroll-worlds-2-set2)의 공개 예시에서 목조 건물, 항구 소품과 명암 구성을 참고했다. 사용자가 제공한 스완 콜로세움의 전투 배경 8장은 원경과 발판의 구성, 색과 명암을 비교하는 데 사용했다. 게임에는 자체 생성한 PNG만 넣었다.

### 이전 버전의 배경 자료

- 아래 SuperTux 3종은 이전 버전과 저작자 표시를 위해 보존하며 현재 배경 렌더러에서는 불러오지 않는다.
- `sea/bridgeocean-nofade.png` · SuperTux Team, lazure, Arvid Norlander. [바다 레이어 이력](https://github.com/SuperTux/data/commit/2a93e58c279187cbd529f1936949611df039c1a5)
- `sea/nightsky.png` · SuperTux Team, Ingo Ruhnke. [밤하늘 이력](https://github.com/SuperTux/data/commit/7edadf6239cbb32c370d10a28a104d3c3e0af6bf)
- `sea/bluemountain-middle.png` · SuperTux Team, Ingo Ruhnke, Stephen Groundwater. [설산 이력](https://github.com/SuperTux/data/commit/06bb8ec6a798fdc384e8b41a82baf154b13a7be3)

### SuperTux 이미지 라이선스

[SuperTux 0.5.1 안내](https://github.com/SuperTux/supertux/blob/v0.5.1/README.md) · [GNU GPL v3 전문](https://github.com/SuperTux/supertux/blob/v0.5.1/LICENSE.txt) · 원본 PNG 및 출처는 위의 공식 데이터 링크에서 확인할 수 있다. 게임 소스의 `art/sea/LICENSE.txt`를 빌드할 때 이 문서 뒤에 첨부한다.

### 전투 대기 모션

`idle/`의 236개 시트는 프로젝트의 `art/idle`과 `tools/sync-battle-idle.mjs`에서 생성했다. 주인공 32종, 동료 100명, 장별 보스 20명, 강적과 이름 있는 호위 56명, 일반 적과 지원병 27종, 빅맘의 불 소환물 1종으로 구성한다. 이름 있는 인물은 사용자가 제공한 캐릭터 시트 및 근해의 주인과 히그마의 참고 그림을 바탕으로 만들었다. 일반 적과 동료는 코드로 그렸다. 한 칸은 64×72이며 초당 8장씩 16프레임을 반복한다.


### 전투 공격과 피격

`actions/`의 236개 시트는 위 대기 모션과 동일한 인물 자료를 바탕으로 `art/idle/action-*.mjs`와 `tools/sync-actions.mjs`에서 생성했다. 한 칸은 128×96으로, 앞 8칸은 공격, 뒤 6칸은 피격이다. 무기를 교체하는 동료는 손 위치와 각도에 따라 기존 무기 그림을 합성한다. 투사체와 궤적은 코드로 그린다.

### 전투 방어와 쓰러짐

`defense/`의 236개 시트는 같은 전투 인물 자료를 바탕으로 `art/idle/defense-*.mjs`와 `tools/sync-defense.mjs`에서 생성했다. 128×96 한 칸을 기준으로 처음 6장은 방어, 나머지 8장은 무릎이 꺾이거나 수면 아래로 가라앉는 동작이다. 장비는 인물별 손의 위치와 각도를 따라가며, 쓰러진 뒤에는 마지막 자세를 유지한다.

### 이야기 삽화

`portraits/scene-*.png`는 탄생부터 노년까지 이어지는 장면 74점이다. 기존 22점에 2~5장 항로 16점, 사건 20점, 보스 등장 16점을 추가했다. 보스는 제공받은 캐릭터 도감을 참고했다. `art/cutscenes/masters/`에 이미지 생성 원화와 프롬프트를 함께 보관했다. `node art/cutscenes/build.mjs --manifest`로 원화를 장면별로 자르고 각 장면을 40색으로 줄인다. 동료 초상화와 같은 디더링을 적용한 뒤 360×100 크기로 저장한다. 대사와 선택지는 게임에서 따로 표시한다.

### 전투 이동과 회피

`motion/`의 236개 시트는 같은 인물 자료에서 `art/idle/motion-*.mjs`와 `tools/sync-motion.mjs`로 그렸다. 128×96 크기의 이동 8장과 회피 8장으로 구성했다. 보폭, 무기 위치, 수영 동작과 몸을 피하는 자세는 각 인물의 체형과 전투 방식에 맞췄다.
                    GNU GENERAL PUBLIC LICENSE
                       Version 3, 29 June 2007

 Copyright (C) 2007 Free Software Foundation, Inc. <http://fsf.org/>
 Everyone is permitted to copy and distribute verbatim copies
 of this license document, but changing it is not allowed.

                            Preamble

  The GNU General Public License is a free, copyleft license for
software and other kinds of works.

  The licenses for most software and other practical works are designed
to take away your freedom to share and change the works.  By contrast,
the GNU General Public License is intended to guarantee your freedom to
share and change all versions of a program--to make sure it remains free
software for all its users.  We, the Free Software Foundation, use the
GNU General Public License for most of our software; it applies also to
any other work released this way by its authors.  You can apply it to
your programs, too.

  When we speak of free software, we are referring to freedom, not
price.  Our General Public Licenses are designed to make sure that you
have the freedom to distribute copies of free software (and charge for
them if you wish), that you receive source code or can get it if you
want it, that you can change the software or use pieces of it in new
free programs, and that you know you can do these things.

  To protect your rights, we need to prevent others from denying you
these rights or asking you to surrender the rights.  Therefore, you have
certain responsibilities if you distribute copies of the software, or if
you modify it: responsibilities to respect the freedom of others.

  For example, if you distribute copies of such a program, whether
gratis or for a fee, you must pass on to the recipients the same
freedoms that you received.  You must make sure that they, too, receive
or can get the source code.  And you must show them these terms so they
know their rights.

  Developers that use the GNU GPL protect your rights with two steps:
(1) assert copyright on the software, and (2) offer you this License
giving you legal permission to copy, distribute and/or modify it.

  For the developers' and authors' protection, the GPL clearly explains
that there is no warranty for this free software.  For both users' and
authors' sake, the GPL requires that modified versions be marked as
changed, so that their problems will not be attributed erroneously to
authors of previous versions.

  Some devices are designed to deny users access to install or run
modified versions of the software inside them, although the manufacturer
can do so.  This is fundamentally incompatible with the aim of
protecting users' freedom to change the software.  The systematic
pattern of such abuse occurs in the area of products for individuals to
use, which is precisely where it is most unacceptable.  Therefore, we
have designed this version of the GPL to prohibit the practice for those
products.  If such problems arise substantially in other domains, we
stand ready to extend this provision to those domains in future versions
of the GPL, as needed to protect the freedom of users.

  Finally, every program is threatened constantly by software patents.
States should not allow patents to restrict development and use of
software on general-purpose computers, but in those that do, we wish to
avoid the special danger that patents applied to a free program could
make it effectively proprietary.  To prevent this, the GPL assures that
patents cannot be used to render the program non-free.

  The precise terms and conditions for copying, distribution and
modification follow.

                       TERMS AND CONDITIONS

  0. Definitions.

  "This License" refers to version 3 of the GNU General Public License.

  "Copyright" also means copyright-like laws that apply to other kinds of
works, such as semiconductor masks.

  "The Program" refers to any copyrightable work licensed under this
License.  Each licensee is addressed as "you".  "Licensees" and
"recipients" may be individuals or organizations.

  To "modify" a work means to copy from or adapt all or part of the work
in a fashion requiring copyright permission, other than the making of an
exact copy.  The resulting work is called a "modified version" of the
earlier work or a work "based on" the earlier work.

  A "covered work" means either the unmodified Program or a work based
on the Program.

  To "propagate" a work means to do anything with it that, without
permission, would make you directly or secondarily liable for
infringement under applicable copyright law, except executing it on a
computer or modifying a private copy.  Propagation includes copying,
distribution (with or without modification), making available to the
public, and in some countries other activities as well.

  To "convey" a work means any kind of propagation that enables other
parties to make or receive copies.  Mere interaction with a user through
a computer network, with no transfer of a copy, is not conveying.

  An interactive user interface displays "Appropriate Legal Notices"
to the extent that it includes a convenient and prominently visible
feature that (1) displays an appropriate copyright notice, and (2)
tells the user that there is no warranty for the work (except to the
extent that warranties are provided), that licensees may convey the
work under this License, and how to view a copy of this License.  If
the interface presents a list of user commands or options, such as a
menu, a prominent item in the list meets this criterion.

  1. Source Code.

  The "source code" for a work means the preferred form of the work
for making modifications to it.  "Object code" means any non-source
form of a work.

  A "Standard Interface" means an interface that either is an official
standard defined by a recognized standards body, or, in the case of
interfaces specified for a particular programming language, one that
is widely used among developers working in that language.

  The "System Libraries" of an executable work include anything, other
than the work as a whole, that (a) is included in the normal form of
packaging a Major Component, but which is not part of that Major
Component, and (b) serves only to enable use of the work with that
Major Component, or to implement a Standard Interface for which an
implementation is available to the public in source code form.  A
"Major Component", in this context, means a major essential component
(kernel, window system, and so on) of the specific operating system
(if any) on which the executable work runs, or a compiler used to
produce the work, or an object code interpreter used to run it.

  The "Corresponding Source" for a work in object code form means all
the source code needed to generate, install, and (for an executable
work) run the object code and to modify the work, including scripts to
control those activities.  However, it does not include the work's
System Libraries, or general-purpose tools or generally available free
programs which are used unmodified in performing those activities but
which are not part of the work.  For example, Corresponding Source
includes interface definition files associated with source files for
the work, and the source code for shared libraries and dynamically
linked subprograms that the work is specifically designed to require,
such as by intimate data communication or control flow between those
subprograms and other parts of the work.

  The Corresponding Source need not include anything that users
can regenerate automatically from other parts of the Corresponding
Source.

  The Corresponding Source for a work in source code form is that
same work.

  2. Basic Permissions.

  All rights granted under this License are granted for the term of
copyright on the Program, and are irrevocable provided the stated
conditions are met.  This License explicitly affirms your unlimited
permission to run the unmodified Program.  The output from running a
covered work is covered by this License only if the output, given its
content, constitutes a covered work.  This License acknowledges your
rights of fair use or other equivalent, as provided by copyright law.

  You may make, run and propagate covered works that you do not
convey, without conditions so long as your license otherwise remains
in force.  You may convey covered works to others for the sole purpose
of having them make modifications exclusively for you, or provide you
with facilities for running those works, provided that you comply with
the terms of this License in conveying all material for which you do
not control copyright.  Those thus making or running the covered works
for you must do so exclusively on your behalf, under your direction
and control, on terms that prohibit them from making any copies of
your copyrighted material outside their relationship with you.

  Conveying under any other circumstances is permitted solely under
the conditions stated below.  Sublicensing is not allowed; section 10
makes it unnecessary.

  3. Protecting Users' Legal Rights From Anti-Circumvention Law.

  No covered work shall be deemed part of an effective technological
measure under any applicable law fulfilling obligations under article
11 of the WIPO copyright treaty adopted on 20 December 1996, or
similar laws prohibiting or restricting circumvention of such
measures.

  When you convey a covered work, you waive any legal power to forbid
circumvention of technological measures to the extent such circumvention
is effected by exercising rights under this License with respect to
the covered work, and you disclaim any intention to limit operation or
modification of the work as a means of enforcing, against the work's
users, your or third parties' legal rights to forbid circumvention of
technological measures.

  4. Conveying Verbatim Copies.

  You may convey verbatim copies of the Program's source code as you
receive it, in any medium, provided that you conspicuously and
appropriately publish on each copy an appropriate copyright notice;
keep intact all notices stating that this License and any
non-permissive terms added in accord with section 7 apply to the code;
keep intact all notices of the absence of any warranty; and give all
recipients a copy of this License along with the Program.

  You may charge any price or no price for each copy that you convey,
and you may offer support or warranty protection for a fee.

  5. Conveying Modified Source Versions.

  You may convey a work based on the Program, or the modifications to
produce it from the Program, in the form of source code under the
terms of section 4, provided that you also meet all of these conditions:

    a) The work must carry prominent notices stating that you modified
    it, and giving a relevant date.

    b) The work must carry prominent notices stating that it is
    released under this License and any conditions added under section
    7.  This requirement modifies the requirement in section 4 to
    "keep intact all notices".

    c) You must license the entire work, as a whole, under this
    License to anyone who comes into possession of a copy.  This
    License will therefore apply, along with any applicable section 7
    additional terms, to the whole of the work, and all its parts,
    regardless of how they are packaged.  This License gives no
    permission to license the work in any other way, but it does not
    invalidate such permission if you have separately received it.

    d) If the work has interactive user interfaces, each must display
    Appropriate Legal Notices; however, if the Program has interactive
    interfaces that do not display Appropriate Legal Notices, your
    work need not make them do so.

  A compilation of a covered work with other separate and independent
works, which are not by their nature extensions of the covered work,
and which are not combined with it such as to form a larger program,
in or on a volume of a storage or distribution medium, is called an
"aggregate" if the compilation and its resulting copyright are not
used to limit the access or legal rights of the compilation's users
beyond what the individual works permit.  Inclusion of a covered work
in an aggregate does not cause this License to apply to the other
parts of the aggregate.

  6. Conveying Non-Source Forms.

  You may convey a covered work in object code form under the terms
of sections 4 and 5, provided that you also convey the
machine-readable Corresponding Source under the terms of this License,
in one of these ways:

    a) Convey the object code in, or embodied in, a physical product
    (including a physical distribution medium), accompanied by the
    Corresponding Source fixed on a durable physical medium
    customarily used for software interchange.

    b) Convey the object code in, or embodied in, a physical product
    (including a physical distribution medium), accompanied by a
    written offer, valid for at least three years and valid for as
    long as you offer spare parts or customer support for that product
    model, to give anyone who possesses the object code either (1) a
    copy of the Corresponding Source for all the software in the
    product that is covered by this License, on a durable physical
    medium customarily used for software interchange, for a price no
    more than your reasonable cost of physically performing this
    conveying of source, or (2) access to copy the
    Corresponding Source from a network server at no charge.

    c) Convey individual copies of the object code with a copy of the
    written offer to provide the Corresponding Source.  This
    alternative is allowed only occasionally and noncommercially, and
    only if you received the object code with such an offer, in accord
    with subsection 6b.

    d) Convey the object code by offering access from a designated
    place (gratis or for a charge), and offer equivalent access to the
    Corresponding Source in the same way through the same place at no
    further charge.  You need not require recipients to copy the
    Corresponding Source along with the object code.  If the place to
    copy the object code is a network server, the Corresponding Source
    may be on a different server (operated by you or a third party)
    that supports equivalent copying facilities, provided you maintain
    clear directions next to the object code saying where to find the
    Corresponding Source.  Regardless of what server hosts the
    Corresponding Source, you remain obligated to ensure that it is
    available for as long as needed to satisfy these requirements.

    e) Convey the object code using peer-to-peer transmission, provided
    you inform other peers where the object code and Corresponding
    Source of the work are being offered to the general public at no
    charge under subsection 6d.

  A separable portion of the object code, whose source code is excluded
from the Corresponding Source as a System Library, need not be
included in conveying the object code work.

  A "User Product" is either (1) a "consumer product", which means any
tangible personal property which is normally used for personal, family,
or household purposes, or (2) anything designed or sold for incorporation
into a dwelling.  In determining whether a product is a consumer product,
doubtful cases shall be resolved in favor of coverage.  For a particular
product received by a particular user, "normally used" refers to a
typical or common use of that class of product, regardless of the status
of the particular user or of the way in which the particular user
actually uses, or expects or is expected to use, the product.  A product
is a consumer product regardless of whether the product has substantial
commercial, industrial or non-consumer uses, unless such uses represent
the only significant mode of use of the product.

  "Installation Information" for a User Product means any methods,
procedures, authorization keys, or other information required to install
and execute modified versions of a covered work in that User Product from
a modified version of its Corresponding Source.  The information must
suffice to ensure that the continued functioning of the modified object
code is in no case prevented or interfered with solely because
modification has been made.

  If you convey an object code work under this section in, or with, or
specifically for use in, a User Product, and the conveying occurs as
part of a transaction in which the right of possession and use of the
User Product is transferred to the recipient in perpetuity or for a
fixed term (regardless of how the transaction is characterized), the
Corresponding Source conveyed under this section must be accompanied
by the Installation Information.  But this requirement does not apply
if neither you nor any third party retains the ability to install
modified object code on the User Product (for example, the work has
been installed in ROM).

  The requirement to provide Installation Information does not include a
requirement to continue to provide support service, warranty, or updates
for a work that has been modified or installed by the recipient, or for
the User Product in which it has been modified or installed.  Access to a
network may be denied when the modification itself materially and
adversely affects the operation of the network or violates the rules and
protocols for communication across the network.

  Corresponding Source conveyed, and Installation Information provided,
in accord with this section must be in a format that is publicly
documented (and with an implementation available to the public in
source code form), and must require no special password or key for
unpacking, reading or copying.

  7. Additional Terms.

  "Additional permissions" are terms that supplement the terms of this
License by making exceptions from one or more of its conditions.
Additional permissions that are applicable to the entire Program shall
be treated as though they were included in this License, to the extent
that they are valid under applicable law.  If additional permissions
apply only to part of the Program, that part may be used separately
under those permissions, but the entire Program remains governed by
this License without regard to the additional permissions.

  When you convey a copy of a covered work, you may at your option
remove any additional permissions from that copy, or from any part of
it.  (Additional permissions may be written to require their own
removal in certain cases when you modify the work.)  You may place
additional permissions on material, added by you to a covered work,
for which you have or can give appropriate copyright permission.

  Notwithstanding any other provision of this License, for material you
add to a covered work, you may (if authorized by the copyright holders of
that material) supplement the terms of this License with terms:

    a) Disclaiming warranty or limiting liability differently from the
    terms of sections 15 and 16 of this License; or

    b) Requiring preservation of specified reasonable legal notices or
    author attributions in that material or in the Appropriate Legal
    Notices displayed by works containing it; or

    c) Prohibiting misrepresentation of the origin of that material, or
    requiring that modified versions of such material be marked in
    reasonable ways as different from the original version; or

    d) Limiting the use for publicity purposes of names of licensors or
    authors of the material; or

    e) Declining to grant rights under trademark law for use of some
    trade names, trademarks, or service marks; or

    f) Requiring indemnification of licensors and authors of that
    material by anyone who conveys the material (or modified versions of
    it) with contractual assumptions of liability to the recipient, for
    any liability that these contractual assumptions directly impose on
    those licensors and authors.

  All other non-permissive additional terms are considered "further
restrictions" within the meaning of section 10.  If the Program as you
received it, or any part of it, contains a notice stating that it is
governed by this License along with a term that is a further
restriction, you may remove that term.  If a license document contains
a further restriction but permits relicensing or conveying under this
License, you may add to a covered work material governed by the terms
of that license document, provided that the further restriction does
not survive such relicensing or conveying.

  If you add terms to a covered work in accord with this section, you
must place, in the relevant source files, a statement of the
additional terms that apply to those files, or a notice indicating
where to find the applicable terms.

  Additional terms, permissive or non-permissive, may be stated in the
form of a separately written license, or stated as exceptions;
the above requirements apply either way.

  8. Termination.

  You may not propagate or modify a covered work except as expressly
provided under this License.  Any attempt otherwise to propagate or
modify it is void, and will automatically terminate your rights under
this License (including any patent licenses granted under the third
paragraph of section 11).

  However, if you cease all violation of this License, then your
license from a particular copyright holder is reinstated (a)
provisionally, unless and until the copyright holder explicitly and
finally terminates your license, and (b) permanently, if the copyright
holder fails to notify you of the violation by some reasonable means
prior to 60 days after the cessation.

  Moreover, your license from a particular copyright holder is
reinstated permanently if the copyright holder notifies you of the
violation by some reasonable means, this is the first time you have
received notice of violation of this License (for any work) from that
copyright holder, and you cure the violation prior to 30 days after
your receipt of the notice.

  Termination of your rights under this section does not terminate the
licenses of parties who have received copies or rights from you under
this License.  If your rights have been terminated and not permanently
reinstated, you do not qualify to receive new licenses for the same
material under section 10.

  9. Acceptance Not Required for Having Copies.

  You are not required to accept this License in order to receive or
run a copy of the Program.  Ancillary propagation of a covered work
occurring solely as a consequence of using peer-to-peer transmission
to receive a copy likewise does not require acceptance.  However,
nothing other than this License grants you permission to propagate or
modify any covered work.  These actions infringe copyright if you do
not accept this License.  Therefore, by modifying or propagating a
covered work, you indicate your acceptance of this License to do so.

  10. Automatic Licensing of Downstream Recipients.

  Each time you convey a covered work, the recipient automatically
receives a license from the original licensors, to run, modify and
propagate that work, subject to this License.  You are not responsible
for enforcing compliance by third parties with this License.

  An "entity transaction" is a transaction transferring control of an
organization, or substantially all assets of one, or subdividing an
organization, or merging organizations.  If propagation of a covered
work results from an entity transaction, each party to that
transaction who receives a copy of the work also receives whatever
licenses to the work the party's predecessor in interest had or could
give under the previous paragraph, plus a right to possession of the
Corresponding Source of the work from the predecessor in interest, if
the predecessor has it or can get it with reasonable efforts.

  You may not impose any further restrictions on the exercise of the
rights granted or affirmed under this License.  For example, you may
not impose a license fee, royalty, or other charge for exercise of
rights granted under this License, and you may not initiate litigation
(including a cross-claim or counterclaim in a lawsuit) alleging that
any patent claim is infringed by making, using, selling, offering for
sale, or importing the Program or any portion of it.

  11. Patents.

  A "contributor" is a copyright holder who authorizes use under this
License of the Program or a work on which the Program is based.  The
work thus licensed is called the contributor's "contributor version".

  A contributor's "essential patent claims" are all patent claims
owned or controlled by the contributor, whether already acquired or
hereafter acquired, that would be infringed by some manner, permitted
by this License, of making, using, or selling its contributor version,
but do not include claims that would be infringed only as a
consequence of further modification of the contributor version.  For
purposes of this definition, "control" includes the right to grant
patent sublicenses in a manner consistent with the requirements of
this License.

  Each contributor grants you a non-exclusive, worldwide, royalty-free
patent license under the contributor's essential patent claims, to
make, use, sell, offer for sale, import and otherwise run, modify and
propagate the contents of its contributor version.

  In the following three paragraphs, a "patent license" is any express
agreement or commitment, however denominated, not to enforce a patent
(such as an express permission to practice a patent or covenant not to
sue for patent infringement).  To "grant" such a patent license to a
party means to make such an agreement or commitment not to enforce a
patent against the party.

  If you convey a covered work, knowingly relying on a patent license,
and the Corresponding Source of the work is not available for anyone
to copy, free of charge and under the terms of this License, through a
publicly available network server or other readily accessible means,
then you must either (1) cause the Corresponding Source to be so
available, or (2) arrange to deprive yourself of the benefit of the
patent license for this particular work, or (3) arrange, in a manner
consistent with the requirements of this License, to extend the patent
license to downstream recipients.  "Knowingly relying" means you have
actual knowledge that, but for the patent license, your conveying the
covered work in a country, or your recipient's use of the covered work
in a country, would infringe one or more identifiable patents in that
country that you have reason to believe are valid.

  If, pursuant to or in connection with a single transaction or
arrangement, you convey, or propagate by procuring conveyance of, a
covered work, and grant a patent license to some of the parties
receiving the covered work authorizing them to use, propagate, modify
or convey a specific copy of the covered work, then the patent license
you grant is automatically extended to all recipients of the covered
work and works based on it.

  A patent license is "discriminatory" if it does not include within
the scope of its coverage, prohibits the exercise of, or is
conditioned on the non-exercise of one or more of the rights that are
specifically granted under this License.  You may not convey a covered
work if you are a party to an arrangement with a third party that is
in the business of distributing software, under which you make payment
to the third party based on the extent of your activity of conveying
the work, and under which the third party grants, to any of the
parties who would receive the covered work from you, a discriminatory
patent license (a) in connection with copies of the covered work
conveyed by you (or copies made from those copies), or (b) primarily
for and in connection with specific products or compilations that
contain the covered work, unless you entered into that arrangement,
or that patent license was granted, prior to 28 March 2007.

  Nothing in this License shall be construed as excluding or limiting
any implied license or other defenses to infringement that may
otherwise be available to you under applicable patent law.

  12. No Surrender of Others' Freedom.

  If conditions are imposed on you (whether by court order, agreement or
otherwise) that contradict the conditions of this License, they do not
excuse you from the conditions of this License.  If you cannot convey a
covered work so as to satisfy simultaneously your obligations under this
License and any other pertinent obligations, then as a consequence you may
not convey it at all.  For example, if you agree to terms that obligate you
to collect a royalty for further conveying from those to whom you convey
the Program, the only way you could satisfy both those terms and this
License would be to refrain entirely from conveying the Program.

  13. Use with the GNU Affero General Public License.

  Notwithstanding any other provision of this License, you have
permission to link or combine any covered work with a work licensed
under version 3 of the GNU Affero General Public License into a single
combined work, and to convey the resulting work.  The terms of this
License will continue to apply to the part which is the covered work,
but the special requirements of the GNU Affero General Public License,
section 13, concerning interaction through a network will apply to the
combination as such.

  14. Revised Versions of this License.

  The Free Software Foundation may publish revised and/or new versions of
the GNU General Public License from time to time.  Such new versions will
be similar in spirit to the present version, but may differ in detail to
address new problems or concerns.

  Each version is given a distinguishing version number.  If the
Program specifies that a certain numbered version of the GNU General
Public License "or any later version" applies to it, you have the
option of following the terms and conditions either of that numbered
version or of any later version published by the Free Software
Foundation.  If the Program does not specify a version number of the
GNU General Public License, you may choose any version ever published
by the Free Software Foundation.

  If the Program specifies that a proxy can decide which future
versions of the GNU General Public License can be used, that proxy's
public statement of acceptance of a version permanently authorizes you
to choose that version for the Program.

  Later license versions may give you additional or different
permissions.  However, no additional obligations are imposed on any
author or copyright holder as a result of your choosing to follow a
later version.

  15. Disclaimer of Warranty.

  THERE IS NO WARRANTY FOR THE PROGRAM, TO THE EXTENT PERMITTED BY
APPLICABLE LAW.  EXCEPT WHEN OTHERWISE STATED IN WRITING THE COPYRIGHT
HOLDERS AND/OR OTHER PARTIES PROVIDE THE PROGRAM "AS IS" WITHOUT WARRANTY
OF ANY KIND, EITHER EXPRESSED OR IMPLIED, INCLUDING, BUT NOT LIMITED TO,
THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR
PURPOSE.  THE ENTIRE RISK AS TO THE QUALITY AND PERFORMANCE OF THE PROGRAM
IS WITH YOU.  SHOULD THE PROGRAM PROVE DEFECTIVE, YOU ASSUME THE COST OF
ALL NECESSARY SERVICING, REPAIR OR CORRECTION.

  16. Limitation of Liability.

  IN NO EVENT UNLESS REQUIRED BY APPLICABLE LAW OR AGREED TO IN WRITING
WILL ANY COPYRIGHT HOLDER, OR ANY OTHER PARTY WHO MODIFIES AND/OR CONVEYS
THE PROGRAM AS PERMITTED ABOVE, BE LIABLE TO YOU FOR DAMAGES, INCLUDING ANY
GENERAL, SPECIAL, INCIDENTAL OR CONSEQUENTIAL DAMAGES ARISING OUT OF THE
USE OR INABILITY TO USE THE PROGRAM (INCLUDING BUT NOT LIMITED TO LOSS OF
DATA OR DATA BEING RENDERED INACCURATE OR LOSSES SUSTAINED BY YOU OR THIRD
PARTIES OR A FAILURE OF THE PROGRAM TO OPERATE WITH ANY OTHER PROGRAMS),
EVEN IF SUCH HOLDER OR OTHER PARTY HAS BEEN ADVISED OF THE POSSIBILITY OF
SUCH DAMAGES.

  17. Interpretation of Sections 15 and 16.

  If the disclaimer of warranty and limitation of liability provided
above cannot be given local legal effect according to their terms,
reviewing courts shall apply local law that most closely approximates
an absolute waiver of all civil liability in connection with the
Program, unless a warranty or assumption of liability accompanies a
copy of the Program in return for a fee.

                     END OF TERMS AND CONDITIONS

            How to Apply These Terms to Your New Programs

  If you develop a new program, and you want it to be of the greatest
possible use to the public, the best way to achieve this is to make it
free software which everyone can redistribute and change under these terms.

  To do so, attach the following notices to the program.  It is safest
to attach them to the start of each source file to most effectively
state the exclusion of warranty; and each file should have at least
the "copyright" line and a pointer to where the full notice is found.

    <one line to give the program's name and a brief idea of what it does.>
    Copyright (C) <year>  <name of author>

    This program is free software: you can redistribute it and/or modify
    it under the terms of the GNU General Public License as published by
    the Free Software Foundation, either version 3 of the License, or
    (at your option) any later version.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
    GNU General Public License for more details.

    You should have received a copy of the GNU General Public License
    along with this program.  If not, see <http://www.gnu.org/licenses/>.

Also add information on how to contact you by electronic and paper mail.

  If the program does terminal interaction, make it output a short
notice like this when it starts in an interactive mode:

    <program>  Copyright (C) <year>  <name of author>
    This program comes with ABSOLUTELY NO WARRANTY; for details type `show w'.
    This is free software, and you are welcome to redistribute it
    under certain conditions; type `show c' for details.

The hypothetical commands `show w' and `show c' should show the appropriate
parts of the General Public License.  Of course, your program's commands
might be different; for a GUI interface, you would use an "about box".

  You should also get your employer (if you work as a programmer) or school,
if any, to sign a "copyright disclaimer" for the program, if necessary.
For more information on this, and how to apply and follow the GNU GPL, see
<http://www.gnu.org/licenses/>.

  The GNU General Public License does not permit incorporating your program
into proprietary programs.  If your program is a subroutine library, you
may consider it more useful to permit linking proprietary applications with
the library.  If this is what you want to do, use the GNU Lesser General
Public License instead of this License.  But first, please read
<http://www.gnu.org/philosophy/why-not-lgpl.html>.

