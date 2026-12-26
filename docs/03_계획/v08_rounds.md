# v8 라운드 현황 · 항로 시험판

[웹 시험판](../../public/deck/childhood.html) · [자료 도감](../../public/deck/catalog.html) · [덱 연구실](../../public/deck/index.html) · [피해 비교](../../public/deck/damage.html) · [유년기 데이터](../01_기획/v08_유년기_전체.md)

## Godot 본편 개발

[게임 프로젝트](../../game/project.godot)를 Godot 4.4.1로 열고 F5를 누른다. creator는 초상화 공방으로 유지한다. 이후 게임 구현과 완료 판정은 Godot에서 진행한다. 아래 웹 시험판 기록은 비교 자료다. R90 완료 후에도 PC를 종료하거나 종료 예약하지 않는다.

- R49~68 전투 카드 도움말에서 단독 사용과 두 장 연계 직후 턴 종료 결과를 비교할 수 있다. 물통 → 번개구름의 보스 단계 전환과 처치 시 적 행동 생략, 체력·난수 보존을 검증했다. game에서 Godot --headless --script test_chain_end.gd 및 test_chain_focus.gd, test_card_end_preview.gd, test_element_plan.gd, test_chain_plan.gd, test_choice_end_preview.gd, test_enemy_forecast_ui.gd 통과. 일반 카드 연계 적용 시점에 시작한 tools/verify-godot.ps1 -Balance는 종료 코드 0, PASS 241줄.
- R26~39 병약 → 중독 연계에서 메스·쇠약 가루 뒤 독침·독병의 즉시 피해와 잔여 중독 턴을 구분해 표시한다. 병약이 이미 있으면 중복 추천을 생략한다. game에서 Godot --headless --script test_element_plan.gd로 네 조합과 개인 덱 순서, 방어 관통, 재능 48, 기존 중독 유지, 즉시 처치 시 지속 피해 안내 생략을 확인했다. test_elements.gd, test_chain_plan.gd, test_inn_synergy.gd, test_chain_focus.gd 통과.
- R26~39 일반 카드에도 젖음·기름·표식·약화 연계 예측과 선행 카드 강조를 적용했다. game에서 Godot --headless --script test_element_plan.gd로 물통 → 번개구름·얼음 송곳, 표식탄 → 조준 사격, 밑간 → 볶아치기, 연막 → 추격 베기의 피해·잔여 에너지와 상태 보존을 확인했다. test_chain_focus.gd, test_chain_plan.gd, test_chain_hints.gd, test_inn_synergy.gd, test_shop_synergy.gd, test_chain_sequences.gd 통과.
- R56~80 연계 카드에 마우스나 키보드 초점을 두면 지금 먼저 사용할 수 있는 카드에 연두색 테두리가 표시된다. 모션 줄이기에서도 작동하고 도움말을 끄면 숨긴다. game에서 Godot --headless --script test_chain_focus.gd와 test_chain_hints.gd, test_chain_plan.gd, test_hand_motion.gd, test_motion_ui.gd 통과. tools/preview-secondary.ps1 -CheckOnly 후 -Scene battle로 보조 화면에서 회전 뒤꿈치차기 선택 시 공용 연막 강조 확인(game/.chain-focus.png, 연출 검사용 고정 손패).
- R26~39 전투 손패에서 조건부 고유 카드의 선행 카드가 있고 두 장 모두 사용 가능하면 연계 순서 아래 실제 적 체력 감소량과 잔여 에너지를 표시한다. 에너지 부족 시 부족분만 표시한다. game에서 Godot --headless --script test_chain_plan.gd로 연막 → 회전 뒤꿈치차기 모의 실행과 원본 보존을 확인했다. test_chain_hints.gd, test_chain_gap.gd, test_chain_sequences.gd, test_choice_end_preview.gd, test_card_end_preview.gd 통과.
- R40~48 선술집 후보 상세에서 카드에 초점을 맞추면 후보 개인 덱과 현재 공용 덱에서 먼저 사용할 카드와 후속 연계 후보를 표시한다. 표식탄 → 조준 사격·돛줄 저격, 물통 → 돌풍, 기름 → 화염 등을 확인했다. 도움말을 끄면 숨긴다. game에서 Godot --headless --script test_inn_synergy.gd와 test_inn_cards.gd, test_shop_synergy.gd, test_farewell_ui.gd, test_reward_synergy.gd 통과.
- R40~48 선술집 정원 초과 시 작별할 인물의 장착·보관 카드 수, 열매·패기·수련 효과와 보관할 무기를 확인하고 영입 후보를 유지한 채 작별 대상을 변경할 수 있다. game에서 Godot --headless --script test_farewell_ui.gd로 취소 시 상태 보존과 확정 시 무기 보관·열매 재획득 차단 기록·기존 능력 제거를 확인했다. test_inn.gd, test_inn_cards.gd, test_fruit_route.gd 통과.
- R40~48 정비 중 한 명과 무료 대화할 때 선택별 실제 체력 증가 합계 또는 획득 후 잔액을 표시한다. game에서 Godot --headless --script test_crew_stories.gd, test_personal_stories.gd, test_profile_flow.gd, test_camp_ui.gd 통과. tools/preview-secondary.ps1 -CheckOnly 후 -Scene battle로 7인 파티의 항해사 대화에서 45만 베리와 체력 합계 +51 표시를 확인하고 godot-preview.html을 갱신했다.
- R49~68 재회 모의전에서 같은 난이도의 직전 판과 이번 판의 성적·턴 수·최고 피해 및 카드 순서를 비교한다. 등대 → 심화 → 등대 순으로 연습해도 등대끼리 비교한다. 비교용 기록은 현재 실행 중에만 유지하며 항해 저장과 분리했다. game에서 Godot --headless --script test_duel_retry.gd, test_year_duel.gd, test_life.gd 통과.
- R49~68 재회 모의전 종료 후 최고 피해 조합과 턴 기록을 보고 일반·심화 난이도를 오가며 다시 연습할 수 있다. 4장 시작 시 마지막 성적만 기록하며 본 항해 자원은 보존된다. game에서 Godot --headless --script test_duel_retry.gd, test_year_duel.gd, test_year_flow.gd, test_life.gd, test_year_offer_ui.gd, test_awakening.gd 통과. 잠재력 적용 시점에 시작한 tools/verify-godot.ps1 -Balance 종료 코드 0, PASS 235줄. 모의전 재도전까지 포함해 tools/build-windows-trial.ps1로 dist/windows-trial/24d8427d4f304821838ce59763ad3f8a/local/VoyageTrial.exe 생성 및 헤드리스 실행·저장 시험 통과. 실제 실행 파일 화면 검수는 별도다.
- R49~68 2년 수련에서 추가 후보를 공개하기 전에 유형과 결제 후 잔액 또는 부족액을 표시한다. 인물당 한 번 결제하면 장소를 바꿔도 유지된다. game에서 Godot --headless --script test_year_offer_ui.gd와 test_year_choices.gd, test_year_flow.gd 통과. tools/preview-secondary.ps1 -CheckOnly 후 -Scene battle로 보조 화면 960×540에서 잠재력 효과와 세 선택지가 함께 보이는지 확인하고 godot-preview.html에 추가했다.
- R26~39 잠재력 재능으로 개인 특훈·2년 수련에서 열매 강화 선택 시 강화될 카드의 소유자·위치·변경 후 효과를 미리 표시한다. 강화할 카드가 없으면 기회 소진을 알린다. game에서 Godot --headless --script test_awakening.gd, test_fruit_ui.gd, test_year_choices.gd 통과. 2년 수련의 문구 배치는 별도 검수 대상이다.
- R26~39 열매 섭취 전에 ‘보관 카드 변경’에서 개인 덱의 교체 자리를 직접 고를 수 있다. 기본 추천을 그대로 쓸 수도 있다. 첫 칸·저주·고유 카드는 보호한다. 정체불명의 열매 → 보관 카드 변경 → 2번 → 선장에게 먹이기 후 기존 카드는 보관되고 전용 카드는 2번에 남는다. 선택 취소·인물 전환·저장 복원 포함 game에서 Godot --headless --script test_fruit_slot_choice.gd와 test_fruit_ui.gd, test_fruit_limit.gd, test_fruit_shop.gd, test_fruit_skills.gd, test_fruit_sources.gd, test_fruit_route.gd 통과.
- R56~68 상점에서 공격 훈련·저주 제거·열매·공용 카드·유물에 마우스나 키보드 초점을 옮기면 상인이 정가 변동, 부족액 또는 환급 후 잔액을 알려준다. 재능 73으로 100만 보유 시 훈련 72만, 카드 82만 잔액을 확인했다. 환급 전 가격이 필요하며 무료 상품은 환급되지 않는다. game에서 Godot --headless --script test_shop_balance_ui.gd 및 test_shop_flow.gd, test_shop_synergy.gd, test_fruit_shop.gd, test_market.gd 통과.
- R56~68 항로에서 현재 정비 아이콘을 가리키거나 숫자로 선택하면 휴식·의무실의 실제 회복 합계와 수련 효과가 표시된다. 선의가 없으면 의무실을 숨긴다. 교대 종을 지닌 경우 각각 행동 전 체력 기준이다. game에서 Godot --headless --script test_camp_route.gd 및 test_camp_preview.gd, test_camp_ui.gd, test_forecast.gd, test_route_history.gd, test_route_lines.gd 통과.
- R56~80 사건 유료·무료 선택에 동전과 두루마리 아이콘을 적용했다. 숫자 1·2는 초점만 옮기며 Enter로 확정한다. game에서 Godot --headless --script test_event_keys.gd 및 test_event_ui.gd 통과. tools/preview-secondary.ps1 -CheckOnly 후 -Scene battle로 보조 화면에서 저격수 시우의 대사·초상화·할인 금액을 확인했다. godot-preview.html에 동료와 견습 사건 추가. 직전 직업 사건 배치 변경 기준 tools/verify-godot.ps1 -Balance 종료 코드 0, PASS 231줄.
- R40~48 견습 사건 7종에서 해당 직업의 동료가 비용을 줄이는 방법을 직접 설명한다. 영입 프로필이 있으면 이름과 선술집 초상화를 함께 표시한다. game에서 Godot --headless --script test_event_ui.gd로 166개 선택 결과와 100개 프로필의 직업 대사·초상화 연결을 검증했다. test_role_route.gd 및 test_events.gd 통과. 실제 화면 배치 검수는 남아 있다.
- R40~48 새 해역에서 50% 확률로 현재 동료 직업에 맞는 미방문 견습 사건 하나를 앞쪽으로 옮긴다. 공연자 재회는 첫 두 사건 이내로 유지한다. 검사만 둔 200개 시드 중 99개에서 첫 세 사건 안에 검술 시험이 배치됐다. 사건 노드를 선택한 횟수에 따라 실제 만남은 달라진다. game에서 Godot --headless --script test_role_route.gd, test_encore.gd, test_ascension_route.gd, test_events.gd, test_event_catalog.gd 통과.
- R69~80 보상 10장을 3·3·2·2로 배치하고 각 카드에 숫자키를 표기했다. tools/preview-secondary.ps1 -CheckOnly 후 -Scene battle로 오른쪽 보조 화면 960×540에서 보상 아이콘·회복 버튼과 유물 37종을 확인했다. 유물 미리보기는 전체 배지 수·최소 크기·화면 경계를 검사한다. godot-preview.html 갱신. game에서 Godot --headless --script test_reward_keys.gd, test_reward_tiles.gd, test_reward_synergy.gd 통과.
- R56~80 전투 보상에 Cainos RPG 아이콘 6종과 건너뛰기 회복 하트를 적용했다. 보상에서 숫자 1 → Enter → 숫자 1로 첫 교체 후보를 비교하고 Esc로 원래 보상으로 돌아간다. 장착·보관 카드 유지 확인. game에서 Godot --headless --script test_reward_keys.gd, test_reward_tiles.gd(아이콘 로드 포함), test_reward_compare.gd, test_reward_synergy.gd, test_choice_keys.gd, test_display.gd 통과. 실제 렌더링 확인과 새 시험판 반영은 남아 있다.
- R49~68 전술 대상도 숫자 1~9·0으로 초점 이동, Enter 확정, Esc 취소를 지원한다. 납도에서 1 → Esc 후 손패와 에너지가 유지된다. game에서 Godot --headless --script test_choice_keys.gd 및 test_hand_keys, test_tactics_ui, test_choice_end_preview, test_display, test_preferences 통과. 직전 tools/verify-godot.ps1 -Balance는 test_life.gd 수정 후 -FromTest test_life.gd로 재개해 끝까지 통과(두 로그 PASS 227줄). tools/build-windows-trial.ps1로 피해 기록과 턴 종료 예측을 포함한 dist/windows-trial/5d8735d85795455ab48fdc8366687103/local/VoyageTrial.exe 빌드 및 헤드리스 실행·저장 검증 통과. 실제 창 플레이 검증은 별도다.
- R49~68 납도·작전 지시·정리·기압 읽기의 대상 선택 화면에 선택별 턴 종료 예측을 추가했다. 기압 읽기로 공개된 빚 독촉은 반영하고 숨은 저주의 위치에 의존하면 수치를 숨긴다. game에서 Godot --headless --script test_choice_end_preview.gd와 test_card_end_preview.gd, test_tactics_ui.gd, test_tactics.gd, test_x_replay.gd, test_enemy_forecast_ui.gd, test_replay_ui.gd 통과.
  - 전체 검사에서 결과 화면의 기록 버튼을 반복해서 누르던 문제를 확인했다. 전리품·재도전 버튼을 먼저 배치하고 test_life.gd가 전투 종류에 맞춰 다음 행동을 명시적으로 선택하게 수정했다. 300개 분기와 결말 화면까지 재검증했다. 기존 EXE에는 미포함.
- R49~68 손패 도움말에서 해당 카드를 사용하고 즉시 턴을 종료했을 때의 아군 체력 변화, 승패, 다음 보스 단계 전환을 확인한다. 추가 카드 선택이 필요하거나 개인 뽑기로 숨겨진 빚 독촉의 순서를 드러낼 수 있으면 예측을 생략한다.
  - game에서 Godot --headless --script test_card_end_preview.gd로 실제 사용 후 적 행동과 비교했다. 방어·처치·단계 전환·재섞기·숨은 저주·난수 보존 확인. test_enemy_forecast_ui.gd, test_relay_ui.gd, test_display.gd, test_boss_phase.gd, test_phase_flow.gd, test_chain_hints.gd 통과. 기존 EXE에는 미포함.
- R81~88 항해 통계 → 마지막 패전 포함을 선택하면 승리 전투에 결산한 마지막 패전의 턴 수·피해·최고 조합을 합산한다. 적 체력 10 이하로 패배한 횟수도 승천 단계별로 표시한다. 피해 30 이상 턴 수가 없는 구형 패전은 추가 집계에서 제외한다. 기본 화면은 승리 전투만 집계한다.
  - game에서 Godot --headless --script test_loss_damage.gd로 승천 필터·구형 기록·체력 10과 11의 경계·원본 보존 검증. test_defeat_recap.gd, test_voyage_stats.gd, test_ledger_ui.gd, test_peak_combo.gd, test_chapter_damage.gd 100회 통과. 기존 EXE에는 미포함.
- R56~68 전투 결과에서 적 잔여 체력과 카드 피해 합계·최고 턴·사용 순서를 확인하며 턴별 기록을 다시 열 수 있다. 패배 후 결산을 확정한 경우에만 마지막 패전 요약을 상세 기록에 남긴다. 재도전한 패전은 집계하지 않는다. 기존 EXE에는 미포함.
  - game에서 Godot --headless --script test_defeat_recap.gd로 동률·무피해·불완전 기록 처리 확인. test_ledger_ui.gd, test_archive_detail.gd, test_turn_log_ui.gd, test_ascension_ui.gd 통과.
  - test_chapter_damage.gd -- 1000 재실행. 패배한 전투까지 포함한 턴 평균은 1~5장 각각 14.35, 23.09, 35.01, 48.56, 82.36이다. 3~5장에서 적 체력 10 이하로 패배한 횟수는 각각 27/62, 41/198, 23/294다. 아래 승리 전투 표와 같은 시드·전략이다.
- R81~88 장별 카드 피해 검증. 전투 보상에서 현재 장 평균·최고·30 이상 비율을 표시한다. 도움말을 켜고 수치에 마우스를 올리면 최고 피해 턴의 카드 순서를 확인한다. 직전 EXE에는 미포함.
  - game에서 Godot --headless --script test_chapter_damage.gd -- 1000 실행. 시드 110부터 10,000 간격, 선장 포함 최대 4인, 교체 카드 보상은 건너뛰는 자동 전략. 승리 전투의 무피해 턴 포함. 승천 기본이며 실제 플레이어 승률이나 이론상 상한으로 해석하지 않는다. 1~5장 통과 1000·1000·938·740·446회. 5장 최고 기록은 발도 → 연속 베기 → 난무 → 찌르기 → 칼등치기.
  - test_reward_tiles.gd와 test_turn_damage.gd 통과. 앞서 중단된 tools/verify-godot.ps1 -Balance는 test_echoes.gd부터 재개해 성공했고 두 구간 PASS 합계 222건이다.

| 장 | 표본 턴 | 평균 | 30 이상 | 90백분위 | 관측 최고 |
|---|---:|---:|---:|---:|---:|
| 1 | 3,133 | 14.35 | 1.18% | 24 | 37 |
| 2 | 5,705 | 23.09 | 36.76% | 39 | 63 |
| 3 | 8,161 | 35.36 | 64.72% | 57 | 103 |
| 4 | 6,231 | 49.00 | 72.78% | 84 | 139 |
| 5 | 4,406 | 81.82 | 87.83% | 125 | 197 |

- R56~68 전투 중 덱 · 지속 → 턴별 피해와 카드 순서에서 이번 전투의 카드 사용 순서와 실제 피해를 5턴씩 최신순으로 본다. 이전 저장의 기록이 불완전한 경우 안내한다.
  - game에서 Godot --headless --script test_turn_log_ui.gd 실행. 6턴 기록의 순서·페이지 이동·전투 복귀 확인. test_relay_ui.gd, test_power_ui.gd, test_turn_damage.gd 통과. 전체 검사 중 test_echoes.gd의 기존 예상 저장값에 피해 0인 1턴의 통계가 빠져 이를 추가하고 인연 600가지 재검증 후 해당 검사부터 재개했다. 기존 EXE에는 미포함.
- R81~88 장별 최고 피해를 낸 턴의 상대, 턴 번호와 카드 순서를 항해 통계 및 개별 상세 기록 → 전투에 표시한다. 피해 없는 준비 카드와 반복 사용을 포함하고 사용 실패는 제외한다. 동률이면 먼저 집계된 순서를 보존한다. 기존 저장에 없는 조합은 추정하지 않는다.
  - game에서 Godot --headless --script test_peak_combo.gd 실행. 빈틈 만들기 → 강타 3회의 실제 39 피해, 저장 복원, 잘못된 최고값 거부, 결산 복사와 통계 집계 확인. test_turn_damage.gd, test_save.gd, test_archive_detail.gd, test_voyage_stats.gd, test_ledger_ui.gd 통과. 기존 EXE에는 미포함.
- R81~88 항해 통계에 장별 카드 피해 평균·최고·30 이상 비율과 표본 턴 수를 추가했다. 30은 통계 기준이며 피해 제한이 아니다. 승리한 일반 항해 전투의 모든 턴을 분모로 쓰고 카드 사용으로 줄인 적 체력만 센다. 적 방어·초과 피해·적 행동 중 반격과 상태 피해는 제외한다. 이전 기록에 없는 수치는 소급하지 않는다.
  - game에서 Godot --headless --script test_turn_damage.gd로 3턴 총 75·최고 35·30 이상 2턴과 결산, 저장 복원 및 잘못된 집계 거부 확인. test_voyage_stats.gd, test_settlement.gd, test_save.gd, test_ledger_ui.gd, test_odds_panel.gd, test_chain_plan.gd, test_voyage.gd 통과. 기존 EXE에는 미포함.
- R56~68 항해 기록부 → 항해 통계에서 전체 또는 승천 단계별 완주율, 장별 도달·통과·패배 수와 자주 패배한 상대 3명을 확인한다. 장별 통과율은 도달한 인생을 분모로 사용한다. 결산 전의 재시도는 제외한다.
  - game에서 Godot --headless --script test_voyage_stats.gd로 승천 필터, 장별 횟수, 패배 집계, 불완전한 기록 처리 확인. test_ledger_ui.gd, test_settlement.gd, test_logbook.gd 통과.
- R89~90 tools/build-windows-trial.ps1로 항구 사건·회상, 후일담, 조합 연습, 전원 합산, 항해 통계를 포함한 Windows 로컬 시험판 내보내기와 실행 검증 통과. dist/windows-trial/9cfa93cf0a6b4011bfad15a246f0c0fb/local/VoyageTrial.exe. 정식판과 외부 배포는 미완료.
- R81~88 tools/verify-godot.ps1 -Balance 회귀 검사 PASS 218건. 실행 중 추가한 후일담 탭과 페이지 이동은 아래 별도 검사로 확인했다.
- R56~68 발견 도감 → 후일담에 동료 100명의 두 선택별 결말 200개를 연결했다. 대화하고 완주한 항해의 선택과 결말을 다시 읽을 수 있다. 직업·발견 여부·문구로 찾고, 필터링한 결과의 첫 쪽과 마지막 쪽으로 바로 이동한다.
  - game에서 Godot --headless --script test_crew_endings_catalog.gd로 200개 결말과 중복·패배 기록 처리 확인. test_ledger_ui.gd, test_archive_reader.gd, test_catalog_search.gd, test_archive_detail.gd, test_memory_catalog.gd 통과. 기존 EXE에는 미포함.
- R56~68 전투 → 주사위 확률 → 전원 합산. 각 행동자의 추첨 확률과 개인 카드별 한 장 이상 받을 확률을 곱해 같은 이름끼리 더하고 높은 순으로 표시한다. 공용 보충도 따로 합산하며 잔향으로 추첨 직후 승리하는 경우는 뽑기에서 제외한다.
  - game에서 Godot --headless --script test_odds_mix.gd 실행. 대기 차이, 중복 이름, 재굴림과 공용 보충, 잔향, 상태·난수 보존 검증. test_odds_panel.gd, test_odds_survival.gd, test_turn_odds.gd, test_weighted_roll.gd, test_draw_odds.gd 통과. 기존 EXE에는 미포함.
- R56~68 전투 → 주사위 확률에서 지금 턴을 종료한 뒤 살아남을 인원으로 다음 행동 확률을 계산한다. 선장 패배·적 격파·교대 시 잔향 격파를 구분하고 유지되는 공용 손패와 보충 카드별 확률을 표시한다. 지금 재굴림은 적 행동 전 기준이며 재능 78의 추가 공용 뽑기도 반영한다.
  - game에서 Godot --headless --script test_odds_survival.gd 실행. 탈락·반격·빙결·재섞기·재굴림·상태 및 난수 보존 확인. test_odds_panel.gd, test_turn_odds.gd, test_weighted_roll.gd, test_enemy_forecast.gd, test_draw_odds.gd 통과. 기존 EXE에는 미포함.
- R56~68 항해 기록부 → 발견 도감 → 항구 회상 탭에서 승리한 항해의 회상 28종을 다시 읽을 수 있다. 재회한 공연자의 미발견 항목은 남은 선택 조합만 안내한다. 첫선택·유료 재회·무료처럼 두 검색어로 경로를 구분한다.
  - game에서 Godot --headless --script test_memory_catalog.gd로 중복·패배·분리 기록, 검색 및 미발견 내용 보호 확인. test_ledger_ui.gd, test_archive_reader.gd, test_catalog_search.gd, test_event_catalog.gd, test_performer_achievements.gd 통과. 기존 EXE에는 미포함.
- R56~68 항구 업적을 추가해 총 11분류 22종. 단골 관객은 여러 인생에 걸쳐 공연자 7명과 각각 재회하면, 네 갈래 추억은 같은 공연자의 노년 회상 4종을 모으면 달성한다. 같은 인생에서 두 만남이 기록돼야 하며 회상은 승리 기록만 집계한다. 사건 도감의 발견한 재회 항목에서 회상 수를 확인한다.
  - game에서 Godot --headless --script test_performer_achievements.gd로 중복·분리 기록 및 최초 달성 확인. test_achievements.gd, test_new_achievements.gd, test_ledger_ui.gd, test_event_catalog.gd, test_encore_memories.gd, test_archive_reader.gd, test_settlement.gd 통과. 기존 EXE에는 미포함.
- R40~55 공연자 7명의 첫 선택을 재회 장면에서 다시 보여 준다. 두 만남에서 고른 행동에 따라 노년의 항해록과 승리 기록에 서로 다른 회상 28종이 나온다. 두 선택이 모두 기록된 경우에만 표시하며 기존 결말 10종의 판정은 유지한다.
  - game에서 Godot --headless --script test_encore_memories.gd로 28개 조합, 재회·노년 화면과 승리 기록 확인. test_encore.gd, test_epilogues.gd, test_archive_detail.gd, test_ledger_ui.gd, test_event_ui.gd 통과. 기존 EXE에는 미포함.
- R40~48 항구 공연자 재회 7종을 추가해 항해 사건 83종, 선택 166개. 이전 장에서 만난 공연자 중 재회하지 않은 한 명을 다음 장의 첫 두 사건 중 하나에 배치한다. 해당 사건을 방문하지 않으면 이후 장에서 다시 후보가 된다. 첫 만남에서 유료 수업을 골랐다면 재회 비용이 10만에서 5만 베리로 줄어든다.
  - game에서 Godot --headless --script test_encore.gd로 7명 × 유료·무료 첫 선택, 저장 복원 후 비용, 재회 중복 방지 검증. test_events.gd, test_event_ui.gd, test_ascension_route.gd, test_event_catalog.gd, test_ledger_ui.gd, test_save.gd 통과. 기존 EXE에는 미포함.
- R40~48 항구 공연자 사건 7종 추가로 항해 사건 76종, 선택 152개. 기존 사건 번호는 유지한다. 10만 베리를 내면 연막·물통·빈틈 만들기·작전 지시·붕대·비상식량·투척 중 해당 사건의 공용 카드를 보관함에 넣는다. 이미 장착 또는 보관 중이면 다음 전투 개인 카드 2장 추가로 바뀐다. 각 사건에 무료 선택도 있다.
  - game에서 Godot --headless --script test_events.gd, test_event_ui.gd로 152개 결과와 버튼, 신규 카드 저장 복원 및 중복 대체 확인. test_event_catalog.gd, test_ledger_ui.gd, test_shop_flow.gd, test_save.gd, test_recruit_chains.gd 기본 200회 통과. 기존 EXE에는 미포함.
- R56~68 조합 연습 · 적 방어를 0·5·10으로 바꾸고 피해 우선 또는 자신 방어 우선으로 순서를 비교한다. 선택한 카드와 실제 덱은 유지한다. 검집 밀치기와 빈틈 만들기 조합은 우선순위에 따라 추천 순서가 바뀐다.
  - tools/verify-godot.ps1 -Balance 실행 결과 PASS 211건. 실행 도중 추가한 방어 비교는 game에서 Godot --headless --script test_combo_guard.gd와 test_combo_sample.gd, test_combo_order.gd, test_deck_synergy.gd, test_deck_management.gd로 별도 확인했다. 직전 EXE에는 미포함.
- R56~68 조합 연습의 순서 비교 · 선택한 두세 장의 순서를 최대 6가지로 바꿔 전부 사용 가능한 경우를 비교한다. 피해, 남는 에너지, 연계 횟수 순으로 비교해 더 좋은 결과가 있을 때만 순서 적용 버튼을 표시한다. 실제 덱과 난수 상태는 유지한다.
  - game에서 Godot --headless --script test_combo_order.gd, test_deck_synergy.gd로 동률·사용 불가·입력 보존과 실제 버튼 적용 확인. test_combo_sample.gd, test_pair_odds.gd, test_trio_odds.gd 통과. 직전 Windows 시험판에는 미포함.
- R56~68 덱 관리 → 조합 확률에서 두세 장을 선택하면 선택 순서의 연습 피해와 남은 에너지, 연계 발동 위치, 중단 이유를 표시한다. 무방비 적과 에너지 3, 빈 자리와 추가 드로우는 베기·엄호로 가정한다. 대상 선택 카드 앞에서 중단하며 실제 항해의 성장·장비는 반영하지 않는다.
  - game에서 Godot --headless --script test_combo_sample.gd 실행. 카드 전체 개인·공용 슬롯 검사 및 연막 → 회전 뒤꿈치차기 피해 14·잔여 1, 역순 잔여 0 확인. test_pair_odds.gd, test_trio_odds.gd, test_deck_management.gd, test_deck_synergy.gd 통과.
- R89~90 tools/build-windows-trial.ps1 내보내기 및 로컬 실행 검증 통과. 조합 연습 포함 시험판 dist/windows-trial/bb9f924c3c5b4084b1790c0cd6e1f394/local/VoyageTrial.exe. 정식판 및 외부 배포는 미완료.
- R56~68 상점 공용 카드 · 도움말에서 장착 중인 카드와의 연계 및 구매 후 장착 방법을 알려준다. 보관 중인 카드는 제외한다. 연계 판정에서 빠진 물통의 젖음 효과를 상점·덱·손패에 반영했다. game에서 Godot --headless --script test_shop_synergy.gd, test_chain_plan.gd, test_market_tiles.gd, test_shop_flow.gd, test_chain_hints.gd 통과.
- R81~88 game에서 Godot --headless --script test_recruit_chains.gd -- 1000 110 pairs shop 실행. 상점에서 조건 부여 카드를 사고 중복 공용 카드와 교체하는 전략으로 27종 전부 사용, 회전 뒤꿈치차기 포함 20종 조건 발동. 최종 승리 301회로 구매 없는 기존 pairs의 421회보다 낮았다. 무조건 구매를 추천하지 않으며 기존 구매 없는 자동 전략의 26종 사용 결과도 유지한다.
- R56~68 전투 손패의 상태 연계 · 선행 카드를 복제한 전투 상태에서 먼저 사용한다. 다음 카드까지 쓸 수 있으면 순서, 에너지가 모자라면 부족량을 표시한다. 선행 공격으로 전투가 끝나면 후속 카드를 권하지 않는다.
  - game에서 Godot --headless --script test_chain_plan.gd로 연막과 회전 뒤꿈치차기, 같은 손패의 슬롯 이동, 젖음과 돌풍, 처치 시 안내 생략 및 상태 보존 확인. test_chain_hints.gd, test_chain_sequences.gd, test_chain_gap.gd, test_relay_ui.gd, test_deck_synergy.gd 통과. test_recruit_chains.gd -- 1000 110 pairs로 연계 순서를 우선해도 회전 뒤꿈치차기는 14회 사용 가능 판정 중 약화 충족 0회로 사용 26/27종 검사 실패. 보상 획득과 덱 구성 영향은 별도 검토한다.
- R56~68 덱 관리에서도 장착 카드와 보관함 교체 후의 연계 후보를 확인한다. game에서 Godot --headless --script test_deck_synergy.gd로 포커스 이동과 도움말 끄기 확인. test_deck_management.gd, test_reward_tiles.gd, test_reward_synergy.gd 통과.
- R81~88 자동 전투 분석 · test_recruit_chains.gd -- 1000 110에서 회전 뒤꿈치차기는 6회 장착, 사용 가능 판정 14회(한 턴의 여러 선택 포함), 그중 약화 충족 0회, 사용 0회였다. 인수 끝에 duplicates를 붙여 중복 카드 우선 교체를 실험해도 26/27종 사용으로 실패했다. 기존 기본 전략과 검증 기준을 유지하며 200회 기본 검사는 통과했다.
- R56~68 전투 보상 교체 비교 · 도움말을 켜고 취약·약화·표식·젖음·기름 연계 보상을 선택한 뒤 교체할 카드를 가리키거나 키보드로 이동하면 교체 후 남는 개인·공용 연계 후보를 표시한다. 추가 조건이 있는 부여 카드는 조건부로 표시한다. 보관함과 다른 인물 전용 손패는 개인 보상 비교에서 제외한다.
  - game에서 Godot --headless --script test_reward_tiles.gd로 회전 뒤꿈치차기 교체 위치에 따른 연막과 턱밑 두 번 치기 표시 변화를 확인했다. test_reward_synergy.gd, test_reward_compare.gd, test_chain_hints.gd 통과. 자동 전투에 처치 우선과 에너지 환급 평가를 시험해도 1,000회 중 26종만 사용해 기존 정책을 유지했다.
- R56~68 손패 연계 안내 · 도움말에서 부족한 타격 수·손패·사용 횟수·피해량과 이미 지난 발동 기회를 알려 준다. game에서 Godot --headless --script test_chain_gap.gd 및 test_relay_ui.gd, test_chain_hints.gd, test_chain_sequences.gd 통과.
- R81~88 추가 검증 · Godot --headless --script test_recruit_chains.gd -- 2000 110 결과 기본 자동 전투는 회전 뒤꿈치차기를 장착해도 사용하지 않아 26/27종 사용 검증 실패, 조건 발동은 22종. 1000 110에서도 같은 카드 미사용. 기존 판정 유지. 별도 인수 -- 1000 110 focus로 연계 카드 사용을 우선하면 27종 사용, 조건 발동은 17종. 사용 가능 여부와 실제 발동은 다르며 일반 전략의 실패는 미해결. 게임 내 비용 및 피해 수치는 유지했다.
- R81~88 tools/verify-godot.ps1 -Balance 전체 실행 성공(PASS 204건). 실행 도중 변경된 사건 도감은 아래 개별 검사로 재검증했다. 동료 연계 200회 표본에서 27종 중 13종 발동, 나머지 14종의 자연 발동 빈도는 추가 검토 대상이다.
- R56~68 Godot 사건 도감 · 기록부의 사건 탭에서 선택해 본 경로별로 유료·무료 여부와 기본 보상을 보고 효과 문구로 검색할 수 있다. 실제 항해에서 조건에 따라 교체된 보상은 도감에 기록하지 않는다.
  - game에서 Godot 4.4.1 --headless --script test_event_catalog.gd 실행. 사건 69개 × 선택 기록 4가지, 보상 검색과 미선택 정보 숨김 확인. test_archive_reader.gd와 test_events.gd도 통과.
- R49~55 Godot 유년기 보스 예고 · 도움말을 켜고 1장 적 초상화에 마우스를 올리면 기본 3턴 순서와 현재 위치(▶)를 표시한다. 동료가 쓰러지면 선장으로 대상을 갱신한다. 상태 효과를 적용한 이번 턴 수치는 기존 의도 표시에서 확인한다.
  - game에서 Godot 4.4.1 --headless --script test_child_pattern.gd 실행. 4종 6턴 반복과 상태 보존 통과. test_boss_brief.gd, test_brief_ui.gd, test_skill_pairs.gd도 통과.
- R56~68 Godot 손패 유물 안내 · 카드를 가리키면 사용 시 발동할 유물과 추가 방어·에너지·드로우를 표시한다. 효과를 소모해도 카드가 들어오지 않을 경우 별도로 경고한다. 전투 기록의 지속 탭에서 직전 카드 종류, 전환 횟수와 각 유물의 대기·발동 여부를 확인할 수 있다.
  - game에서 Godot --headless --script test_relay_ui.gd로 개인→공용→개인 예측, 빈 더미와 재섞기, 도움말 끄기, 상태·난수 보존 확인. test_relic_relay.gd, test_power_ui.gd, test_replay_ui.gd, test_power_guard.gd, test_heal_ui.gd 통과. 기존 EXE에는 미포함.
- R40~48 Godot 손패 유물 · 4종을 추가해 유물 37종. 쌍매듭 끈은 개인·공용 첫 전환에 행동자 방어 +4, 교대 북은 두 번째 전환에 에너지 +1을 준다. 빈 탄띠는 공용 카드를 써서 공용 손패가 비면 개인 1장, 회전 책꽂이는 공용 직후 개인 사용 시 공용 1장을 뽑는다. 각 효과는 턴당 한 번이다.
  - game에서 Godot --headless --script test_relic_relay.gd로 전환 중 저장·재개, 방어 예측, 중복 발동 방지, 다음 턴 초기화와 잘못된 저장 거부 확인. test_relics.gd, test_market_tiles.gd, test_relic_flow.gd, test_relic_opening.gd, test_treasure_ui.gd, test_year_duel.gd, test_year_flow.gd, test_save.gd, test_battle_stage.gd 통과. 기존 EXE에는 미포함.
- R56~68 Godot 항로 선택 안내 · 현재 선택 가능한 아이콘에 마우스를 올리거나 키보드로 가리키면 상점의 잔액·할인·이용 제한, 선술집 정원과 교체 여부, 정비 행동 수·휴식량·의무실, 수련 가능한 카드 장수를 확인할 수 있다. 정찰한 사건은 위험 경고와 제목을 함께 표시하고 미래 행에는 제목을 미리 붙이지 않는다.
  - game에서 Godot --headless --script test_port_hints.gd로 실제 2장 상태·난수 보존과 조건별 표시를 확인했다. test_forecast.gd, test_map.gd, test_map_keys.gd, test_camp_preview.gd, test_shop_flow.gd, test_life.gd의 UI 엔딩과 유년기 300분기 통과. 기존 EXE에는 미포함.
- R81~88 Godot 항해 지도 키보드 조작 · 숫자 키와 숫자 패드로 현재 행의 왼쪽부터 항로를 가리키고 안내를 읽은 뒤 Enter로 이동한다. Page Up/Down은 현재 화면과 한 행을 겹쳐 이동하며 Home은 현재 항로로 돌아간다. 숫자만 눌러서는 출항하지 않는다.
  - game에서 Godot --headless --script test_map_keys.gd로 잘못된 번호, 스크롤·복귀, 실제 항해 화면의 숫자 패드와 선택 확정을 검증했다. test_map.gd, test_route_history.gd, test_display.gd, test_hand_keys.gd, test_stage_keys.gd 통과. 기존 EXE에는 미포함.
- R56~68 Godot 회복 예측 · 즉시 회복 카드 6종은 복제한 전투에서 직접 회복과 지속 효과를 차례로 계산한다. 전원 합계와 행동자 개인 회복을 구별하고 카드 도움말에 체력·방어가 변하는 아군별 전후 값을 표시한다. 붕대로 선장 체력 2를 회복하고 초과 3을 방어로 바꾼 뒤 곁들임 한 접시로 동료 체력 3을 채우면 전원 회복 5, 방어 3으로 안내한다.
  - game에서 Godot --headless --script test_power_heal.gd로 최저 체력 대상 변경·식사·턴당 발동 제한·난수 보존 확인. test_heal_ui.gd의 실제 버튼 선택 및 test_heal_preview.gd, test_power_guard.gd, test_crew_passives.gd, test_battle_stage.gd 통과. 기존 EXE에는 미포함.
- R56~68 Godot 지속 효과 방어 예측 · 발동 가능한 방어·회복 지속 카드가 있으면 복사한 전투 상태에서 해당 카드를 사용해 초과 회복, 연타, 소멸, 여러 지속 효과가 동시에 주는 방어를 합산한다. 복사본에서 더미를 재사용할 때 난수를 소비하지 않는다. X 공격·복제는 행동자 외 아군의 추가 방어 합계도 표시한다.
  - game에서 Godot --headless --script test_power_guard.gd로 중첩, 턴당 1회, 재섞기, X 복제, 원본 상태·난수 보존 확인. test_role_powers.gd, test_guard_preview.gd, test_guard_ui.gd, test_heal_ui.gd, test_replay_ui.gd, test_enemy_forecast.gd, test_draw_overflow.gd 통과. 이전 EXE에는 미포함.
- R81~88 직업 기술 두 장 조합 검증 · 5장 첫 턴 에너지 3, 적 체력 500, 선장·7직업별 개인 기술 24종과 공용 25종 중 서로 다른 두 장을 순서대로 시험했다. 일반판끼리와 수련판끼리 각각 18,816쌍 중 16,226쌍을 모두 사용할 수 있었다. 사용 가능한 쌍을 동일 가중해 계산한 평균 피해는 25.98/28.33, 90백분위 43/47, 24 이상 비중 58.08%/61.17%, 최대 67/70으로 검사 퇴로 끊는 쌍검 → 일곱 갈래 검풍이었다. 실제 획득·드로우 확률이나 턴 전체 피해 상한이 아니다.
  - game에서 Godot --headless --script test_skill_pairs.gd 실행. 선의의 초과 회복 방어와 격투가 3타 방어가 예상치에서 누락되던 문제를 수정해 위 조합의 사용 직전 피해·방어 예측과 실제 결과 일치를 확인했다. test_guard_preview.gd, test_guard_ui.gd, test_heal_ui.gd, test_battle_stage.gd, test_hand_keys.gd, test_replay_ui.gd, test_x_replay.gd, test_skill_combat.gd 통과. 수정은 기존 EXE에 미포함.
- R26~39 Godot 기본 카드 수량 목표 도달 · 이름 끝 + 강화형 222종과 저주 4종을 제외한 500종, 전체 726개 정의. 개인·공용 버린 더미와 남은 뽑을 더미, 전투 초반·장기전·동료 위기 조건으로 55종 추가. 베기 → 엄호 → 두 줄의 항해일지 순서로 사용하면 마지막 카드로 행동자 방어 6과 생존 전원 방어 5를 받는다.
  - game에서 Godot --headless --script test_signatures.gd로 기본 500종 설명과 고유·직업 기술 634회 검증. test_skill_combat.gd에서 강화형 484회와 더미 연계, 쓰러진 동료 제외 확인. test_role_skills.gd, test_skill_training.gd, test_progression.gd, test_card_unlocks.gd, test_training_ui.gd, test_chain_hints.gd, test_deck_analysis.gd 통과. 수량 목표에 한정하며 전체 조합 균형과 실사용 검증은 남았다.
  - ./tools/build-windows-trial.ps1 최신 로컬 결과 dist/windows-trial/ba3afe8edcf74a9cbd60c218babc34bf/local/VoyageTrial.exe. 전투 진입, 저장 및 별도 프로세스 재개, 일반 부팅 헤드리스 통과.
- R26~39 Godot 적 상태 연계 27종 · 3장 적 방어 보유, 4장 적 체력 절반 이하, 5장 적 취약 조건을 카드 사용 직전에 판정한다. 장갑 이음새 조준으로 마지막 방어를 부숴도 표식이 붙는다. 패주로 봉쇄 자체로 절반 아래에 진입할 때는 공용 카드 2장을 뽑지 않는다. 현재 기본 445종(강화형·저주 제외), 전체 정의 616개로 기본 목표까지 55종 남았다.
  - game에서 Godot --headless --script test_skill_combat.gd로 적 최대 체력 101의 경계와 취약 후 아군 방어 예측, 강화형 360회 확인. test_signatures.gd, test_role_skills.gd, test_skill_training.gd, test_progression.gd, test_card_unlocks.gd, test_chain_hints.gd, test_deck_analysis.gd 통과. 기존 Windows 빌드에는 미포함.
- R81~90 Godot Windows 로컬 시험판 · dist/windows-trial/f56de2fa0b6a4c87bf9220cf181733c7/local/VoyageTrial.exe. Q로 전투 시점을 전환하고 A·D로 살아 있는 아군을 순환 선택한다. 카드 초점을 유지하며 설정·상태 설명에서는 동작하지 않는다. 앞선 저장 분리판과 같은 VoyageLocalTrial 경로를 쓴다. 직업별 항구 사건, 지속·교대 카드와 첫 손패 3장 확률까지 포함했다.
  - ./tools/verify-godot.ps1 -Balance 전체 통과. test_stage_keys.gd에서 시점·대상·초점·설정·입력 제한 확인. ./tools/build-windows-trial.ps1로 재빌드하고 EXE의 전투 진입·리소스 로드·저장·별도 프로세스 복원·일반 부팅을 헤드리스로 확인했다. 실제 창과 다른 PC에서의 사용자 검수는 남아 있다.
- R56~68 Godot 덱 관리 · 조합 확률에서 2장 또는 3장을 고르면 개인 4장·공용 2장의 첫 손패에 모두 들어올 확률을 표시한다. 같은 이름을 여러 번 선택하면 선택한 장수 이상이 필요하다. 교대 카드가 있으면 선택 순서대로 사용한다고 가정해 직전 개인·공용 조건도 안내한다. 에너지와 카드 사용 가능 여부, 추가 드로우·시작 효과는 계산에서 제외한다.
  - game에서 Godot --headless --script test_trio_odds.gd로 작은 덱의 모든 손패 열거와 계산값 일치, 중복 카드, 교대 순서와 입력 불변성 확인. test_deck_management.gd, test_pair_odds.gd, test_draw_odds.gd 통과. 이전 EXE에는 미포함.
- R26~39 Godot 개인·공용 교대 연계 · 3~5장에 27종과 수련 강화형 추가. 같은 턴 직전 카드의 손패 종류로 판정한다. 예를 들어 공용 엄호 → 선장 보고 즉시 반격 → 공용 빈자리 메우기를 쓰면 표식 2턴과 추가 방어 4를 얻는다. 저장 복원 후에도 이어지며 턴이 바뀌면 초기화한다. 과거 저장에 직전 손패 정보가 없으면 첫 사용부터 새로 기록한다.
  - game에서 Godot --headless --script test_skill_combat.gd로 실제 교대 순서, 중간 저장, 방어 예측, 초기화와 강화형 300회 검증. test_signatures.gd, test_role_skills.gd, test_skill_training.gd, test_progression.gd, test_card_unlocks.gd, test_training_ui.gd, test_chain_hints.gd 통과. 기존 연계 27종 통계는 신규 교대 카드와 분리해 100쌍·영입 200회 재검증했다. 총 562개 정의에 강화형과 저주 포함. 이전 Windows 빌드에는 미포함.
- R26~39 Godot 다음 턴 에너지 연계 · 5장 지속 카드 9종 추가. 비용 2로 설치하며 조건을 충족하면 카드당 턴에 한 번 다음 행동자에게 에너지 1을 준다. 서로 다른 카드의 효과는 더해진다. 전투 화면에 합계를 표시하며 저장된 발동 기록에서 계산한다. 예를 들어 검사의 연참 뒤의 납도와 공용 교대조의 비축분을 설치하고 측면 지원 사격을 쓰면 다음 턴에 +2를 받는다.
  - game에서 Godot --headless --script test_role_powers.gd로 63종 보상·발동·저장 검증. test_power_ui.gd에서 동료 이탈 후 선장에게 누적 지급하고 그 다음 턴에 초기화하는 것까지 확인했다. test_progression.gd, test_card_unlocks.gd, test_signatures.gd, test_deck_analysis.gd, test_power_rewards.gd, test_save.gd 통과. 508개 정의에는 강화형과 저주가 포함되며 기본 카드 목표는 미완료다. 기존 Windows 빌드에는 미포함.
- R40~48 Godot 항구 견습생 사건 7종 · 일반 사건 69종, 선택 결과 138개. 기존 사건 번호는 유지한다. 항해사와 물때표를 겹쳐 보거나 선목수와 합숙소 덧문을 다는 등 각 직업과 연결된다. 해당 직업이 승선하면 유료 선택 비용은 10만에서 5만 베리로 줄고 정찰·선택 화면·기록에 반영된다. 무료 선택은 그대로다.
  - game에서 Godot --headless --script test_events.gd로 7직업별 영입 전후 요금과 잔액 5만에서 선택·저장·복원 확인. test_event_ui.gd 138개 선택, test_event_catalog.gd, test_ledger_ui.gd, test_forecast.gd, test_save.gd 통과. 기존 항구 배경을 재사용했다. 이전 EXE에는 미포함.
- R26~39 Godot 지속 카드 18종 추가 · 3장과 4장에 각각 7직업·선장·공용 1종씩 개방한다. 적 약화 조건 3종을 추가했다. 저격수의 관절 노리기와 탄창 교체 신호를 설치하고 표식탄을 쓰면 적이 약화되고 다음 공격에서 에너지 1을 돌려받는다. 같은 행동이 만든 지속 효과는 다음 행동부터 다른 지속 카드의 조건이 된다.
  - game에서 Godot --headless --script test_role_powers.gd로 직업별 지속 54종의 장별 보상, 발동·재발동 방지, 턴 초기화와 저장을 검증했다. test_power_rewards.gd, test_power_ui.gd, test_card_unlocks.gd, test_progression.gd, test_signatures.gd, test_deck_analysis.gd와 test_recruit_chains.gd -- 200 110 통과. 전체 정의 499개는 강화형·저주 포함이며 기본 500종 달성 수치가 아니다. 기존 Windows 빌드에는 이 변경이 없다.
- R89~90 Windows 저장 분리 시험판 · 최신 경로 dist/windows-trial/3d16e6b3a0fe4c2897356aad3db47d75/local/VoyageTrial.exe. 이번 빌드부터 %APPDATA%\VoyageLocalTrial을 쓰며 개발판과 최초 EXE의 저장은 유지하고 자동 이관하지 않는다. local/README.md에 조작법과 경로를 기재했다.
  - ./tools/build-windows-trial.ps1로 격리한 APPDATA에서 EXE를 헤드리스 실행해 실제 버튼 선택, 2턴 저장, 별도 프로세스 재개, 일반 시작을 검증했다. 같은 임시 경로에 --script res://windows-smoke.gd -- write 재시도 시 코드 6으로 거부했고 두 슬롯의 파일 해시가 일치했다. 일반 사용자 저장은 건드리지 않았다.
- R89~90 Godot Windows x64 로컬 시험판 · tools/build-windows-trial.ps1로 개발 폴더 밖의 별도 스테이지에서 4.4.1 릴리스 템플릿과 PNG 200개, JSON 3개를 포함한 단일 실행 파일을 만들었다. 출력 dist/windows-trial/8b3860f4569d40d1ae90696312213df7/local/VoyageTrial.exe (98,631,696바이트). 옆의 SOURCES.md는 그래픽 출처다. 외부 배포하지 않는다.
  - PowerShell 7.4 이상에서 ./tools/build-windows-trial.ps1 실행. 임시 APPDATA로 에디터 설정과 테스트 저장 격리. 완성 EXE를 --headless --script res://windows-smoke.gd로 실행해 유년기 선택 후 전투 진입과 임포트된 무기·배경·인물 로드를 확인했다. 일반 시작도 --headless --quit-after 10으로 별도 검사해 오류 없이 종료했고 다음 빌드부터 해당 검사도 자동화했다. 창 모드와 실제 음향, 다른 PC에서의 호환성은 미검증이다. 일반 실행은 개발판과 같은 사용자 저장 경로를 사용한다.
- R69~80 Godot 전투 효과음 시험판 · Esc 설정에서 전투 효과음을 켤 수 있다. 기본값과 이전 저장의 초기값은 꺼짐이다. 카드 사용, 타격, 방어·파괴, 회복용 짧은 잡음 효과 4종을 별도 난수로 합성한다. 한 행동에 여러 효과가 겹치면 타격을 우선한다. 배경 음악은 포함하지 않았다.
  - game에서 Godot --headless --script test_combat_sfx.gd로 PCM 길이·피크·무음 경계·재생 우선순위·전투 난수 보존을 검증했다. test_preferences.gd 설정 32조합과 이전 파일, test_display.gd 토글·재시작, test_battle_stage.gd, test_motion_ui.gd 통과. 실제 출력 장치에서 음량과 음색은 미검수다.
- R69~80 Godot 연계 도움말 시험판 · 전투 손패의 조건부 고유·직업 기술에 연계 충족 여부와 타수·사용 순서·손패 수 등 관련 수치를 표시한다. 젖음·기름·약화·표식이 필요하면 현재 사용할 수 있는 일부 상태 부여 카드 하나를 안내한다. 이후 에너지나 연속 사용 성공을 보장하지 않는다. 도움말 설정을 끄면 숨긴다.
  - game에서 Godot --headless --script test_chain_sequences.gd로 이전 자동 항해에서 미발동한 6종을 미리 구성한 손패로 순서대로 사용해 추가 효과를 확인했다. 자연 획득 빈도와는 별도다. test_chain_hints.gd의 도움말 설정·비용·상태 보존, test_skill_combat.gd와 test_signatures.gd도 통과했다.
- R81~88 Godot 선술집 영입 후 연계 검증 · 선술집 우선 4인 항해 1,000회, 동료 해금 레벨 13·카드 레벨 5, 새 연계 카드만 골라 두 번째 슬롯에 장착했다. 영입 2,000회, 장별 통과 1000/998/929/735/450회. 연계 27종 모두 제시·장착·사용했고 영입 슬롯에서 직업 기술 21종 전부 사용했다.
  - 조건 충족 상태의 사용은 21종이었다. 기름에 볶은 쌀밥, 다섯 번째 접시, 보강재 연속 타설, 회전 뒤꿈치차기, 물통 릴레이, 양현 협공 6종은 이 자동 전략에서 조건을 충족하지 못했다. 연계를 고려하지 않는 피해 우선 전략이라 조건 난이도 판단은 보류한다.
  - game에서 Godot --headless --script test_recruit_chains.gd -- 1000 110 실행. tools/verify-godot.ps1 -Balance에는 200회 단축 시험을 등록했다. 기존 영입·2년 수련 시험도 함께 실행했다.
- R81~88 Godot 연계 보상 비교 · 같은 시작 시드 1,000쌍에서 무작위 보상 선택은 장별 1000/1000/982/751/455회, 연계 카드 우선은 1000/1000/981/769/481회 통과했다. 완주율 45.5%와 48.1%로, 우선 선택 때만 완주 81회, 무작위 때만 완주 55회다.
  - 무작위와 우선 순으로 신규 카드가 포함된 보상 1126/1057회, 장착 415/1057회, 사용 501/1234회. 양쪽 모두 27종 중 18종만 제시됐다. 1~2장은 동일하다. 항해 레벨 5, 스승 번호 6, 동료 번호 0~3 순환, 수련·방어 우선, 두 번째 슬롯 교체로 제한했다. 진행에 따라 이후 전투와 보상은 달라진다. 실제 플레이 승률이나 전체 직업의 균형을 의미하지 않는다.
  - game에서 Godot --headless --script test_chain_balance.gd -- 1000 110 실행. tools/verify-godot.ps1 -Balance에는 100쌍으로 등록했고 기본 test_balance.gd -- 10 110도 통과했다.
- Godot 연계 카드 시험판 · 7개 직업과 선장·공용에 3~5장마다 1종씩 27종을 더했다. 항해 레벨도 해당 장 이상이어야 한다. 직업 기술 108종, 강화형·저주 등을 포함한 전체 카드 정의 481개다. 기본 카드 481종을 의미하지 않는다.
  - 항해사 소나기 항법 → 물길 잇기 → 공용 젖은 갑판 쓸기로 젖음, 공용 2장 뽑기, 약화를 연계한다. 요리사 재빠른 칼질 → 기름에 볶은 쌀밥은 방어 6을 얻고 에너지 1을 돌려받는다.
  - game에서 Godot --headless --script test_skill_combat.gd로 연계와 강화 240회 검증. test_signatures.gd, test_role_skills.gd, test_skill_training.gd, test_training_ui.gd, test_card_unlocks.gd, test_progression.gd, test_deck_analysis.gd 등 통과. 신규 보상 분포의 장기 난이도는 미검증.
- R69~80 Godot 전투 반응 시험판 · 공격 준비와 전진, 복귀에 맞춰 장착 무기가 함께 움직인다. 피격 시 보이는 인물은 뒤로 밀리고 반대편은 초상화에만 색을 표시한다. 모션 감소 시 두 효과를 생략한다.
  - tools/verify-godot.ps1 -Balance 실행 중 늘어난 직업 카드로 수련 카드가 2쪽에 고정된다는 테스트 가정이 깨졌다. 실제 표시된 버튼을 찾도록 테스트를 수정하고 tools/verify-godot.ps1 -FromTest test_training_ui.gd -Balance로 재개해 나머지 회귀와 밸런스 검증을 통과했다. 두 구간 합산 결과이며 신규 모션은 헤드리스 검증이다.
- R69~80 Godot 영입 장비 시험판 · 선술집 후보와 상세, 해적단 명단, 소형 보관함 배지에 실제 장착 무기 그림을 연결했다. 이미 보유한 무기로 인해 맨손으로 합류하는 후보에게는 배지를 숨긴다. 큰 도감 그림은 유지했다.
  - game에서 Godot --headless --script test_inn_cards.gd, test_crew_panel.gd, test_armory_ui.gd, test_battle_stage.gd 통과. tools/preview-secondary.ps1 -Scene battle로 오른쪽 보조 화면에서 후보 목록과 7인 전투를 확인하고 초상화 밖으로 삐져나온 배지를 수정해 재확인했다.
- R69~80 Godot 장착 무기 표시 시험판 · 전투에서 실제 장비를 따라 Cainos 아이콘과 별도 픽셀 도형을 표시한다. 빈 슬롯은 맨손이며 초상화에 마우스를 올리면 무기 이름과 효과를 확인할 수 있다. 일부 같은 계열은 그림을 공유한다.
  - game에서 Godot 4.4.1 --headless --script test_battle_stage.gd 및 test_pixel_assets.gd, test_weapon_flow.gd, test_crew_panel.gd, test_equipment_flow.gd 통과. 맨손과 낡은 권총의 툴팁, 아이콘 로드, 장비 교환과 저장 확인. 화면 배치는 육안 검수 전이다.
- R69~80 Godot 동료 그래픽 시험판 · Ninja Adventure 51종과 색조 변형을 동료 100명에 배정했다. 100종 모두 별도 원화인 것은 아니다. 선술집·관리 화면의 원형 얼굴과 전투 초상화·대기·공격 자세가 같은 인물 번호를 참조한다. 상점에 상인 초상화와 금화 표시를 적용했다.
  - game에서 Godot 4.4.1 --headless --script test_pixel_assets.gd로 100명 스프라이트와 직업별 소품을 확인했다. inn_cards, battle_stage, shop_flow, crew_panel 통과. tools/preview-secondary.ps1 -Scene battle로 보조 모니터에서 원형 초상화 가장자리를 확인하고 godot-preview.html을 갱신했다.
- R69~80 그래픽 기준 변경 · game/art/SOURCES.md 기준으로 Ninja Adventure를 주 레퍼런스로 확정한다. Cainos 지형·소품·RPG 아이콘을 함께 활용한다. 직업별 아군 8종과 적 5종의 얼굴·대기·공격 자세, 지도 노드 10종, 갑판과 정화 사건에 적용했다. 손에 든 소품은 직업 표식이며 실제 장비와는 별개다.
  - Godot 4.4.1 --headless로 test_pixel_assets.gd, test_battle_stage.gd, test_map.gd 통과. tools/preview-secondary.ps1의 battle과 route를 오른쪽 세로 보조 모니터에서 검증하고 godot-preview.html에 24장 반영. 나머지 화면의 그래픽 통일은 진행 중이다.
- R69~88 Godot 전투 모션 줄이기 시험판 · Esc → 전투 모션 줄이기를 켜면 손패 등장·확대·사용 잔상과 전투 섬광을 생략한다. 피해·방어·회복 수치는 고정 위치에 0.85초간 표시한다. 기본은 꺼짐이며 기존 6바이트 설정을 유지한다.
  - game에서 Godot 4.4.1 --headless --script test_preferences.gd 실행. 설정 16조합, 기존 파일 호환, 백업과 손상 복구 검증. test_display.gd 재시작 후 옵션 유지, test_motion_ui.gd 확대·잔상 생략과 실제 피해 확인. battle_stage, combat_feedback 개별 통과.
- R69~80 Godot 손패 모션 시험판 · 제공된 DEN_OF_TAROT 실행 파일에서 리소스 목록으로 카드 표시·드롭 영역·전투 효과 분리를 확인했다. 실행하거나 코드·에셋을 이식하지 않았다. 새 손패는 0.026초 간격으로 등장하고 마우스 또는 키보드 초점에 0.12초간 확대된다. 즉시 사용하는 카드는 0.24초간 위로 떠서 사라진다. 추가 선택이 필요한 카드의 확정 화면은 기존 동작을 유지한다. 행동자 교체 때 남은 공용 손패는 다시 등장하지 않는다.
  - game에서 Godot 4.4.1 --headless --script test_hand_motion.gd 및 test_motion_ui.gd 실행. 중복 카드 재드로우, 공용 유지, 포커스·입력 차단 방지, 잔상 정리 확인. hand_keys, guard_ui, life, tactics_ui, replay_ui 개별 통과. 실제 모션 속도 체감은 미검수.
- R49~55 Godot 보스 체력 안내 수정 · 2~5장 도감에서 장별 배율 적용 전 수치를 표시하던 문제를 고쳤다. 전투와 도감이 같은 체력 계산식을 사용한다. 결전 준비와 도감에 단계 전환 체력을 표시하고 전투 중에는 다음 경계값을 보여 준다. 체력 584라면 379 이하와 175 이하에서 다음 턴에 전환한다. 난이도나 공격 수치는 변경하지 않았다.
  - game에서 Godot 4.4.1 --headless --script test_boss_health.gd 실행. 장 보스 16종의 브리핑·전투·도감 대조와 1장 4종·추가 도전 4종의 도감 기본값 확인. test_boss_phase.gd에서 최대 체력 71~711의 50%, 65%, 30% 경계 검증. boss_catalog, phase_flow, brief_ui, ledger_ui 개별 통과.
- R56~68 Godot 레벨별 개방 안내 시험판 · 항해 기록부에서 레벨 1~13별 필요 XP, 새로 만날 수 있는 직업별 동료와 스승 수, 직업별 전투 보상 수와 첫 등장 장을 확인한다. 최초 진입 시 다음 개방 레벨을 보여 주며 미발견 항목 이름은 숨긴다.
  - game에서 Godot 4.4.1 --headless --script test_progression.gd 실행. 실제 보상 후보와 13레벨 × 4개 장을 대조하고 누적 동료 100명·스승 20명·단계 개방 카드 139장 검증. test_ledger_ui.gd에서 레벨 2로 13레벨 안내를 확인해도 해금 수준과 저장 세대가 유지됨을 확인했다. card_unlocks, display, life 개별 통과.
- R26~39 Godot 직업별 연계 기술 시험판 · 7개 직업·선장·공용에 3~5장 기술 27종과 수련판 27종을 추가했다. 전술 직후, 소멸 더미, 손패 7장 이상·3장 이하, 공용 2장 이상, 다섯 번째 사용부터, 방어 0, 누적 4타, 적용 중인 지속 카드 조건은 사용 직전에 판정한다. 연계 방어를 손패 예상치에 반영했다. 단계 개방 139종, 전체 정의 427개(강화판·저주 포함)로 기본 카드 500장 목표와는 구분한다.
  - game에서 Godot 4.4.1 --headless --script test_signatures.gd로 기본 기술 362회, test_skill_combat.gd로 수련판 180회와 조건부 방어 예측을 검증했다. role_skills, skill_training, card_unlocks, deck_analysis, ledger_ui, guard_preview, guard_ui, life 개별 통과. 직전 godot-preview.html은 추가 전 캡처 23장이다.
- R26~39 Godot 5장 지속 카드 시험판 · 항해 레벨 5부터 5장 전투 보상에 직업 7종·선장·공용 지속 카드 각 1장 추가. 전술 사용, 카드 소멸, X 공격, 네 번째 카드에 연계해 턴당 한 번 발동한다. 함대 일제 전개의 전원 방어를 X 공격 방어 예측에 반영했다. 지속 카드 총 46종, 단계 개방 대상 112종, 강화·저주 포함 전체 정의 373개.
  - game에서 Godot 4.4.1 --headless --script test_role_powers.gd 실행. 역할별 36종 보상·설치·발동·저장 복구, 정리로 저주 소멸 시 에너지 회수, X 공격과 복제의 중복 발동 방지·방어 예측 확인. card_unlocks, powers, power_rewards, signatures, power_ui, deck_analysis, ledger_ui, x_replay, x_cost, replay_ui 개별 통과.
- R56~68 Godot 보스 도감 시험판 · 항해 기록부 → 발견 도감 → 보스에서 장 보스 20종과 추가 도전 4종의 기본 체력·대응 정보·격파 횟수·최단 격파 턴을 표시한다. 패배는 결산에 남은 최종 상대와 추가 도전 결과만 합산한다. 재도전 전 패배는 집계하지 않는다. 아직 만나지 않은 대상은 장 또는 도전 조건만 공개한다.
  - game에서 Godot 4.4.1 --headless --script test_boss_catalog.gd 실행. 결산 순서에 무관한 최단 기록, 일반전 제외, 패배 기록, 미발견 검색 차단 확인. ledger_ui, archive_reader, catalog_search, event_catalog, boss_brief 개별 통과.
- R81~88 Godot 키보드 접근성 시험판 · 전투 손패의 왼쪽부터 1~9, 0으로 개인·공용 카드에 초점을 옮긴다. 숫자 패드도 지원한다. R은 재굴림, E는 턴 종료로 이동하고 Enter로 실행한다. 비활성 카드와 설정 화면에서는 전투 단축키를 무시한다. 도감은 Ctrl+F로 검색창을 선택하고 설정에서 돌아오면 검색어와 커서 위치를 복구한다.
  - game에서 Godot 4.4.1 --headless --script test_hand_keys.gd 실행. 10칸 이동, 숫자 패드, 비활성 슬롯, Ctrl 조합, 자동 실행 방지와 전투 상태 불변 확인. ledger_ui, display, catalog_search, guard_ui, replay_ui, tactics_ui, heal_ui, power_ui, life 개별 통과. 입력 이벤트 직접 호출 기반이며 물리 키보드·한글 입력기는 미검증.
- R56~68 Godot 결산 업적 시험판 · 결산 직전과 직후를 비교해 이번 인생에서 처음 달성한 업적과 레벨 변화를 기록한다. 새로 열린 동료·스승·카드 수는 여러 레벨을 한 번에 올려도 합산한다. 기존 결산에는 당시의 신규 업적을 추정해서 표시하지 않는다. 현재 개방 대상은 동료 100명, 스승 20명, 연계·직업·지속 카드 103장이다.
  - game에서 Godot 4.4.1 --headless --script test_new_achievements.gd 실행. 첫 패배·누적 달성·중복 방지·숨은 업적 공개 검증. test_card_unlocks.gd에서 1→3레벨 합산과 13레벨 이후 개방 없음, test_ledger_ui.gd에서 재실행 뒤 신규 업적 표시 확인. settlement, achievements, archive_reader, life, logbook 개별 통과.
- R56~68 Godot 사건 도감 시험판 · 항해 기록부 → 발견 도감 → 사건에서 62개 사건의 방문 횟수와 직접 고른 선택지를 확인한다. 여러 인생의 선택을 합산하고 미발견 사건명과 고르지 않은 선택지는 검색에서도 숨긴다. 이전 결산은 방문만 인정한다.
  - game에서 Godot 4.4.1 --headless --script test_event_catalog.gd 실행. 미발견 검색, 이전 기록, 중복과 양쪽 선택 병합 통과. test_purify.gd에서 저장 복구·잘못된 선택 거부·결산 독립성, test_ledger_ui.gd에서 사건 탭 전환 확인. ./tools/verify-godot.ps1 -Balance 전체 회귀 및 첫 손패 9,450개 비교와 6종 대응 시험 통과.
- R40~48 Godot 정화 사건 시험판 · 기존 54개 뒤에 해안 사당 배너와 사건 8개를 추가했다. 10만 베리를 내면 선장 덱 순서상 첫 번째 해제 가능한 저주(빚 독촉·불면)를 지운다. 대상이 없으면 전원 체력 16 회복으로 바뀐다. 항로 정찰과 선택 화면에 실제 대상 또는 회복 효과를 표시한다. 무료 선택은 사건마다 다르다.
  - game에서 Godot 4.4.1 --headless --script test_purify.gd 실행. 8개 사건의 잔액 부족·복수 저주 우선순위·후유증과 낙인 보호·저장 복원 통과. test_events.gd와 test_event_ui.gd로 62개 사건 양쪽 선택 124가지 검증. voyage, forecast, curse_ui, temporary_curse, life 개별 통과. 배너의 실제 화면은 미검수.
- R81~88 Godot 첫 턴 피해 비교 · 선장 고정, 개인 10장 중 4장과 공용 6장 중 2장, 에너지 3, 추가 능력·장비·적 방어 없음. 시험 덱마다 3,150개 손패 조합을 중복 카드 장수대로 가중하고 순수 방어 카드를 제외한 사용 순서를 탐색했다. 손패별 최대 피해의 평균 / 90백분위 / 최고 / 24 이상 비율은 기본 17.18 / 18 / 18 / 0%, 약화 16.51 / 18 / 20 / 0%, 복제 19.25 / 26 / 40 / 25.65%(808회). 각오로 체력 5를 쓰고 폭풍 연타 X5 → 기억의 파도로 40 피해가 나왔다. 수치 제한은 추가하지 않았다. 약화의 생존 이득, 실제 획득 가능성, 주사위와 이후 턴은 제외한 가상 덱 비교다.
  - game에서 Godot 4.4.1 --headless --script test_opening_damage.gd 실행. BUILDS에 덱 목록을 명시하고 총 9,450개 조합의 집계 및 예상 최고값·90백분위·기준 이상 횟수 검증. test_damage_stats.gd에서 빈 표본과 경계값 통과. 두 검사를 tools/verify-godot.ps1 -Balance에 포함했다.
- R26~39 Godot 한시 저주 시험판 · 2~5장 보물에서 항해당 한 번 ‘후유증’을 받고 40만 베리를 얻는 선택을 추가했다. 선장 덱에 들어가며 정리로 전투 중 소멸 가능하고 상점 제거는 불가하다. 정규 전투 3승 뒤 자동 해제되며 재회전·도전은 제외한다. 지도와 덱에서 남은 승수를 확인한다. 결산 시 해제된 저주도 계약 이력으로 도감에 남긴다. 강화·저주 포함 정의 364개.
  - game에서 Godot 4.4.1 --headless --script test_temporary_curse.gd 실행. 장별 계약, 저장 복구, 잘못된 잔여 승수 3종 거부, 중복 승리와 재계약 방지, 자동 해제 검증. curses, curse_ui, curse_route, settlement, archive_reader, deck_analysis, save, life 개별 통과. 보상액은 시험값이다.
- R26~39 Godot 선택 소멸·환급 시험판 · 2레벨 2장부터 공용 ‘정리’는 개인 카드 한 장을 이번 전투에서 소멸시키고 개인 한 장을 뽑는다. 검은 계약과 첫 소멸 보너스가 발동한다. 저주 거래에 영구 제거와 전투 소멸 조건을 따로 표시한다. 시험값으로 빚 독촉은 둘 다 허용, 불면은 상점 제거만, 심해의 낙인은 둘 다 금지했다. 선장 ‘마무리’는 피해 7로 처치 시 실제 낸 에너지 중 최대 1을 환급한다. 강화·저주 포함 정의 363개.
  - game에서 Godot 4.4.1 --headless --script test_cleanup.gd 실행. 대상 제한·할인/보존 슬롯 이동·소멸 피해 예측·버림 덱 검증. test_new_cards.gd에서 무료/유료 × 처치/생존 4경우 통과. card_unlocks, powers, curses, curse_ui, tactics, signatures, deck_analysis, life 개별 통과.
- R26~39 Godot 초과 드로우 시험판 · 전투 준비는 합산 10장에서 중단한다. 선장 전술 파도 방벽(3레벨·3장)은 초과분을 버리고 장당 방어 2를 얻는다. 긴급 인양(4레벨·4장)은 0비용으로 개인 3장을 뽑고 초과분을 버린 뒤 소멸한다. 한 효과에서 버린 카드를 즉시 다시 뽑지 않는다. 실제 손에 들어온 경우만 첫 효과 드로우 재능을 발동한다. 강화·저주 포함 정의 361개.
  - game에서 Godot 4.4.1 --headless --script test_draw_overflow.gd 실행. 개인·공용 합산 상한, 원래 덱으로 버리기, 남은 카드 0~3장의 카드 자체 효과 예상치와 실제 손패·방어·소멸 비교 통과. new_cards, card_unlocks, turn_odds, card_traits, life, deck_analysis, signatures, tactics 개별 통과. 전투 화면의 뽑기 수치는 별도 재능 추가분을 제외한다.
- R26~39 Godot 첫 손패 조합 확률 시험판 · 덱 관리 → 조합 확률에서 첫 행동자를 지정하고 장착 카드 두 장을 선택한다. 개인 4장·공용 2장의 기본 드로우 기준이며 행동자 추첨 확률과 추가 드로우는 제외한다. 같은 덱에서는 비복원 추출을 적용하고 같은 이름의 두 장을 선택하면 두 장 이상 뽑을 확률을 표시한다. 개인·공용 사이에는 독립 확률을 곱한다.
  - game에서 Godot 4.4.1 --headless --script test_pair_odds.gd 실행. 가능한 손패 전수 열거와 대조해 중복·누락·빈 덱·초과 추출 검증. test_deck_management.gd에서 두 덱 조합, 행동자 변경, 복귀와 장착 덱 보존 검증. test_draw_odds.gd, test_life.gd 통과.
- Godot 발견 도감 검색 시험판 · 항해 기록부 → 발견 도감에서 카드·유물·무기·열매·동료의 이름, 효과, 획득 단서를 검색한다. 발견한 카드에는 비용을 표시한다. 예를 들어 ‘비용 x 폭풍’을 입력하면 발견한 폭풍 연타가 나온다. 미발견 항목은 공개 단서만 검색한다. 입력 중 결과와 페이지 버튼만 갱신하고 분류를 바꿔도 검색어를 유지한다. 탭 변경 시 초기화한다.
  - game에서 Godot 4.4.1 --headless --script test_catalog_search.gd 실행. 복수 단어, 대소문자, 숨긴 이름 보호, 분류 조합 통과. test_ledger_ui.gd의 빈 결과와 첫 페이지 복귀, test_archive_reader.gd, test_archive_detail.gd, test_achievements.gd도 통과. 실제 한글 입력기 조작은 미검증.
- R26~39 Godot X 공격 복제 시험판 · 공용 보상에 기억의 파도(3레벨·3장), 재점화(4레벨·4장)를 추가했다. 이번 턴 마지막 X 공격을 공용 공격으로 한 번 복제한다. 확정 전에 비용과 예상 피해·방어를 표시하고 복제 카드를 버린다. 복제한 공격은 다음 복제 대상에서 제외한다. 강화판·저주 포함 정의 359개.
  - game에서 Godot 4.4.1 --headless --script test_x_replay.gd 실행. 폭풍 연타 X3 이후 무료 복제는 12 피해, 에너지 2 재지불은 8 피해. 재복제 방지, 턴 초기화, 비용 표시와 버린 카드 검증. deck_analysis, save, life, x_cost, card_unlocks, signatures, role_powers 개별 통과. 복제 추가 후 ./tools/verify-godot.ps1 -Balance 전체 회귀와 6종 비교 시험 통과. 실행 중 손패에 원본명·타수·방어 증가량을 표시하고 사용 기록과 맞지 않는 복제 저장을 거부하도록 보완했다. 보완 후 test_replay_ui.gd(철벽 돌파 무료 복제 취소, 재점화 확정), test_x_replay.gd(중간 저장 복구와 손상 5종 거부), test_save.gd를 별도 실행해 통과했다.
- R26~39 Godot X 비용 시험판 · 2레벨 3장부터 폭풍 연타·만선 포격, 4레벨 4장부터 철벽 돌파·추적 포화가 보상 후보에 추가된다. 강화판과 저주 포함 카드 정의 357개. 남은 에너지가 1 이상일 때 전부 지불해 X회 공격한다. 할인은 적용하지 않고 별빛 유리병은 남겨 둔다. 덱 비용 분포에서 X를 따로 표시한다.
  - game에서 Godot 4.4.1 --headless --script test_x_cost.gd 실행. 에너지 0·1·3·10에서 방어도, 무기, 수비 획득, 표식과 피해 예측 일치 확인. test_new_cards, signatures, weapon_traits, role_powers, card_unlocks, deck_management, reward_compare, life, deck_analysis, reward_tiles 개별 검사 통과. ./tools/verify-godot.ps1 -Balance로 전체 회귀 및 6종 비교 시험 통과. 실행 중 X 카드 손패에 현재 타수와 방어 증가량을 추가하고 공격 방어 계산을 공통화했다. 수정 후 test_x_cost.gd, test_extra_roles.gd, test_guard_ui.gd, test_fruit_combat.gd, test_battle_traits.gd 재검사 통과. 에너지 3에 철벽 돌파, 첫 공격 특성, 젖음·빙결 열매, 연환권 동료 조합으로 방어 2→20을 예측·실행 비교했다.
- R26~39 Godot 행동 주사위 시험판 · 첫 턴은 균등 추첨하고 이후 생존자별 대기 1턴마다 기본 가중치 1에 0.5를 더한다. 재굴림은 직전 후보를 제외하며 최종 행동자만 턴이 끝날 때 대기를 초기화한다. 개인 기본 손패는 보존분 포함 4장, 추가 드로우 별도다. 공용 손패를 유지하고 다음 턴·재굴림 확률과 대기 턴을 구분해 표시한다. 기존 저장은 대기 0으로 시작한다.
  - game에서 Godot 4.4.1 --headless --script test_weighted_roll.gd 실행. 다음 턴과 재굴림 각각 3,000회 표본, 원본과 난수 보존, 재굴림 후 최종 행동자, 잘못된 저장 거부 확인. ./tools/preview-secondary.ps1 -Scene battle로 오른쪽 보조 화면 7인 확률 패널 1160×636 확인. ./tools/verify-godot.ps1 -Balance 전체 통과. 아래 수련 전략 비교 수치는 균등 추첨 시점의 기록이다.
- R49~55·81~88 Godot 심화 모의전 시험판 · 기존 88 체력 모의전을 유지하고 선택형 180 체력 훈련선을 추가했다. 4턴 안에 승리하면 목표 달성, 이후 승리하면 완주로 기록한다. 제한 이후에도 카드를 사용할 수 있고 승패와 무관하게 자원을 유지한다.
  - game에서 Godot 4.4.1 --headless --script test_year_balance.gd -- 100 110 challenge 실행. 기존 비교와 같은 1,000회 중 심화전 진입 732회 모두 승리, 4턴 목표는 4인 정원 255/360, 7인 정원 230/372로 합계 485/732(66.3%). 자동 플레이 기준이고 정원별 5장 완주 횟수는 기존 모의전과 동일했다. test_duel_challenge.gd에서 4·5턴 경계와 패배, 저장 복원 확인. ./tools/preview-secondary.ps1 -Scene battle로 오른쪽 보조 화면의 등대 표시 확인. ./tools/verify-godot.ps1 -Balance 전체 통과.
- R49~55·81~88 Godot 수련 비교 시험판 · 강화할 기술이 없는 동료에게 직업 기술을 제시한다. 고정·열매·저주·강화 카드를 보호하며 기존 카드를 보관하거나 새 기술만 보관할 수 있다. 훈련 전후 효과 표시와 열매 수련의 잠재력 발동을 연결했다.
  - game에서 Godot 4.4.1 --headless --script test_year_balance.gd -- 100 110 실행. 같은 시작 시드 100개 × 정원 2종 × 전략 5종, 총 1,000회. 4인/7인 정원별 완주 횟수는 개인 수련 제외 52/40, 방어 59/48, 절벽 기술 즉시 장착 39/45, 사원 패기 72/78, 유료 후보 우선 45/32. 7인은 확장 유물 선지급. 4장 도달은 각각 90/93회로 전략 간 일치했다. 유료 후보는 비용이 부족하면 무료 기술을 택했다. 카드 사용 방식이 고정된 자동 플레이이므로 실제 유저 승률로 해석하지 않는다. 모의전은 732회 모두 승리해 난이도 검토 필요.
  - test_year_choices, test_year_flow, test_year_duel, test_awakening, test_life 통과. 7개 직업 기술 습득, 보관, 중복 결제 방지, 재회 수입과 작별 처리 확인. 전체 회귀는 미실행.
- R49~55 Godot 등대 재회 시험판 · 17세 선장이 동료를 차례로 맞이한다. 개인 사건에서 한 선택과 직업에 따라 인사가 달라진다. 마지막 동료 뒤에는 88 체력 훈련선이 선장 단타·동료 2연타·전원 공격을 반복한다. 강화 기술을 먼저 뽑도록 배치하되 저주를 밀어내지 않는다. 모의전은 승패 모두 자원과 항로 진행도를 유지하며 전리품을 지급하지 않는다. 이전 전투 카드 사용량이 다음 전투에 재합산되던 문제도 수정했다.
  - game에서 Godot 4.4.1 --headless --script test_year_duel.gd 및 test_year_flow.gd 실행. 동료 100명 선택별 대사 차이, 재회 순서, 전투 저장 복원, 승패와 자원 보존 확인. test_life, test_save, test_settlement, test_echoes, test_logbook, test_personal_stories 통과. ./tools/preview-secondary.ps1 -Scene battle로 오른쪽 보조 화면에서 17세 재회 확인. 이번 변경 후 전체 회귀와 개인 수련을 포함한 난이도 비교는 남아 있다.
- R49~55 Godot 4장 전환 시험판 · 3장 승리 후 성장 방향을 선택하면 유년기 첫 선택에 따른 이별을 거쳐 선장과 동료마다 절벽 훈련장 또는 해안 사원을 배정한다. 무료 후보 두 개와 15만 베리로 추가 공개하는 세 번째 후보를 제공한다. 장소를 바꿔도 같은 사람에게 재청구하지 않는다. 장비를 유지하고 수련별 체력·첫 턴 방어·기술 강화·패기·열매 효과를 적용한다. 17세 재회 뒤 항해 기록에 이별과 수련 결과가 남는다.
  - game에서 Godot 4.4.1 --headless --script test_year_flow.gd 실행. UI 진입, 결제, 재시작 가능한 저장 복원, 잘못된 순번 거부, 강화와 방어 적용, 무기 보존 확인. test_life, test_save, test_training_ui 통과. ./tools/preview-secondary.ps1 -Scene battle에서 보조 화면 4종 배너 확인. 자동 시뮬레이션은 기존 advance 직접 호출로 개인 수련을 제외한다. 개별 재회 연출·특별 전투 및 추가 성장 반영 밸런스 검증은 남아 있다.
- R56~80 Godot 턴 종료 예측 시험판 · 적 행동 옆에 지금 턴을 종료하면 바뀌는 아군·적 체력과 승패 예상을 표시한다. 복제한 상태에서 실제 적 행동 처리를 실행한다. 다음 턴 주사위, 카드 뽑기와 야식 발동 직전까지가 범위다.
  - game에서 Godot 4.4.1 --headless --script test_enemy_forecast.gd 및 test_enemy_forecast_ui.gd 실행. 광역·다단 공격, 반격, 상태 효과 등 23개 사례에서 원본과 난수 순서를 보존하고 실제 결과와 일치했다. 부분·완전 방어와 패배 경고 확인. ./tools/preview-secondary.ps1 -Scene battle로 오른쪽 보조 화면에서 기본 전장 1160×292 유지 확인. ./tools/verify-godot.ps1 -Balance 전체 통과.
- R56~80 Godot 방어 미리보기 시험판 · 기본 방어 수치가 있는 카드에서 현재 대상과 획득 방어를 표시한다. 전원 방어는 생존자 합계로 표기한다. 카드의 고정 설명은 도움말에서 확인한다. 기본 방어 계산을 실제 사용과 공유하며 조건부 공격 부가 효과와 카드 사용 후 별도 발동하는 지속·고유기 효과는 예측에서 제외한다.
  - game에서 Godot 4.4.1 --headless --script test_guard_preview.gd 및 test_guard_ui.gd 실행. 재능 5종, 대상 전환, 공용 엄호 7+2, 원본 불변과 클릭 결과 일치 확인. test_card_traits, test_signatures, test_upgraded_cards, test_roles, test_heal_ui, test_life 통과. ./tools/preview-secondary.ps1 -Scene battle로 오른쪽 보조 화면에서 방어·회복 손패 1160×636 확인. 이번 변경 후 전체 회귀는 미실행.
- R56~80 Godot 즉시 회복 시험판 · 붕대·응급처치·응급 봉합·긴급 수술·특제 정식·간식 사용 전 체력 변화, 선의의 초과 회복 방어, 요리사의 다음 공격 보너스를 손패에 표시한다. 실제 회복과 같은 계산을 쓰며 출혈 및 해제, 마지막 에너지 소비, 처방과 배식을 반영한다. 예측 범위는 카드 자체의 즉시 회복까지로 이후 별도 지속 효과와 다음 턴 야식은 제외한다.
  - game에서 Godot 4.4.1 --headless --script test_heal_preview.gd 및 test_heal_ui.gd 실행. 선장 체력이 3 부족할 때 붕대 미리보기와 클릭 결과가 체력 +3·방어 +2로 일치했다. 검사 행동 턴 방어를 열매 시험 기대값에 반영하고 test_fruit_ui 3회 재검증 후 ./tools/verify-godot.ps1 -Balance 전체 단일 실행 통과. 해적단·덱 관리·엔딩·저장 재시작과 밸런스 5종 포함.
- R56~80 Godot 해적단 시험판 · 항로·결전 준비에서 전원 체력, 무기, 고유기와 패시브를 보고 개인 덱과 무기로 바로 이동한다. 영입 상세에도 패시브를 표시한다. 전투 중 고정 카드 위치에 의존하던 판정을 생존 동료의 역할 기준으로 변경했다. 저장 복원 시 승선 명단에서 역할을 재구성한다.
  - 선의는 초과 회복을 대상 방어로 전환한다. 항해사는 재굴림 후 새 행동자에게 방어 2, 검사와 저격수는 턴 시작 행동자로 뽑혔을 때 자신에게 방어 2를 주는 시험 수치다. 요리사·선목수·격투가의 기존 효과도 역할에 연결했다.
  - game에서 Godot 4.4.1 --headless --script test_crew_passives.gd 및 test_crew_panel.gd 실행. 구 저장 복원, 관리 이동, 역할·사망 조건 통과. ./tools/preview-secondary.ps1 -Scene battle로 오른쪽 보조 화면 7명 1160×636 확인. ./tools/verify-godot.ps1 -Balance 진행 중 추가 방어에 맞춰 다인전·유물·보스 부위·격투가 기대값 수정 후 개별 재검증, 이후 항목 분할 실행. 자동 모집 40회씩 4인 20승·7인 15승. 단일 실행 전체 재검증은 남아 있다.
- R56~80 Godot 덱 관리 시험판 · 개인·공용 덱의 기본 비용 분포(0·1·2·3 이상), 평균, 분류별 장수를 표시한다. 보관함은 6장씩 넘긴다. 교체 대상을 가리키면 변경 후 분포와 평균을 비교하며 초점을 벗어나면 복원한다. 장착 카드와 교체 예정 카드의 1장 이상 등장 확률은 해당 덱에서 기본 개인 4장·공용 2장을 새로 뽑는 조건이다. 행동자 주사위, 기존 손패와 추가 드로우는 제외한다. 저주는 데이터상 기본 비용 0으로 집계한다.
  - game에서 Godot 4.4.1 --headless --script test_deck_analysis.gd 및 test_deck_management.gd 실행. 353종 집계, 원본 보존, 공용 확률 표시, 페이지 유지, 취소와 교체 일치 확인. test_draw_odds, test_limit_ui, test_cards, test_profile_unlocks, test_curse_route, test_life 통과. ./tools/preview-secondary.ps1 -Scene battle로 오른쪽 보조 화면에서 확률 문구 추가 전 7인 덱 관리·교체 1160×636 확인. 변경 후 전체 회귀는 미실행.
- R56~80 Godot 전투 보상 시험판 · 카드 종류 배지와 개인·공용 색상을 적용했다. 7장 이상은 3열로 표시하며 후보 수를 줄이지 않는다. 교체 전 기존 카드에 초점을 맞추면 비용 차이를 표시하고, 한도 도달·교체 불가·건너뛰기 실제 회복 합계를 안내한다. 미리보기와 장착의 슬롯 검증을 통합했다.
  - game에서 Godot 4.4.1 --headless --script test_reward_compare.gd 및 test_reward_tiles.gd 실행. 보관 한도, 고정 슬롯, 저주, 비교 결과 불변, 취소와 회복 일치 확인. test_limit_ui, test_inn, test_elite_rewards, test_life 통과. ./tools/preview-secondary.ps1 -Scene battle로 오른쪽 보조 화면에서 6장·10장 보상과 교체 각각 1160×636 확인. 이번 변경 후 전체 회귀는 미실행.
- R56~80 Godot 보물 시험판 · 자동 보관 무기를 선택 보상과 구분하고 금화 선택 후 잔액과 회복 총량을 표시한다. 보물지기 약통은 기본 회복 적용 뒤 선장 체력 절반 이하일 때만 예측에 반영한다.
  - game에서 Godot 4.4.1 --headless --script test_treasure_preview.gd 및 test_treasure_ui.gd 실행. 약통 경계, 무기 보존, 금화·회복·유물의 배타 선택 통과. ./tools/preview-secondary.ps1 -Scene battle로 오른쪽 보조 화면에서 유물 3개·열매·계약 포함 1160×636 확인.
  - ./tools/verify-godot.ps1 -Balance 실행 중 test_life가 인연 회상 버튼만 반복해 중단됐다. 자동 플레이가 실제 응답 버튼을 찾도록 수정한 뒤 해당 시험을 재실행해 엔딩 도달 확인. 이어서 남은 재시작 및 밸런스 5종도 분할 실행해 통과했다.
- R56~80 Godot 인연 시험판 · 재회 시 회중시계 옆에 유년기 사건명과 당시 고른 행동을 표시한다. ‘그날 돌아보기’로 과거 상황을 펼쳐도 선택을 소모하지 않는다. 지불 조건, 귀향검·단순 지급 카드 중복, 선장 보관함 한도에 따른 교체 여부도 안내한다.
  - game에서 Godot 4.4.1 --headless --script test_reunion_ui.gd --quit-after 120 실행. 100개 사건 × 3개 분기의 문구와 선택지 600개, 자원 부족 잠금 및 중복 표시 확인. 첫 사건 6가지 응답을 실제 클릭해 회상 토글과 일지 기록 검증. test_echoes, test_echo_cards, test_memory_book, test_limit_ui, test_voyage 통과. ./tools/preview-secondary.ps1 -Scene battle로 오른쪽 보조 화면에서 재회 1160×636 확인. 이번 변경 후 전체 회귀는 미실행.
- R56~80 Godot 사건 시험판 · 사건 54개에 새벽 항구·폭풍·구조선 배너를 변형해 연결했다. 선택 후 잔액과 실제 체력 증가 합계, 구조 대상 또는 부족액을 미리 표시한다. 귀향검과 일반 무기 29개를 보관 중일 때 남은 한 개를 발견하지 못하던 문제도 수정했다.
  - game에서 Godot 4.4.1 --headless --script test_event_ui.gd --quit-after 120 실행. 108개 선택을 눌러 미리보기 전후 원본 불변, 잔액과 체력 일치, 비용 부족 잠금 확인. test_events, test_forecast, test_relic_port, test_voyage 통과. ./tools/preview-secondary.ps1 -Scene battle로 오른쪽 보조 화면에서 사건 24·34·44 각각 1160×636 확인. 이번 변경 후 전체 회귀는 미실행.
- R56~80 Godot 정비 시험판 · 휴식·수련·의무실을 해먹·훈련 인형·구급함으로 표시했다. 선택 전 마우스나 키보드 초점으로 체력 상한을 반영한 실제 회복 합계와 개인별 증가량을 확인한다. 미리보기와 실제 적용이 같은 계산을 사용한다. 선의가 없으면 의무실 잠금, 교대 종이 있으면 서로 다른 행동 두 번을 허용한다.
  - game에서 Godot 4.4.1 --headless --script test_camp_preview.gd 및 test_camp_ui.gd 실행. 재능 54·58, 미리보기 불변, 선택 제한, 2차 행동 갱신 통과. ./tools/preview-secondary.ps1 -Scene battle로 오른쪽 보조 화면 7인 회복 합계 61, 동료 대화 포함 1160×636 확인. ./tools/verify-godot.ps1 -Balance 전체 통과(무기·선술집 포함, 프로세스 재시작, 증원 20쌍과 부위 전투 640회 등). 정식판 완료 판정은 보류.
- R56~80 Godot 선술집 시험판 · 100명 프로필에 직업과 외모를 조합한 벡터 초상화를 연결했다. 영입 전 후보의 대사·보유 무기·전용기를 비교하고 개인 덱에서 마우스, 키보드 초점, 클릭으로 카드별 비용과 효과를 확인한다. 중복 카드는 수량으로 묶었다.
  - game에서 Godot 4.4.1 --headless --script test_inn_cards.gd 실행. 후보 4명 상세와 복귀, 카드 탐색, 원본 상태 보존, 100명 그리기 확인. 얼굴 음영 다각형 오류 수정 후 test_inn, test_profile_flow, test_party_flow, test_armory_ui 포함 5종 통과. ./tools/preview-secondary.ps1 -Scene battle로 오른쪽 보조 화면에서 후보 4명·상세 각각 1160×636 확인. 전체 회귀는 별도.
- R56~80 Godot 무기 관리 시험판 · 기본·발견 무기 30종과 귀향검에 개별 아이콘을 적용했다. 보관함은 한 쪽 6개씩 표시하고 마우스 또는 키보드 초점으로 첫 타격 차이와 조건을 비교한다. 귀향검은 검술 효과를 별도로 안내한다. 무기 판매와 대장간은 추가하지 않았다.
  - game에서 Godot 4.4.1 --headless --script test_armory_ui.gd 실행. 31종 대응, 마지막 쪽 장착 후 쪽 보정, 동료 교환, 해제와 복귀 통과. test_equipment_flow, test_brief_ui, test_weapon_flow, test_gift_ui도 통과. ./tools/preview-secondary.ps1 -Scene battle로 오른쪽 보조 화면에서 7명·27개 보관 시 1160×636 배치 확인. 전체 회귀는 이번 변경에서 미실행.
- R56~80 Godot 상점·보물·유물 시험판 · 유물 33종에 고유 아이콘을 연결했다. 시작 선물과 겹치는 4종은 같은 그림을 사용한다. 상점과 보물에서 유물을 가로로 비교하고 보유 유물은 두 열로 살펴볼 수 있다. 상점은 공용 카드의 사용 효과도 표시한다.
  - 상점에서 유물에 마우스를 올리거나 키보드로 초점을 옮기면 하단 상인이 가격 변동과 구매 후 잔액 또는 부족한 금액을 안내한다. 실제 결제는 선택할 때만 처리한다. 지도와 상점의 공통 상단 표시줄에 장·나이·직업별 체력·소지금·시작 선물을 표시한다. 인물 이름과 장비는 체력에 마우스를 올려 확인한다.
  - ./tools/verify-godot.ps1 -Balance 의 test_market_tiles, test_relic_flow에서 아이콘 매핑·가격 안내·구매 전후 잔액·장착 목록을 검증한다. ./tools/preview-secondary.ps1 -Scene battle 로 보조 모니터에서 7인 편성 상점과 유물 전체를 렌더링해 game/.shop-check.png와 game/.relic-icons.png를 확인했다.
- R18·R69~80 Godot 시작 선물 시험판 · 포대기 속 아기가 왼쪽 화면 밖으로 잘려 보이던 좌표 오류를 수정했다. 첫 화면 중앙의 아기 아래에 선물 3개를 나란히 배치했다. 30종에 각각 다른 벡터 아이콘을 연결하고 이름과 효과를 함께 표시한다. 항해 중 유물 화면에서 선택한 선물의 아이콘과 설명을 다시 확인할 수 있다.
  - ./tools/verify-godot.ps1 -Balance 의 test_gift_ui에서 너비 880의 큰 글씨 모드로 모든 선물 설명이 영역 안에 들어오는지, 키보드 초점과 선택이 정상인지 검사한다. ./tools/preview-secondary.ps1 -Scene battle 로 오른쪽 보조 모니터에서 시작 화면과 아이콘 모음을 렌더링했다. game/.gift-choice.png와 game/.gift-icons.png에서 배치와 30종을 확인했다.
- R69~80 Godot 전투 피드백 시험판 · 카드 사용 전후 체력과 방어 변화를 비교해 타격·회복·방어 획득·적 방어 감소 수치를 표시한다. 다단 공격은 실제 체력 변화 합계로 표시한다. 전투가 끝나면 결산 화면을 우선한다. 화면 밖 인물의 효과는 원형 초상화에 표시한다.
  - 적 화면에서 카드를 사용해도 시점이 유지된다. 아군 초상화를 누르거나 턴이 넘어가면 아군으로 돌아온다. 2~5장 보스 증원 중 적 화면에 장별 호위병과 남은 내구도가 나타나며 격퇴하면 사라진다.
  - ./tools/verify-godot.ps1 -Balance 의 test_combat_feedback, test_battle_stage, test_part_ui에서 체력·방어 변화와 시점, 호위병 표시를 확인한다. ./tools/preview-secondary.ps1 -Scene battle 로 보조 화면에서 5장 증원과 실제 피격 효과를 game/.battle-impact.png로 확인했다. 프레임 대기 중 미리보기가 끝나는 문제를 수정하고 마지막 장면까지 검사한다.
- R69~80 Godot 전투 무대 시험판 · 아군은 노을 갑판에 표시하고 적은 오른쪽 요새 배경에 따로 그린다. 왼쪽 원형 초상화로 대상을 고르며 체력과 방어를 확인한다. 오른쪽 초상화를 누르거나 무대를 오른쪽으로 밀면 적을 확인한다. 왼쪽으로 밀면 아군 화면이 돌아온다. 턴 종료 직후 적을 0.7초 표시한다. 적은 공통 가면 제독 임시 모델이고 아군은 직업별 모델이다.
  - test_battle_stage, test_display와 전체 회귀 검사를 수행했다. ./tools/preview-secondary.ps1 -Scene battle 로 아군·적·7인 전투를 확인한다. 자동 검사는 창 없는 모드로 실행한다. 그래픽 검사는 메인 화면을 피하고 오른쪽 세로형 보조 모니터에서만 실행한다. 960×540 창의 위치 (1980, 319)와 실제 보조 화면 판정을 확인했다.
- R56~80 Godot 항해 지도 시험판 · 각 행 사이에서 항로가 합쳐졌다가 다시 갈라지도록 수평·수직 점선과 반경 7px 이내의 둥근 모서리로 그린다. 서로 교차하는 대각선을 없앴다. 다음 행의 모든 후보가 열리는 기존 규칙을 유지했다.
  - 직전 방문 지점을 하단에 남기고 7개 행을 표시한다. 지나온 경로는 실제로 고른 섬만 금색으로 연결한다. 현재 후보에 마우스를 올리거나 키보드로 초점을 옮기면 접근 경로가 실선으로 바뀐다. 스크롤로 현재 위치가 화면 밖으로 나가면 왼쪽 조준점 버튼으로 돌아온다.
  - ./tools/verify-godot.ps1 -Balance 의 test_route_lines, test_route_history, test_map에서 174개 경로의 대칭·방향, 장별 이동 기록 복원과 재사용, 입력·스크롤을 검사한다. ./tools/preview-secondary.ps1 -Scene route 로 7행과 4갈래가 함께 있는 장면을 렌더링해 game/.route-check.png에서 확인했다.
- R49~55 Godot 보스 증원 시험판 · 2~5장 일반 보스 16전에서 2단계 진입 시 한 번만 지원군이 등장한다. 체력을 크게 깎아 바로 3단계에 진입해도 한 번만 합류한다. 유년기와 숨겨진 결전에는 등장하지 않는다. 기존 전투 저장에 증원 정보가 없으면 해당 전투에서는 생략한다.
  - 결전 준비에서 지원군과 효과를 확인한다. 등장 직후 플레이어에게 대응할 턴을 주고, 지원군이 남아 있으면 적 행동 후 방어가 4·5·6·7 추가된다. 공격 카드 한 장당 지원군 내구도가 1 감소한다. 다단 공격도 한 번으로 계산한다. 2·3·4·5장 순서로 2·3·4·5장을 쓰면 격퇴하고 에너지 1을 즉시 돌려받는다. 공격 카드에 남은 내구도 감소 또는 격퇴 보상을 표시한다.
  - ./tools/verify-godot.ps1 -Balance 의 test_boss_support, test_part_ui에서 발동·방어·다단 공격·복원·화면 입력을 확인한다. test_part_balance는 부위 효과만 비교하도록 증원을 끈다. test_support_balance는 기본 20쌍, Godot에서 --headless --path game --script test_support_balance.gd -- 200 으로 200쌍을 재현한다.
  - 스승 6번·첫 동료 1번, 수련·방어 우선, 매 턴 가능한 부위 공격을 하는 고정 전략으로 같은 시드 200쌍을 비교했다. 증원 미적용→적용 시 4장 통과 194→196회, 5장 완주 154→160회였다. 13쌍은 패배에서 승리로, 7쌍은 승리에서 패배로 바뀌었다. 한 전략의 자동 진행 결과로 전체 이용자 난이도는 판단하지 않았다.
- R49~55 Godot 보스 부위 시험판 · 2~5장 일반 보스 16전에 장별 파괴 부위를 적용했다. 결전 준비에서 효과를 보고 전투 중 ‘부위 공격’을 선택한다. 턴당 한 번 에너지 1을 소모하며 적 본체에는 피해를 주지 않는다. 2·3장은 두 번, 4·5장은 세 번 공격하면 현재 턴부터 남은 전투 동안 적의 타격당 피해가 2 줄어든다. 양수 피해의 최솟값은 1이다. 기존에 견문색으로 피할 수 있던 공격은 계속 피한다. 유년기와 숨겨진 결전은 제외했다.
  - ./tools/verify-godot.ps1 -Balance 의 test_boss_parts와 test_part_ui에서 16전의 예고·실피해·재사용 방지·저장 복원·화면 조작을 확인한다. 기존에 저장한 부위 없는 진행 중 전투는 그대로 이어진다.
  - test_part_balance에서 장별 4명 × 시드 110~129로 부위를 무시하는 경우와 즉시 공격하는 경우를 비교했다. 각 80회 중 승리 수는 2장 80→80, 3장 67→80, 4장 1→5, 5장 0→0이다. 출항 덱과 장별 공격 성장만 사용하고 항로 보상과 영입을 건너뛴 단독 보스전이다. 후반 기본 덱의 한계가 나타났으며 실제 항해 승률과 구분한다.
- Godot 지속 카드 시험판 · 직업 7종과 선장·공용에 각각 3장을 추가했다. 지속 카드 총 37장, 강화판·저주 포함 카드 정의 353개다. 새 지속 카드는 항해 레벨과 현재 장이 모두 2·3·4 이상일 때 차례로 보상에 등장한다.
  - 설치 후 같은 전투에서 지속 이외의 카드를 사용할 때마다 조건을 판정한다. 개인 효과는 설치자가 행동할 때, 공용 효과는 누구든 행동할 때 각 카드가 턴당 한 번 발동한다. 한 번에 여러 조건이 충족되면 모두 적용한다. 덱 → 지속에서 이번 턴 발동 여부를 확인할 수 있다.
  - 예를 들어 검사 ‘쌍검의 박자’를 설치한 뒤 다단 공격을 쓰면 에너지를 1 돌려받는다. 공용 ‘삼박자 노젓기’까지 설치하고 세 번째 카드로 다단 공격을 쓰면 두 장에서 각각 1씩 돌려받는다.
  - ./tools/verify-godot.ps1 -Balance 의 test_role_powers에서 신규 27장의 해금·보상·설치·효과·이어하기·턴 초기화를 검사한다. test_powers, test_power_ui, test_power_rewards는 기존 효과·덱 조회·보상과의 호환성을 확인한다.
- Godot 카드 수련 시험판 · 기존 기본 카드 5장에 더해 선장·공용·동료 직업 카드 54장을 1회 강화할 수 있다. 16장은 피해, 11장은 방어, 27장은 추가 효과를 높인다. 강화판을 포함한 카드 정의는 326개다. 이번에 늘어난 54개는 기존 카드의 강화판이며 500장 목표를 완료 처리하지 않았다.
  - 전투 보상에서 직업 카드를 장착하고 수련 → 카드 한 장 강화에서 소유자와 증가량을 확인한다. 여섯 장씩 넘겨 볼 수 있다. ‘검집 밀치기’는 조건부 자기 방어가 5에서 7로 오른다. 장착하거나 보관 중인 강화판의 원본은 전투 보상에서 제외된다. 잠재력 효과로도 강화할 수 있다.
  - ./tools/verify-godot.ps1 -Balance 의 test_skill_training, test_skill_combat, test_training_ui, test_awakening에서 54장 획득·강화·저장·재등장 방지, 개인 및 공용 손패 120회 사용, 화면 전환과 잠재력 우선순위를 확인한다.
- Godot 직업·선장·공용 카드 시험판 · 7개 직업에 각 6장, 선장과 공용에 각 6장을 추가했다. 고유 카드와 달리 교체와 보관이 가능하다. 강화판·저주 포함 카드 정의는 272개다. 500장 목표와 모든 조합의 밸런스 검증은 남아 있다.
  - 각 묶음은 항해 레벨 1·2·2·3·4·5와 2·2·3·3·4·5장 조건을 모두 충족하면 해당 인물 또는 공용 전투 보상 후보에 들어간다. 미발견 카드는 발견 도감에서 개방 조건을 확인할 수 있다.
  - 전투 중 현재 비용으로 사용 가능하고 추가 효과 조건이 맞으면 ‘연계 가능’이 뜬다. 예를 들어 공용 ‘소화조 출동’을 첫 카드로 내면 적이 3턴 젖는다. 이어 ‘그물 투척’을 쓰면 약화가 2턴 적용된다. 선장은 ‘선두 정찰’로 표식을 걸고 ‘교차 포격’으로 공용 카드를 뽑을 수 있다.
  - ./tools/verify-godot.ps1 -Balance 의 test_role_skills에서 54장 전체의 보상·장착·저장·다른 직업으로의 잘못된 배정을 확인한다. test_signatures에서 기존 고유 카드 포함 154장을 조건별로 308회 사용하고 test_status_ui에서 공용 2장 연계를 확인한다.
- Godot 조건부 유물 시험판 · 일반 유물을 17종에서 33종으로 확장했다. 전투 시작 6종, 승리 5종, 기항 5종을 추가했다. 지도 → 유물에서 발동 시점별로 분류하고 6개 단위로 넘길 수 있다. 시작 선물은 상단에 별도로 표시한다.
  - 승전 북을 보유하고 강적을 이기면 지도에 다음 전투 개인 카드 +1장이 표시된다. 다음 전투 승리 후 소모한다. 훈련용 모래시계는 정비에서 수련을 선택하고 출항할 때만 적용된다. 지도에서 재굴림과 일반전 방어·에너지 보너스도 확인할 수 있다.
  - ./tools/verify-godot.ps1 -Balance 에 test_relic_opening, test_relic_victory, test_relic_port를 추가했다. test_relics, test_relic_flow, test_elite_rewards와 함께 발동 경계·중첩·중복 방지·유물 목록 탐색·저장 복원을 확인한다.
- Godot 항해 사건 시험판 · 항구 거래, 폭풍과 암초, 실종자 구조 사건을 10개씩 추가했다. 총 54개 사건의 양쪽 선택을 구현했다. 기존 24개의 번호는 유지한다. 보급·대피·훈련·정찰·연회·응급처치·인양·투자 보상이 추가됐다.
  - 2~4장 사건 ‘빈 배로 가는 상단’에서 돛감 지분을 사면 10만 베리를 지불한다. 지도에 회수 예정 금액이 뜨며 저장 후 이어서 플레이해도 다음 장에 건당 30만 베리를 한 번 받는다. 5장에서는 즉시 20만 베리를 받는다. 정찰할 사건이 더 없거나 인양할 무기가 없으면 다음 전투 개인 카드 2장으로 바뀐다.
  - ./tools/verify-godot.ps1 -Balance 의 test_events는 108개 선택을 실행하고 신규 효과·저장 복원·최종 장 정산과 무기 소진을 검사한다. test_ascension_route는 승천별 사건 중복을 확인한다.
- R26~48·R56~68 선술집 동료 100명 시험판 · 항해 레벨 8~12에 직업별 1명씩, 13에 항해사와 검사 각 1명을 추가한다. 새 인생부터 37명이 더 등장한다. 고유 카드 100장, 개인 사건 100개, 선택별 후일담 200개를 연결했다. 강화판과 저주를 포함한 카드 정의는 218개로 500장 목표가 남아 있다.
  - 선술집 → 영입 → 정비에서 개인 사건 선택 → 완주 → 결산 후 항해 기록부 → 발견 도감 → 동료에서 후일담 발견 수를 확인한다. 같은 선택으로 두 번 완주해도 1/2, 반대 선택으로 완주하면 2/2다. 패배는 후일담에 포함하지 않는다. 미발견 고유 카드는 직업과 개방 레벨을 표시한다.
  - ./tools/verify-godot.ps1 -Balance 로 재현한다. test_crew_profiles, test_profile_unlocks, test_signatures, test_personal_stories, test_ledger_ui, test_archive_reader에서 13단계 해금·이전 저장 호환·고유 카드 200회 사용·후일담 집계·도감 필터를 검증한다.
- R26~48·R56~68 선술집 동료 63명 시험판 · 항해 레벨 5~7에 각 직업 한 명씩 7명, 총 21명을 추가 개방한다. 새 인생부터 후보에 합류하고, 이전 인생의 후보와 장착 덱은 유지된다. 인물별 고유 카드 63장, 개인 사건 63개, 후일담 126개가 연결됐다. 강화판과 저주 포함 카드 정의는 181개다. 100명·500장 목표는 남아 있다.
  - 항해 기록부 → 발견 도감에서 발견 여부로 목록을 좁힌 뒤 카드는 분류별, 동료는 직업별로 볼 수 있다. 미발견 인물은 직업과 개방 레벨만 표시한다. ./tools/verify-godot.ps1 -Balance 의 test_profile_unlocks, test_signatures, test_personal_stories, test_ledger_ui에서 레벨 7까지 후보, 고유 카드 교체 차단·저장, 선택 결과와 필터 동작을 확인한다.
- R26~48 동료 고유 카드 · 42명 모두에게 각기 다른 고유 카드를 배정했다. 새 영입 시 직업 첫 카드를 유지하고 8장 중 여섯 번째 자리에 넣는다. 선술집에서 효과를 미리 확인하고 전투 손패에서 고유 표시를 볼 수 있다. 교체·망각·열매 기술로 밀어낼 수 없다. 이미 영입한 동료의 저장 덱은 유지한다.
  - 카드 사용 직전의 적 상태·행동자의 체력과 방어·앞선 공격·카드 순서·끝맺음 등을 판정해 기본 효과 뒤 추가 뽑기·에너지·방어·회복·상태 부여를 처리한다. 강화판과 저주를 포함한 전투 카드 정의는 160개다.
  - ./tools/verify-godot.ps1 -Balance 중 test_signatures에서 42장 × 2개 조건 상태, test_precision에서 9,600건의 피해 예측과 상태 불변성, test_profile_flow에서 영입과 전투 전 저장을 확인한다.
- R40~48·R56~68 선술집 동료 42명 시험판 · 기존 21명에 직업별 3명씩 추가했다. 항해 레벨 2·3·4에 각각 7명씩 다음 인생부터 등장한다. 첫 인생과 이전 버전의 진행 저장은 기존 후보 21명과 추첨 순서를 유지한다. 항해 기록부에서 다음 개방 조건을, 발견 도감에서 미영입 인물의 직업과 요구 레벨을 확인한다.
  - 새 동료는 8장 중 일곱 번째 슬롯에 개인별 직업 카드를 넣고 첫 슬롯의 직업 고유 카드를 유지한다. 새 영입 동기 21개와 정비 사건 21개, 선택별 후일담 42개를 연결했다. 전체 42명·84개 후일담이다. 100명 목표와 개별 전용 카드 제작은 남아 있다.
  - ./tools/verify-godot.ps1 -Balance 중 test_crew_profiles, test_profile_unlocks, test_personal_stories, test_ledger_ui에서 후보 레벨, 저장 호환성, 모든 인물의 사건 두 갈래와 새 인생 전환을 검증한다.
- R40~48 동료 개인 사건 · 선술집 영입 인물 21명에게 각자의 영입 동기와 연결된 정비 사건을 배정했다. 정비에서 대화할 인물을 선택한 뒤 두 가지 행동 중 하나를 고른다. 대화는 방문당 한 명, 인물당 한 번이다. 정비 횟수는 소모하지 않는다. 선택에 따른 후일담 42개 중 해당 문장이 5장 완주 후 노년의 항해록과 결산 상세 연대기에 남는다. 작별한 동료와의 대화도 보존한다.
  - 직업별 보상 수치는 유지했다. 이전 시험판에서 직업 단위로 이미 보상을 받은 저장은 해당 직업의 중복 수령을 막고 선택이 남지 않은 과거 사건에는 후일담을 임의로 붙이지 않는다.
  - ./tools/verify-godot.ps1 -Balance 의 test_personal_stories와 test_profile_flow로 대화자 선택·복구, 인물별 두 결말, 중복 보상 방지와 완주 기록을 확인한다.
- R40~48 선술집 동료 21명 시험판 · 7직업마다 3명씩 이름, 항해 동기, 시작 무기와 직업 카드 한 장을 다르게 구성했다. 후보는 유년기와 장·방문 지점에 따라 결정하며 후보 확인을 취소하거나 불러와도 바뀌지 않는다. 직업 고유 첫 카드와 8장 구성은 유지한다. 같은 무기가 이미 있으면 중복 지급하지 않는다. 기존 첫 동료와 과거 저장의 무명 동료는 그대로 둔다.
  - 새로 영입한 동료와 정비에서 대화할 수 있다. 대화는 정비 행동과 별개로 방문당 하나, 한 인생에서 직업별 한 번만 보상받는다. 결산 → 상세 기록에서 최종 편성을, 발견 도감 → 동료에서 작별한 인물까지 확인한다. 직업별 사건 7개로 시작해 이후 개인별 사건으로 확장했다. 100명 목표는 남아 있다.
  - ./tools/verify-godot.ps1 -Balance 의 test_crew_profiles, test_crew_stories, test_profile_flow, test_inn, test_crew_balance로 영입 미리보기, 장비·덱, 대화 선택 14개, 교체, 저장 복원과 7인 항해를 확인한다.
- R41~68 열매 10종·전용 카드 시험판 · 서리(젖음 공격 시 방어), 매(첫 공격 후 표식), 수지(첫 방어 카드로 기름 부여), 전기뱀장어(젖음과 번개 연계), 울림(세 번째 카드 사용 후 에너지)을 추가했다. 전용 카드는 서릿발·급강하·수지 갑옷·방전·반향타다.
  - 항해 지도 → 열매 수첩에서 확인한다. 불씨와 갑각은 항상 공개되며 나머지 8종은 항해별로 공개 여부를 정한다. 이미 정한 값은 저장 복구 뒤에도 유지한다. 작별한 동료가 먹은 열매는 능력만 잃고 수첩·결산 도감·수집 업적에 기록한다. 이전 저장에서 이미 떠난 동료의 열매는 소급하지 않는다.
  - ./tools/verify-godot.ps1 -Balance 의 test_more_fruits, test_fruit_journal, test_fruit_route, test_fruit_sources에서 개별 연계·미공개 정보 가림·중복 방지·동료 교체와 저장을 확인한다.
- R40~48 무기 발견·장착 시험판 · 일반 발견 무기 30종과 인연 전용 귀향검을 구분한다. 신규 무기 8종은 매 턴 첫 공격의 첫 타격에 기본 피해 1을 더하고 젖음·표식·화염 공격·적 방어·행동자 체력·중독·다단 공격·비용 중 무기별 조건을 충족하면 추가 피해를 준다. 공용 공격은 행동자의 무기를 사용한다. 각 조건은 무기 관리와 발견 도감에 표시한다.
  - 사건 4종을 추가해 총 24종이다. 사건에서 인양·복구 비용을 지불하거나 무료 선택으로 미보유 무기를 발견한다. 모두 보유하면 다음 전투 개인 카드 2장 추가로 대체한다. 발견한 무기는 지도와 기록에 표시하며 상점에서는 판매하지 않는다.
  - ./tools/verify-godot.ps1 -Balance 중 test_events, test_weapon_traits, test_weapon_flow, test_equipment_flow에서 사건 선택 48개, 신규 무기별 공격 카드 피해 예측 800건, 보관·장착·교환과 전투 저장 복원을 확인한다.
- R41~68 개인 덱 보관 한도 · 장착과 보관을 합쳐 선장 15장, 동료 12장이다. 공용 덱과 전투 중 임시 카드는 이 한도에서 제외한다. 전투 보상이나 열매로 한도를 넘기면 보관함에서 잊을 카드를 지정하고 확정한다. 저주와 열매 전용 카드는 보호한다. 취소하면 카드와 자금이 유지된다. 인연 보상은 카드를 포기하고 나머지 효과만 받을 수도 있다. 기존 한도 초과 저장은 자동 삭제 없이 일대일 교체만 허용한다.
  - 덱 관리에서 합산 보유량을 표시하고 보관함을 화면 스크롤에 통합했다. ./tools/verify-godot.ps1 -Balance 의 test_reserve_limit, test_limit_ui, test_fruit_limit에서 취소·결제·보호 카드·인연·저장 복원과 목록 높이를 확인한다. 자동 항해는 한도에 도달하면 보관함에서 잊을 수 있는 첫 카드를 고른다.
- R56~68 행동 주사위와 손패 확률 · 전투 → 주사위 확률에서 다음 턴과 지금 재굴림을 전환한다. 현재 살아 있는 전투원 중 동등 확률로 행동하며 재굴림은 현재 행동자를 제외한다. 카드를 쓴 뒤나 빙결 상태에서는 재굴림 제한 이유를 확인할 수 있다.
  - 인물을 고르면 그 인물이 행동할 때의 예상 개인 손패 수와 카드별 1장 이상 받을 확률을 표시한다. 공용 손패 유지, 보존, 차용 카드 반환, 손패 한도와 더미 소진 후 재섞기를 반영한다. 카드 순서를 모른다고 가정한 추정치로 적의 다음 공격에 따른 전투 불능이나 새로 발동할 효과는 제외한다.
  - ./tools/verify-godot.ps1 -Balance 의 test_draw_odds·test_turn_odds·test_odds_panel로 중복 카드, 재섞기 경계, 교대 가능 인원, 선택 전환, 난수와 전투 상태 및 저장 세대 보존을 확인한다.
- R81~88 접근성·난이도 시험 · 첫 화면과 항해 지도에서 설정을 누르거나 Esc로 현재 화면 위에 설정을 열고 닫는다. 큰 글씨·고대비 버튼·카드와 인물 도움말 설정을 항해 저장과 분리했다. 세로로 긴 화면은 스크롤하고 키보드 초점을 따라간다. 지도 노드 설명은 도움말 설정과 무관하게 유지한다.
  - ./tools/verify-godot.ps1 -Balance 의 test_preferences와 test_display에서 설정 8조합, 백업 복구, 진행 저장 세대 유지, 880×400 영역의 스크롤과 Esc 복귀를 검사한다. 실제 모니터 및 이용자 접근성 검수는 남아 있다.
  - Godot 4.4.1 --headless --path game --script test_ascension_balance.gd -- 50 으로 동일한 시드 50개를 각 단계에서 두 번씩 실행했다. 스승 6·검사·수련 및 방어 우선, 무작위 선물과 재능 제외 조건의 1~5장 통과 수는 기본 50/50/50/45/31, 승천 5는 50/50/50/38/23, 승천 10은 50/50/46/27/10이었다. 두 실행의 개별 결과가 일치했다. 이 전략에서는 4장부터 차이가 커졌다. 인간 플레이어 승률이나 전체 전략 평균으로 해석하지 않는다.
- R41~68 선장 상태 이상·출생 재능 100종 시험판 · 2장부터 강적의 공격이 선장 체력을 실제로 깎을 때마다 젖음 → 빙결 → 화상 → 중독 → 출혈 순으로 진행한다. 완전 방어·회피·동료 피격은 순서를 유지한다. 젖음은 3턴, 젖음을 소비한 빙결은 1턴간 재굴림을 막는다. 화상과 중독은 각각 2턴간 턴 종료 시 체력 −2, 출혈은 2턴간 선장 행동 중 카드 사용마다 체력 −1이다. 상태 피해는 최소 체력 1을 남긴다.
  - 따뜻한 피·비옷·불연성·정화는 각각 첫 빙결·젖음·화상·중독을 막는다. 처치술은 선장에게 붕대를 쓰면 출혈을 먼저 제거한다. 영입이 무료인 현재 규칙에 맞춰 친화력은 첫 영입 전까지 선술집 후보를 1명 늘리는 효과로 시험한다. 영입을 취소하면 유지되고 첫 방문 후보 추가와 중첩된다.
  - ./tools/verify-godot.ps1 -Balance 중 test_crew_status, test_crew_status_flow, test_forecast, test_birth_roll, test_birth_flow에서 상태 예고·면역·방어·회피·저장 복구와 출신 30 × 재능 100 조합을 검증한다.
- R41~68 출생 재능 시험판 · 87종에서 94종으로 확대했다. 끝맺음은 실제 비용을 지불해 에너지가 0이 된 시점에 판정한다. 뒷심은 끝맺음 공격 한 장당 추가 피해 4, 절약은 첫 끝맺음 다음 턴 에너지 +1을 준다. 단일 적 전투에 맞춰 발 빠른 추격과 기세는 승리 후 다음 전투에서 각각 첫 공격 피해 +4, 첫 턴 에너지 +1을 준다.
  - 집중 1당 전투마다 재굴림 1회, 행운 1당 보물 유물 후보 1개를 추가한다(추가 후보 최대 2개). 몰입과 네잎풀은 해당 능력치를 1씩 높인다. 잠재력은 첫 열매 특훈에서 해당 인물 → 선장 → 공용 → 남은 동료 순으로 카드 한 장을 강화한다. 강화 후보가 없어도 첫 특훈 기회는 소진된다.
  - ./tools/verify-godot.ps1 -Balance 중 test_birth_flow로 출신 30 × 재능 94 조합, test_birth_stats·test_finish_traits·test_awakening으로 효과와 저장 복원을 확인한다. 이후 선장 상태 이상 도입과 함께 남은 6종을 추가했다.
- R41~68 연계 카드와 조건부 유물 시험판 · 선장 6장과 공용 6장을 추가했다. 1레벨부터 2장에 파도 가르기·조명탄, 3장에 추격 베기·비상 노질이 전투 보상 후보가 된다. 이후 항해 레벨 2~5에서 각각 닻 내리기·나란히 막기(2장), 돌파 명령·도화선 점화(3장), 쌍돛 연격·구조 밧줄(3장), 최후의 포성·집중 신호(4장)가 다음 인생부터 추가된다. 기존 저장의 후보는 유지한다. 발견 도감에서 미획득 카드의 개방 조건을 볼 수 있다.
  - 유물 목록 11→17종. 해역 첫 카드 구매·유물 수·구매 이력에 따른 할인과 선장 체력·동료 수·보유금에 따른 휴식 회복을 추가했다. 해역 첫 구매가 카드일 때만 새벽 장터 표찰이 적용된다.
  - ./tools/verify-godot.ps1 -Balance 중 test_new_cards, test_card_unlocks, test_market_relics, test_ledger_ui에서 연계 조건과 예상 피해, 장·레벨별 보상, 저장 복원, 할인과 회복 중첩을 확인한다.
- R56~68 기록부 상세·업적·발견 도감 시험판 · 첫 화면 → 항해 기록부 → 업적에서 10개 분야 20개 조건과 진행도를 본다. 숨겨진 업적은 달성 전 제목을 가린다. 과거 결산 → 상세 기록에서 연대기, 편성·덱·장비, 전투 결과를 페이지별로 열람한다.
  - 발견 도감은 결산에 남은 카드·유물·무기·열매를 집계하고 미발견 항목은 단서만 표시한다. 첫 발견 순번은 읽을 수 있는 결산을 생성 시각순으로 센 값이다. 카드 사용 횟수는 승리한 전투와 패배 확정 전투에서 실제 사용한 카드만 합산한다. 기존 기록의 사용 횟수는 소급하지 않으며 재도전으로 폐기한 전투, 결산 이후의 추가 결전, 결산 전에 버린 미사용 카드는 집계하지 않는다.
  - ./tools/verify-godot.ps1 -Balance 중 test_archive_detail, test_archive_reader, test_achievements, test_ledger_ui, test_echoes로 탭 이동·기록 보존·중복 집계·미발견 정보 가림·전투 기록을 확인한다.
- R56~68 항해 기록부 시험판 · 첫 화면 → 항해 기록부에서 레벨·남은 경험치·인생 수·완주·최고 승천·발견한 결말과 과거 결산을 본다. 5장 완주 시 자동 결산하며 패배 시에는 ‘재도전 포기 · 결산 확정’을 누른다. 재도전은 점수를 주지 않는다. 7개 분야의 점수와 칭호를 인생별 파일에 한 번씩 보존한다. 결산 이후의 선택 결전은 본편 점수에 합산하지 않는다.
  - 시험 기준 200 XP마다 레벨이 올라가고 2~5레벨에서 다음 인생의 스승 후보가 한 명씩 늘어난다. 기존 저장은 20명 유지. 누적 능력치 보너스는 없다. 기록에는 편성·덱·보관 카드·장비·유물·주요 선택·방문 노드·승리 기록이 포함되며 요약과 상세 탭에서 열람한다. 기존 저장의 과거 방문 경로는 소급하지 않는다. 전체 콘텐츠 해금 비율과 점수 간격은 조정 대상이다.
  - ./tools/verify-godot.ps1 -Balance 에서 test_logbook, test_settlement, test_ledger_ui, test_gallery로 파일 손상 격리, 결산 중복 방지, 완주·패배 후 재실행, 다음 생의 해금을 확인한다.
- R56~68 승천 시험판 · 기본 난이도로 5장 결말을 본 뒤 새 인생 → 난이도 변경에서 승천을 고른다. 개방된 최고 단계에서 결말을 보면 같은 결말이어도 다음 단계가 열린다. 기존 결말 기록은 승천 1부터, 기존 진행 저장은 기본으로 읽는다. 시작 선물을 고른 뒤에는 변경할 수 없다.
  - 1~5단계에 강적 선택지, 일반 전투·보스 피해 증가, 휴식 회복 감소, 상점 할증을 누적한다. 6~10단계에는 보스 세 번째 공격 강화, 선장 시작 체력 감소, 강적 방어, 2장부터 보스 4턴마다 전원 공격, 위험 사건을 추가한다. 지도에 위험 사건의 체력 비용을 표시한다. 사건 4종을 추가해 20곳 모두 방문해도 중복되지 않는다.
  - 재현은 ./tools/verify-godot.ps1 -Balance 또는 game에서 test_ascension_ui.gd, test_ascension_route.gd, test_ascension_combat.gd를 각각 헤드리스로 실행한다. 전체 회귀와 기본 난이도 비교 검증을 통과했다. 승천별 실제 승률 조정은 남아 있다.
- R49~55 숨겨진 결전 · 5장 승리 후 노년의 항해록에서 선택한다. 5장 보스 격파 기록, 시작 선물 포함 유물 5개, 재회 기록 2개, 서로 다른 사건 5개에 따라 연타·방어 재생·체력 손실·회복을 사용하는 네 상대가 열린다. 한 항해에서 한 상대에게만 도전하며 전원 체력을 회복하고 시작한다. 승패·철수 후 원래 체력과 일반 결말로 돌아가며 도전 결과는 해당 항해에 남긴다.
  - ./tools/verify-godot.ps1 -Balance 통과. test_hidden_boss에서 4종 × 3결과, test_hidden_combat에서 개별 패턴, test_trial_ui에서 취소·저장 재개·승패와 철수·결말 유지 확인. 시작 유물을 임의로 뽑아 강적 보상 검증에 섞이던 test_elite_rewards의 선물 조건도 고정했다. 히든전 통계 및 실제 난이도 조정은 남았다.
- R49~55 단계 전환 · 2~3장 보스는 체력 50%, 4~5장은 65%·30% 이하에서 다음 턴부터 타격당 피해 +1·+2를 적용한다. 3단계에서는 3턴 주기 첫 공격도 전원 대상이다. 현재 예고는 유지하고 반격과 지속 피해까지 계산한 후 흡수 전에 단계를 확정한다. 체력 회복으로 단계가 되돌아가지 않으며 한 번에 처치할 수 있다. 결전 준비와 전투 화면에 전환 규칙과 다음 단계를 표시한다.
- 강적 보상과 난이도 · 강적을 이길 때마다 남은 유물 중 하나를 즉시 지급한다. 첫 승리 재능과 길잡이 종은 각각 하나를 더 준다. 교대 종 획득 시 자동 진행도 두 번째 정비로 수련을 선택한다. 보스 단계 적용 직후와 이 변경 후를 같은 100시드씩 비교했다. 강적 우선 항로의 공격·방어 정책별 완주율은 2%→50%, 4%→40%였고 수련 우선 항로는 각각 60%, 33%로 유지됐다. 자동 정책 결과이며 플레이어 승률은 아니다. 유물 11종 소진 후 대체 보상은 미정이다.
  - ./tools/verify-godot.ps1 -Balance 통과. test_boss_phase와 test_phase_flow로 16개 보스의 경계·회복·저장·즉시 처치, test_elite_rewards로 첫 보너스 중첩과 카드 건너뛰기·소진 검증. test_balance.gd 인수 100 110으로 변경 후 수치 재현.
- R49~55 Godot 결전 준비 · 2~5장 보스 지점 선택 시 첫 3턴 공격 예고, 승리 조건, 대응법과 빙결 저항을 표시한다. 현재 동료가 생존하고 추가 조작이 없다는 기준으로 패기와 해무를 반영한다. 덱·무기를 바꾸거나 유물을 확인한 뒤 결전 시작을 누른다. 4장부터 공용 지속 카드 잔향을 보상에 추가했다. 교대 시 직전 행동자의 마지막 공격 실피해 절반을 내림해 전투당 두 번까지 복제한다. 기본 카드 96종과 강화형 5종.
  - ./tools/verify-godot.ps1 -Balance 통과. test_boss_brief에서 보스 후보 16종의 48개 행동과 난수 보존, test_brief_ui에서 장비·덱 변경 및 복원, test_echo_power에서 복제 재귀 방지와 교대 승리 확인. 피해 예측 6,060건, UI 엔딩·재시작·장별 비교 통과. 다단계 보스와 히든전은 남았다.
- R26~39 Godot 열매 전용 카드와 획득 경로 · 기본 카드 95종과 강화형 5종. 보물 외 상점 1/8, 강적 보상 1/6 확률로 열매가 등장한다. 상점 기본 가격은 90만 베리로 섭취 확정 때 결제한다. 공개 상태에서는 기존 카드와 전용 카드 교체를 예고하고 미공개 상태에서는 섭취 후 정체와 기술을 밝힌다. 불꽃 주먹·갑각 방벽·살쾡이 연타·안개 장막·밀물 강타는 첫 슬롯과 저주를 건드리지 않고 일반 카드를 우선 보관해 덱 크기를 유지한다. 이전 저장에서 이미 먹은 열매에는 전용 카드를 소급 지급하지 않는다.
  - ./tools/verify-godot.ps1 -Balance 통과. test_fruit_sources에서 상점 잔액 부족·취소·구매와 강적 미공개 보상 복원·섭취 확인, test_fruit_shop과 test_fruit_skills에서 출현·할인·기술 연계 확인. 피해 예측 6,000건, UI 엔딩·재시작·장별 비교 통과.
- R26~39 Godot 열매 시험 · 보물 노드에서 25% 확률로 열매 5종 중 하나를 제안한다. 불씨·갑각은 공개하고 살쾡이·해무·밀물은 인생별로 공개 여부를 고정한다. 섭취 인물을 고르면 이름과 효과가 드러나며 다른 보상 선택 시 포기한다. 수련 → 개인 특훈에서 공격·방어 강화 중 하나를 선택하거나 비능력자일 때 첫 턴 방어 3을 익힌다. 동료 작별 시 능력을 지운다. 현재 보물 외 획득 경로와 계열별 전용 기술은 남았다.
  - ./tools/verify-godot.ps1 -Balance 통과. test_fruit_combat에서 공용 공격과 견문색 중첩, test_fruit_ui에서 미공개 저장 복원·섭취 공개·단련 유지, test_fruit_route에서 1,024회 추첨과 전역 난수 보존을 확인했다. 배경과 선물을 고정한 재검증에서 262건 출현. 피해 예측 5,700건, 엔딩·재시작·장별 비교 통과.
- R26~39 Godot 패기 입문 및 보스 빙결 저항 · 3장부터 항로 수련 → 패기 수련에서 대상과 패기 하나를 고른다. 무장색은 매 턴 행동자의 첫 타격이 방어를 무시하고 견문색은 개인별 첫 단발 피해 10 이상을 회피한다. 재능 21은 회피 다음 턴 방어 4를 얻는다. 4장부터 통솔 2 이상 선장과 격투가에게만 패왕색을 제시하며 생존 중 적 타격 피해와 방어 획득을 2씩 줄인다. 자질과 수치는 시험용이다. 패기 숙련·특화는 미구현이다. 보스에게 젖음과 얼음을 연계하면 행동 취소 대신 타격 전 방어 −5와 약화 1턴이 적용된다.
  - ./tools/verify-godot.ps1 -Balance 통과. test_haki_training, test_haki_combat, test_haki_ui로 대상 제한, 작별, 에너지 0 발동, 저장 후 회피 횟수 보존을 검증했다. test_boss_freeze와 test_status_ui에서 일반 빙결과 보스 저항을 구분했다. 출생 2,610조합, UI 엔딩·재시작·장별 비교 통과.
- R49~55·R56~68 Godot 노년 결말과 도감 · 5장 승리 시 저주·인연·작별·동료·강화·유물·자금·방어 등을 순서대로 판정해 결말 10종 중 하나를 기록한다. 첫 화면과 엔딩에서 결말 도감으로 미발견 단서를 보고 발견한 이야기를 다시 읽는다. 도감은 user://voyage-endings.json에 별도 저장된다. 노년의 항해록 → 항해 기록에서 승리 횟수와 사용 턴, 장별 보스, 최종 동료, 결말 조건을 확인한다. 이전 저장의 미기록 전투는 소급하지 않는다.
  - ./tools/verify-godot.ps1 -Balance 통과. test_epilogues로 10가지 조건·우선순위, test_collection으로 중복·손상 및 상위 버전 보호, test_gallery로 5개 보스 승리 처리와 재실행·새 인생 뒤 도감 유지 및 열람 시 저장 세대 불변 확인. UI 엔딩·장별 비교 통과. 조건별 실제 10회 완주 및 결말 빈도 조정은 남았다.
- R18·R26~39 Godot 카드 강화 · 시작 선물 30종을 추첨에 연결했다. 수선 가위는 공용 엄호 한 장, 훈련 목검은 스승 카드를 보존하고 선장 베기 한 장을 강화한다. 항로 수련에서 카드 한 장 강화 선택 시 베기·강타·엄호·공동 방어·예비 탄환 중 한 장의 피해 또는 방어를 2 높인다. 같은 카드 재강화는 불가하다. 기본 카드 90종과 강화형 5종을 구분한다.
  - ./tools/verify-godot.ps1 -Balance 통과. test_upgraded_cards, test_upgrade_flow, test_training_ui에서 대상 지정, 시너지, 5종 강화, 취소, 저장 복원, 스승 카드 보존을 검증했다. 선물 30종과 피해 예측 5,700건, UI 엔딩·재시작·장별 비교 통과.
- R26~39 Godot 저주 · 카드 90종, 시작 선물 28종. 보물에서 저주 계약 검토 → 확인 시 기존 보물 대신 보상과 사용 불가 선장 카드를 얻는다. 시험 수치는 2장 빚 독촉과 70만 베리, 3장 불면과 최대·현재 체력 +6, 4~5장 심해의 낙인과 공격 +2이다. 같은 계약은 항해당 한 번이다. 앞 두 저주는 상점에서 기본 30만 베리로 제거 가능하며 낙인은 영구 유지된다. 덱 교체와 보관은 모두 금지한다. 검은 깃펜은 저주 보유 시 첫 턴 에너지를 2 더한다.
  - ./tools/verify-godot.ps1 -Balance 통과. test_curses, test_curse_route, test_curse_ui에서 손패 효과·계약 취소·교체 차단·저장 복원·상점 해제·깃펜 비활성화를 검증했다. 피해 예측 5,400건, UI 엔딩·재시작·장별 비교 통과. 계약 수치 밸런스와 보관함 스크롤의 실화면 검수는 남았다.
- R26~39 Godot 지속 카드 · 87종 중 지속 9종을 2~4장 보상에 순차 추가했다. 설치 시 버린 더미나 소멸 더미에 들어가지 않으며 전투 종료까지 유지된다. 현재 같은 이름은 해적단 전체에서 한 번만 설치한다. 손패와 보상에 공격·방어·기술·전술·지속 분류를 표시한다. 전투에서 덱 · 지속을 누르면 설치자와 효과, 소멸 카드, 개인별 손패와 더미를 확인할 수 있다. 뽑을 순서는 공개하지 않는다.
  - ./tools/verify-godot.ps1 -Balance 통과. test_powers에서 발동 조건과 적용 범위, test_power_rewards에서 항해 72회, test_power_ui에서 검은 계약 → 연막의 추가 피해와 저장 복원·잘못된 설치자 거부를 확인했다. 피해 예측 5,220건과 UI 엔딩·재시작·장별 비교 통과. 기존 재능 분류 저장 코드를 유지한 뒤 test_power_ui 재검증.
- R26~39 Godot 상태 연계 · 카드 78종. 2장부터 얼음 송곳·독침·쇠약 가루와 물통을 보상에 추가하고 3장부터 우박·독병·냉각탄을 직업과 소유자에 따라 개방했다. 젖음 뒤 얼음 공격은 적 행동을 한 번 취소한다. 메스나 쇠약 가루로 병약을 건 뒤 중독을 걸면 즉시 피해 3이 추가된다. 중독과 출혈은 적 행동 전에 각각 피해 3·2를 준다. 서리 핀과 낚싯바늘, 재능 46·48을 연결해 선물 27종, 재능 86종이다. 현재 적 한 명 기준이며 아군 상태 이상 면역은 미구현이다.
  - 전투에서 상태 설명을 열면 활성 효과가 먼저 나온다. ./tools/verify-godot.ps1 -Balance 통과. test_status_ui에서 물통 → 얼음 송곳 → 쇠약 가루 → 독병 사용 후 저장 복원과 턴 종료를 검증했다. 장별 보상 72회, 피해 예측 4,680건, 출생 2,580조합, UI 엔딩·재시작·장별 비교 통과.
- R20~25 Godot 스승 · 12세 화면에 스승 20명을 5명씩 4쪽에 배치하고 선장 카드 교체와 전투당 한 번 쓰는 기술 20종을 연결했다. 마무리는 기존 마무리 일격을 사용한다. 두 번째 쪽 항해사를 선택해 집결을 누르면 동료와 카드를 골라 행동자의 손에 가져온다. 사용 비용과 소멸 규칙을 유지하며 일반 카드는 원래 동료의 더미로 돌아간다.
  - ./tools/verify-godot.ps1 -Balance 통과. test_mentor_choice, test_lessons, test_more_lessons, test_gather에서 선택·발동 조건, 집결 취소·저장 복원·사용·버리기·턴 종료·재굴림을 검증했다. UI 엔딩과 재실행, 장별 비교 통과. 스승별 밸런스와 실제 플레이 검수는 남았다.
- R18 Godot 시작 선물 · 4종에서 25종으로 확장해 포대기 화면에서 중복 없이 3개를 제시한다. 고양이 눈은 첫 개인 손패를 뽑은 뒤 남은 덱 위 최대 3장을 순서대로 고른다. 낡은 나침반은 해역 첫 사건을 예고하고 대금 영수증은 150만 베리 대신 첫 상점을 막는다. 망원경의 임시 희귀 후보는 교대 종·비상 식량통·은빛 나침반이다. 낚싯바늘·수선 가위·훈련 목검·검은 깃펜·서리 핀은 미지원.
  - ./tools/verify-godot.ps1 -Balance 통과. test_gift_effects에서 25종 전투·저장 복원·해역 전환, test_gift_choices에서 정렬과 교환 병용·무료 카드·첫 사건 예고 소모, test_combat_gifts와 test_voyage_gifts에서 개별 효과를 검증했다. UI 엔딩·재실행·장별 비교 통과.
- 항로 사건과 재능 · 일반 사건을 5종에서 16종으로 늘리고 선택별 회복·방어·추가 드로우·재굴림·할인 등 32개 결과를 연결했다. 새 항해에서 해결한 사건은 이후 해역에서 제외한다. 기존 저장은 갱신 이후 해결분부터 기록한다. 재능 68은 해역 첫 사건의 예상 결과를 지도에 표시한다. 할인권이 있거나 이후 상점이 없으면 할인권 대신 다음 전투 개인 카드 2장을 준다. 전투 재능 10종도 추가해 84종 활성화, 16종 미적용.
  - ./tools/verify-godot.ps1 -Balance 통과. test_events에서 2~5장 사건 전부를 양쪽 선택으로 각각 해결하고 test_forecast에서 건너뛰기와 잔액 부족을 검증한다. 출생 2,520조합과 UI 엔딩·재시작·장별 비교 통과.
- R16·17 재능 25종 추가 · 배경 30종 × 재능 73종. 첫 행동자의 개인 패를 받은 뒤 재능 1은 다음 두 장의 순서, 32는 손패 한 장과 덱 맨 위 카드의 교환을 선택한다. 카드 사용이나 재굴림 후에는 선택이 끝난다. 재굴림 증감과 선물 중첩, 단독 출전, 교대·반격·회복, 인연·작별·수련 및 첫 강적 유물도 연동했다. 남은 27종은 추첨 제외.
  - ./tools/verify-godot.ps1 -Balance 통과. test_opening에서 두 선택 버튼과 시작 보너스, test_more_traits와 test_trip_traits에서 전투·항해 효과, 출생 테스트에서 2,190조합과 저장 복원 확인. UI 엔딩·프로세스 재시작·장별 비교 통과.
- R16·17 출생 확장 · 배경 30종과 재능 48종 활성화. 전투 재능 29종과 상점 재능 5종을 추가했다. 부두 서기로 시작하면 2장 항로에서 첫 상점 상품을 미리 보고, 상점에서는 미보유 공용 카드 구매 후 보관함을 확인한다. 카드 기본가 20만, 할인 중첩 후 올림. 재능 52종은 미적용이다.
  - 재현은 ./tools/verify-godot.ps1 -Balance. 추첨 5만 회와 1,440조합의 첫 전투·복원·영입·휴식, 상점 잔액 및 장별 할인, UI 엔딩(배경 7·재능 98 고정), 재시작 및 장별 비교 통과.
- R16·17 출생 · 새 인생에서 포대기 선물을 선택하면 독립 난수로 배경과 재능을 결정한다. 고향 선택 화면과 항로의 유물 화면에서 확인할 수 있다. 원본 데이터 배경 30종 중 28종, 재능 100종 중 14종을 실제 추첨에 연결했다. 기존 저장은 이전 능력치를 유지한다. 배경 9·14번과 남은 재능 86종은 미적용이다.
- ./tools/verify-godot.ps1 -Balance 통과 · test_birth_roll.gd 5만 회 중 일반 34,840회, 희귀 12,601회, 특별 2,559회. test_birth_flow.gd에서 392개 조합의 첫 전투, 저장 복원, 영입과 휴식, test_birth_battle.gd에서 카드·재굴림 효과를 확인했다. 기존 자동 승률 비교는 출생 효과를 제외한 기준이며 모든 조합의 승률을 검증한 것은 아니다.
- R15 후속 · 재회 보상 38개 분기에 영입 기회, 사건·강적 예고, 귀향검, 다음 전투 효과, 수레 수리, 카드 할인 등을 연결했다. 물통·붕대·연막·작전 지시가 추가되어 카드 72종이다. 습득 카드는 덱 관리의 보관함에서 교체한다. 실제 선택 문구에는 현재 적용 가능한 보상이 표시된다.
- ./tools/verify-godot.ps1 -Balance 통과 · 재회 600개를 각각 실행해 분기 결과 기록과 항로 진행을 확인했다. 효과별 추가 테스트는 전투 반격·재굴림·첫 타격, 4개 공용 카드, 항로 예고, 가격 할인, 저장 복원과 4,320건의 피해 예측을 포함한다. 모든 분기의 체감 밸런스까지 검증한 것은 아니다. 모의전과 선택 결투는 다음 전투 승리, 병약 제거는 가장 많이 다친 생존자 회복, 이미 합류한 직업과의 재회는 전원 휴식으로 처리한다. 단이는 현재 선의 직업으로 영입한다.
- R15 인연과 엔딩 · 유년기 두 선택을 이후 인연에서 다시 만나면 답변과 결과를 저장한다. 5장 엔딩에 노년 선장과 항구 배너를 표시하고 두 사건을 나이순으로 회고한다. 지나친 인연은 실제로 고른 유년기 행동만 회상한다. 인연 선택 전 화면에 적용할 보상을 표시한다.
- ./tools/verify-godot.ps1 -Balance 통과 · 사건 100개 × 유년기 선택 3개 × 인연 답변 2개의 문구와 순서를 확인했다. 600개 중 562개가 전용 보상 처리에 연결됐다. 모의전 강화는 시험판에서 다음 전투 승리 시 베기 피해 +2로 처리한다. 미지원 38개는 공격 +1 또는 전원 체력 15 회복으로 표시하고 적용한다. 저장 복원, 엄호 강화, 전투 재도전과 승리 시 효과 소모를 검사했다. 배너의 그래픽 검수와 나머지 고유 보상 구현은 남았다.
- 정원 확장 · 승선 명부, 해적단 깃발, 대형 식탁은 각각 동료 정원과 출전 한도를 1명 늘린다. 기존 3명에서 최대 6명까지 영입해 선장 포함 7명이 전투에 참여한다. 선술집에 요리사(첫 회복 후 다음 공격 강화), 선목수(시작 방어), 격투가(세 번째 타격 방어)를 추가했다. 현재 카드 68종, 직업 7종, 무기 22종, 획득 유물 11종이다. 요리사의 불 조절 대신 밑간을 사용하며 철판 방어의 화염 반격은 미구현이다.
- ./tools/verify-godot.ps1 -Balance 통과 · 보물로 정원 유물 세 개 획득, 7인 영입·작별, 저장 복원, 8개 덱 보상, 피해 예측 4,080건을 검사했다. 영입 우선 항해에서 4인과 7인 각 40회 중 24회씩 완주했다. 7인 비교는 유물 세 개를 사전 지급한 조건으로 자연 획득 확률은 반영하지 않는다. 다인 화면의 시각 검수가 남았다.
- 선술집과 다인 전투 · 2~5장 항로 1·7번째 지점의 맥주잔을 누른다. 현재 동료와 겹치지 않는 직업을 최대 두 개 제시한다. 선장 외 동료 세 명까지 전원 출전하며 대기 칸은 없다. 정원이 차면 작별 대상을 고르고 확정하기 전에 취소할 수 있다. 떠난 동료의 무기는 보관하며 개인 덱은 사라진다. 새 동료는 해당 장 체력과 8장 덱으로 합류한다. 전투, 덱과 무기 교환, 보상, 의무실 및 유물 효과가 새 편성을 사용한다.
- ./tools/verify-godot.ps1 -Balance 통과 · 선술집 버튼으로 선의·저격수를 영입하고 검사와의 작별을 취소한 후 항해사로 교체했다. 확인 화면 및 4인 전투 저장 복원, 무기 회수, 5개 덱의 보상과 공용 손패를 확인했다. 전투 단독 시험은 7인까지 검증했다. 이 검증은 정원 확장 전 기록이다.
- 유물 8종 · 항로 하단 유물 버튼에서 시작 선물과 보유 효과를 확인한다. 상점은 미보유 유물 최대 세 개와 공격 훈련 중 하나를 고르거나 떠난다. 하단에 상인 초상화와 대화 영역을 배치했다. 보물에서는 자금·회복 대신 유물 한 개를 선택할 수 있다. 교대 종을 얻으면 정비에서 서로 다른 행동을 최대 두 번 선택하며 한 번만 하고 출항할 수도 있다. 의무실은 선의가 있어야 한다.
- ./tools/verify-godot.ps1 -Balance 통과 · 구매액 부족과 재고 외 구매 차단, 중복 방지, 전투 시작 효과 중첩, 정비 도중 저장과 복원, 일반전 추가 수입을 확인했다. 상점은 방문당 구매 한 번으로 시험 중이다. 상인 배너의 실제 그래픽과 유물별 승률은 추가 검증 대상이다.
- 무기 21종 · 항해사에게는 눈금 새긴 길잡이봉, 검사에게는 무명 검, 저격수에게는 낡은 권총을 기본 지급한다. 선의와 선장은 맨손으로 시작한다. 2~5장마다 강적 또는 보물이 있는 단계 중 한 곳을 무작위로 정한다. 해당 단계에서 보물을 열거나 강적에게 승리하면 보관함에 중복 없는 무기 하나가 들어간다. 다른 길로 가면 놓칠 수 있다. 상점 판매와 대장간은 없다.
- 항로 → 무기 → 선장 또는 동료 → 장착·해제·교환. 각자 한 개씩 장착하고 공용 공격을 포함해 행동자 턴 첫 공격의 첫 타격에만 적용한다. 기존 진행 기록에 장비를 소급 지급하지 않는다. ./tools/verify-godot.ps1 -Balance 통과. 보물·강적 보상, 중복 방지, 버튼 기반 장착, 저장 복원 후 교환, 재굴림과 피해 예측을 검증했다. 기존 정책 시뮬레이션은 발견한 무기를 자동으로 장착하지 않으므로 장비별 난이도는 별도 검증이 필요하다.
- 직업별 전술 보상 · 기압 읽기는 개인 더미 위 두 장 중 먼저 뽑을 카드를 고른다. 납도는 버릴 개인 공격을 선택한다. 확정 전에 취소하면 손패와 비용을 유지한다. 진단은 이번에 뽑은 회복 카드만 할인한다. 장전으로 뽑은 공격은 사용하지 않으면 소유자의 다음 행동 턴에 돌아온다. 카드 총 52종. 선택 도중 종료하면 확정 전 손패로 복원한다.
- ./tools/verify-godot.ps1 -Balance 통과. 선택·취소, 같은 이름의 카드별 할인과 보존 저장, 피해 예측 3,120건을 검사했다. test_balance.gd 인자 40 110 6 2와 40 110 6 2 medic을 비교한 320회에서 전투 공격/방어, 수련 공격/방어 완주율은 각각 5/12.5/65/40%와 17.5/12.5/77.5/60%였다. 후자는 위험도에 따른 회복 대상 지정과 처방, 재굴림을 사용한다. 자동 정책 비교이며 실제 플레이어의 승률은 별도 평가한다.
- 14세 첫 인연 · 스승을 고른 뒤 항해사·검사·선의·저격수 중 한 명을 선택한다. 현장에 개입하면 해당 인연의 보스가 확정되고 안전하게 약속하면 기존 후보가 유지된다. 고유 카드가 고정된 8장 개인 덱, 직업별 보상, 회복과 표식·젖음·약화, 정비 시 선의 전용 의무실을 연결했다. 갈증은 이제 회복량을 2 줄인다. 총 48종이며 단일 적 기준이다. 소나기, 병약과 출혈 해제는 남았다. 기존 출항 기록은 종전 검사 덱을 유지한다.
- ./tools/verify-godot.ps1 -Balance 통과 · 첫 동료 32분기, 직업별 전투와 복원, 의무실 제한, 피해 예측 2,880건을 확인했다. 아래 test_balance.gd 명령 인자를 40 110 6 0으로 설정하고 마지막 직업 번호를 0~3으로 바꿔 총 640회 시험했다. 포술 교관과 안전한 약속 기준 전투 우선 공격/방어, 수련 우선 공격/방어 순서의 완주율은 항해사 42.5/32.5/90/70%, 검사 65/57.5/100/77.5%, 선의 12.5/10/62.5/40%, 저격수 52.5/40/100/72.5%다. 선의의 낮은 공격 빈도와 자동 회복 대상 선택을 추가 검토한다.
- 12세 스승 선택 · 8세와 10세 사건 이후 스승 5명 중 한 명을 선택한다. 선장의 첫 베기 한 장을 바꾸고 전투마다 기술을 한 번 쓸 수 있다. 난사와 일점 돌파를 추가해 전투 카드 22종을 지원한다. 저장 후 다시 실행해도 사용한 기술이 복구되지 않는 것을 확인했다. 기존 출항 기록은 스승 없이 유지한다. 나머지 스승은 미구현이다.
- ./tools/verify-godot.ps1 -Balance 통과. 별도로 game/.engine/Godot_v4.4.1-stable_win64_console.exe --headless --path game --log-file game/.godot-check.log --script test_balance.gd --quit-after 5 -- 100 110 6 실행. 마지막 인자는 스승 번호다. 첫 사용 가능 턴에 즉시 기술을 쓰고 시작 유물은 제외한 정책별 100회, 총 2,000회에서 다음 결과를 얻었다. 자동 정책의 기술 사용 시점에 따라 결과가 달라진다.

| 스승 번호 | 전투·공격 | 전투·방어 | 수련·공격 | 수련·방어 |
|---|---:|---:|---:|---:|
| 6 포술 교관 | 50 | 26 | 97 | 59 |
| 8 결투가 | 51 | 26 | 97 | 67 |
| 10 방패병 | 58 | 42 | 96 | 71 |
| 14 경비대장 | 38 | 19 | 94 | 52 |
| 15 재단사 | 56 | 27 | 98 | 63 |

- 출생 화면 · 새 인생에서 포대기에 싸인 아기 아래에 시작 유물 4종 중 3종을 무작위로 제시한다. 붉은 끈은 전투 시작 시 선장 방어 +3, 깨진 모래병은 최대 체력 −4와 첫 턴 에너지 +1, 종이 갈매기는 장마다 첫 전투 재굴림 +1, 봉인된 금고는 출항 자금 100만 베리를 준다. 기존 진행 기록은 유물을 소급 지급하지 않고 유지한다.
- ./tools/verify-godot.ps1 -Balance 통과 · 유물 추첨 24회, 네 유물 효과, 2장 초기화, 저장 복구, 출생부터 엔딩까지 버튼 신호를 확인했다. 400회 정책 비교는 기존과 같은 유물 미선택 기준이다. 배너는 세 가지 너비의 레이아웃만 확인했으며 실제 그래픽과 전체 유물 목록은 추가 작업이 필요하다.
- 난이도 1차 조정 · 장 전환과 상점의 공격 보너스를 각각 +1로 조정하고 장마다 첫 강적 승리에 공격 +1을 지급한다. 방어 훈련은 선장 방어 +2다. 2~5장 보스의 기존 체력에 각각 1.25, 1.75, 1.35, 1.60을 곱한다. 이미 추첨한 보스와 획득한 보너스는 유지한다. 콤보와 피해량에 별도 상한은 두지 않는다. 카드 이름 옆 화살표는 방어와 적 잔여 체력을 반영한 예상 체력 감소량이다.
- ./tools/verify-godot.ps1 -Balance 통과 · 피해 예측 1,200건, 버튼 기반 엔딩(수련 우선·보상 건너뛰기), 저장 복원 등 확인. 110 시작 시드, 정책별 100회에서 전투 우선 공격/방어는 41/23회, 수련 우선 공격/방어는 96/63회 완주했다. 3장부터 패배가 발생한다. 단순 무작위 교체 정책은 별도 100회 중 22회 완주했다. 실제 사용자 승률로 해석하지 않는다. 수련 우세와 강적 보상의 차이는 추가 검토한다. test_balance.gd가 보스전 턴 수와 피격량의 중앙값 및 90백분위도 출력한다.
- 항로·보스 통합 · 7단계 세로 지도에서 스크롤로 나머지 지점을 살펴보고 현재 단계 아이콘으로 이동한다. 2~5장 보스 16개의 행동 예고와 포대 파괴를 연결했다. 갈증은 회복 카드 도입 전까지 체력 비용 +2로 시험한다. 기존 저장에 적 최대 체력과 포대 상태가 없으면 조우 정보와 기본값으로 복원한다.
- 저장소 루트 PowerShell에서 ./tools/verify-godot.ps1 -Balance 실행. 전투, 카드, 보스 96턴, 지도 선택과 스크롤, 구버전 복원, 재실행, 항해와 버튼 신호 기반 엔딩 통과. 시작 시드 110부터 네 정책 각 100회 모두 5장 승리. 마지막 보스 평균 턴은 전투 우선 공격 3.49 / 방어 5.56, 수련 우선 공격 2.94 / 방어 4.61이다. 난이도 조정 전 기준이며 지도와 전투의 실제 그래픽은 미검수다.
- Godot 자동 저장 · 버튼 조작 후 user://voyage0.sav와 voyage1.sav를 번갈아 기록한다. 최신 파일이 잘리면 직전 기록을 복원한다. 둘 다 읽을 수 없거나 최신 버전이 다르면 덮어쓰기를 중지하고 화면에 안내한다. 유년기, 항로, 대기 중인 보상, 보관함, 전투 손패와 더미를 복구한다. 아직 추첨하지 않은 다음 행동자와 미래 사건의 난수 순서는 보존하지 않는다.
- 재현 · 저장소 루트 PowerShell에서 game/.engine/Godot_v4.4.1-stable_win64_console.exe --headless --path game --log-file game/.godot-check.log --script test_save.gd --quit-after 8 실행. 이어서 같은 명령에서 test_reopen.gd로 바꾸고 끝에 -- write 812를 붙여 실행한 뒤 -- read 812로 재실행한다. 별도 임시 파일을 사용해 프로세스 재시작 후 첫 전투 2턴 화면 복구를 확인했다. 손상 복구와 기존 전투·유년기·카드·항해 테스트도 통과했다. 패키지 빌드의 실제 사용자 저장 폴더는 미검증이다.
- Godot 덱 관리 · 일반 전투와 강적 보상에서 선장·검사·공용 후보 중 하나를 장착하거나 전원 체력 5 회복으로 넘긴다. 교체한 카드는 소유자별로 보관한다. 항로 → 덱 관리 → 소유자 → 보관 카드 → 교체 대상 순서로 되돌릴 수 있다. 검사 첫 칸은 고정이다. 현재 항로에서 자유롭게 교체할 수 있는 시험 규칙이다. 카드 20종 중 각오와 결산은 3장부터 후보에 들어간다.
- game/.engine/Godot_v4.4.1-stable_win64_console.exe --headless --path game --log-file game/.godot-check.log --script test_cards.gd --quit-after 5 실행. 각오 → 빈틈 만들기 → 투척 → 결산으로 26 피해, 발도 → 연속 베기로 4타, 체력 비용, 보상 중복 방지, 검사 고정 칸과 다음 전투 덱 반영 및 교체 복원 확인. test.gd, test_life.gd, test_voyage.gd 재통과. 무작위 후보를 둘째 칸에 장착하는 공격 우선 정책에서도 100회 모두 승리했다. 상점·수련과 장별 보너스 누적 및 적 전용 행동의 난이도 검토가 남았다. 장착 화면의 시각 검수는 남았다.
- Godot 항로 첫 통합 · 첫 보스 승리 → 성장 선택 → 2~5장 각각 12개 지점 → 노년 기록 → 새 인생. 각 장의 보스는 기존 후보 4개 중 추첨한다. 3장 뒤 2년 수련으로 17세가 된다. 전투·강적·사건·보물·상점·수련·정비와 유년기 두 사건의 분기별 재회 문구, 체력·자금 이월을 연결했다. 항로는 앞쪽 7개 지점까지 표시한다.
- 저장소 루트에서 game/.engine/Godot_v4.4.1-stable_win64_console.exe --headless --path game --log-file game/.godot-check.log --script test_voyage.gd --quit-after 5 실행. 테스트 파일을 test_life.gd 및 test.gd로 바꿔 반복한다. 전투 100회, 유년기 300분기, 버튼 신호 기반 5장 엔딩과 항해 100회 통과. 공격 우선 정책이 100회 모두 승리하고 재회 200건을 확인했다. 덱 관리 도입 전 보상은 고정 능력치 위주라 난도가 지나치게 낮다. 실제 덱 교체 보상과 적 패턴을 추가한 뒤 재평가한다. 재회 효과와 정비·상점은 임시 규칙이며 그림 엔딩은 미구현이다.
- 1장 유년기 일부 연결 · 기존 프로젝트의 고향 12곳, 사건 100개와 재회 자료를 game/childhood.json에 보존했다. F5 → 무작위 고향 후보 3곳 중 선택 → 8세와 10세 서로 다른 사건 → 15세 출항 → 첫 보스 → 재도전 또는 새 인생. 마지막으로 상대를 지정한 선택이 우선하며 중립 선택은 기존 후보를 유지한다. 힘·기량·통솔·최대 체력만 전투에 반영한다. 사건 번호와 분기도 저장한다.
- game/.engine/Godot_v4.4.1-stable_win64_console.exe --headless --path game --script test_life.gd --quit-after 5 에서 PASS 확인. 300개 선택지, 보스 네 명의 3턴 피해와 방어, 화면 버튼 신호로 출항까지 검사했다. test.gd 100회도 재통과했다. 그래픽 배치, 출생·스승·첫 동료 선택, 유년기 카드 변경은 추가 작업이 필요하다.
- 첫 전투 장면에서 선장·검사 개인 덱, 재굴림 1회, 개인 4장과 유지되는 공용 2장, 엄호 대상 지정, 적 예고, 승패와 재도전을 구현했다. 임시 수치와 카드 9종을 사용하며 반격 등 일부 세부 효과는 아직 이식 전이다.
- 저장소 루트에서 game/.engine/Godot_v4.4.1-stable_win64_console.exe --headless --path game --quit-after 2 로 장면 로드 확인. 같은 명령의 --quit-after 2 대신 --script test.gd 를 쓰면 재굴림·손패 유지·카드 수 보존 등을 100회 검사한다. 두 명령 모두 통과했다. 그래픽 화면과 클릭 동작은 별도 확인이 필요하다. 로컬 엔진은 Git에서 제외했다.

## 최근 검증 및 이어서 할 작업

- 장기전 진단 · 기존 교체 정책에서 999단계에 도달한 35회 중 28회는 생존자와 공용 덱에 공격이 없었다. 5번 항해는 4장 184턴에 동료가 쓰러지고 선장 체력 50, 적 체력 93이었다. 시험판에 한해 이 상태에서 에너지 1로 턴당 한 번 방어 적용 전 피해 8을 주는 ‘최후의 일격’을 추가했다. 피해량과 비용은 조정 후보이며 카드 소멸과 연쇄 사용은 계속 허용한다.
- 공용 손패가 2장을 넘을 때 음수 드로우로 10장까지 채우던 문제를 고쳤다. 개인 덱 고갈 시 공용 추가 드로우를 막고 재굴림 시 새 행동자가 개인 4장을 뽑을 수 있게 했다. node tools/verify-effects.mjs 및 node tools/verify-crew.mjs 통과.
- node tools/verify-voyage.mjs --loot 재검증 · 정책별 400회에서 생략/교체/공격 보존 순으로 5장 승리 22/22/9회, 999단계 도달 0/7/0회. 긴 항해도 결과까지 추적하도록 시험만 5,000단계까지 연장했다. 전부 승패가 결정되었고 node tools/verify-voyage.mjs 기본 2,800회도 통과했다. 다음에는 복수 적과 인접 감전을 검증한다.

- 카드 소멸 직전 해당 덱의 손패·뽑기·버림 더미에 다른 공격이 없으면 마지막 공격 카드 경고를 표시한다. 선택은 허용한다. node tools/verify-effects.mjs와 node tools/verify-crew.mjs 통과. 임시 childhood.html 사본 끝에 tools/v8-smoke.js를 script로 추가한 뒤 독립 Chrome 프로필로 실행해 경고 → 취소 → 재선택 → 소멸 2장, 새 항해 4인 27턴 종료 및 엔딩 기록을 확인했다.
- node tools/verify-voyage.mjs --loot · 동일 시작 시드로 정책별 400회. 보상 생략은 5장 승리 23회, 선장·공용 번갈아 교체는 19회(교체 4,503건, 카드 지불 6,334건), 개인 공격 소멸을 피하고 공격을 비공격으로 바꾸지 않는 정책은 9회(교체 4,274건, 지불 1,390건). 각 정책의 시뮬레이션 999단계 초과는 0/35/0회다. 초과는 미결로 분리하며 게임에 턴 제한을 적용하지 않는다. 교체 위치와 난수 소비도 달라 특정 카드의 승률 효과로 해석할 수 없다. 위 장기전 수정 전의 비교 기준이다.

- 전투 카드 확장 · 선장 보상 후보 11종과 공용 후보 4종을 추가했다. 소멸 비용은 손패에서 직접 고르고 취소할 수 있다. 인계 할인은 선택한 카드 한 장에만 적용하며 지속 효과는 사용자가 전투 불능이면 멈춘다.
- 재현 · node tools/verify-effects.mjs에서 검은 계약 → 빈틈 만들기 → 각오 → 핏빛 작살 → 투척 → 결산으로 단일 적 체력 200 → 152, 잔여 에너지 1과 소멸 3장을 확인했다. 동일 이름 카드 구별, 체력 부족, 턴당 발동 횟수, 감전·공용 보존 드로우와 전투 초기화도 통과했다. node tools/verify-crew.mjs 및 node tools/verify-voyage.mjs 7개 정책 2,800회 재통과. 정책 시험은 새 카드 획득을 건너뛰므로 신규 조합 승률은 별도 측정이 필요하다.
- 남은 범위 · 현재 단일 적 기준이다. 복수 적 대상과 인접 감전이 남았다.

- R41·R43·R63·R64 · 선술집 두 후보, 영입과 작별 확인, 전투 편성, 직업별 개인 덱, 무기 보관·해제·교환, 카드 획득·보관·교체를 연결했다. 승선과 출전은 각각 동료 3명에서 시작해 별개 보상으로 최대 6명까지 늘어난다.
- node tools/verify-crew.mjs에서 100명 모두의 영입과 8장 구성, 미출전·전투 불능 제외, 재굴림과 공용 손패 유지, 작별 장비 회수, 7인 광역 피격, 고유 카드와 보관 한도를 검사한다.
- tools/v8-smoke.js는 전용 임시 브라우저에서 4인 편성으로 27턴 종료 후 5장 엔딩과 인생 기록까지 확인했다. 아래 정책 시뮬레이션은 선술집을 건너뛴 기존 편성 비교다.
- 다음 작업은 R26~R39의 실제 카드 처리 확대다. 덱 연구실과 실제 전투가 다른 카드를 우선 통합한다. 이어서 역할 기반 고유 카드와 개인 사건, 유물·열매, 다중 적과 보스, 메타 성장, 비주얼·오디오, 통합과 출시 검증을 진행한다. 검토용 도감과 실제 구현은 별도 집계한다.

## 어디까지 적용했나

| 범위 | 시험판에 들어간 내용 | 남은 검증과 제작 |
|---|---|---|
| R01~14 | 합의된 문서, 카드 도감과 피해 비교 | 수치와 카드 연쇄의 실제 플레이 검증 |
| R15 | 유년기 두 사건과 출항 보스, 2~5장 인연 경로 표시 | 중요도별 확률, 사망·작별·속죄, 노년 대사 연결 |
| R16 | 고향 12, 배경 30 설계 | 배경 18개가 일반 추첨 대상. 나머지는 검토 메뉴에서 선택 |
| R17 | 재능 100개, 일반 70%·희귀 25%·특별 5% 시험 | 74개가 일반 추첨 대상. 전체 조건과 효과 검증 필요 |
| R18 | 선물 30개 중 20개를 일반 추첨에 사용. 3개 중 1개 선택 | 나머지 10개와 시작 유물의 전용 규칙 |
| R19 | 유년기 사건 100개와 선택 300개. 기존 시안 12개, 종전 사건 51개, 추가 초안 37개 | 88개 후속 장면의 공통 문형과 임시 보상 교체. 해역과 고향의 개연성 검수 |
| R20~25 | 스승 20명, 액티브 20개, 첫 동료 4직업, 보스 4종과 출항 수련. 1장부터 실제 승패 판정 | 개별 동료의 영입 서사와 시작 카드 상호작용, 유저 테스트 |
| R26~39 | 별도 덱 도감 128종, 첫 손패 피해 계산, 전투용 카드 일부, 자동 진행 | 500장 목표, 상태·저주·열매·패기·설치·복제·고유 진화 및 모든 카드 효과 통합 |
| R40~48 | 이전 프로젝트에서 사건 500개, 동료 100명, 무기 30종을 도감용으로 추출 | 이식 자료의 조건과 유효성 검수. 선술집에서 100명 영입 가능. 무기는 인물별 등급 기반 효과 적용. 일반 사건 실제 풀 5개. 6직업별 공통 덱 외 100명 개별 고유 카드·개인 사건, 전체 직업과 유물 제작 |
| R49~55 | 해역당 12단계, 2년 수련, 2~5장별 보스 패턴 4개, 엔딩 | 보스는 시제품 명칭과 단일 대상. 원안 부위·증원·특수 페이즈, 히든 4전 및 10개 결말 필요 |
| R56~68 | 브라우저 독립판, 전투·항로·상점·정비·사건·저장·인생 기록 | 최대 7인 전투와 선술집 및 덱 관리 연결. 전투 확률 상세·해금·기존 앱 통합 및 저장 이관 필요 |
| R69~80 | 레이아웃과 간이 항로, 텍스트 피드백 | 아트 디렉션, 캐릭터·배경·카드·아이콘·연출·오디오 제작 및 사용 범위 확인 |
| R81~88 | 실전 시뮬레이션, 브라우저 조작, 기존 앱 회귀 테스트 및 빌드 | 대량 조합, 장시간 저장, 접근성, 플랫폼 시험, 실제 이용자의 체감 난이도와 재미 검증 |
| R89~90 | 로컬 시험용 묶음 | 정식판 제작과 검수 후 출시 여부·대상 확인. 외부 게시 또는 자동 종료는 수행하지 않음 |

## R15 적용 기준

시제품은 1B(두 사건), 2C, 3C, 4C, 5B, 6B, 7C, 8B, 9B, 10C, 11B, 12B, 13C, 14B, 15B를 설계 기준으로 잡았다. 6노드 중 유년기 노드 안에서 8세와 10세의 서로 다른 사건을 선택한다. 첫 인연의 직접 개입이 최우선이고 다음은 10세, 8세, 고향 순이다. 인연 기록은 두 건을 별도로 유지한다. 시제품에서는 인연 노드를 보장한다. 두 인연이 같은 장이면 서로 다른 위치를 사용한다. 도감 미리보기의 조건별 보상과 전투판의 단순화된 보상은 구별한다.

## 재현과 한계

- node tools/childhood-archive.mjs 및 vite-node tools/export-v8-library.mjs로 원본에서 도감 자료를 추출한다. 원본 데이터 변경 시 새 내용의 수량과 문맥을 검수한다.
- node tools/export-v8-design.mjs로 유년기 기획표를, node tools/deck-damage.mjs로 손패 비교 자료를 만든다.
- node tools/verify-voyage.mjs가 초기 데이터와 덱 장수를 확인하고 시드 12345에서 전략마다 400회를 시행한다. 처치 누적 수는 아래 표를 참조한다. 재능을 순환하며 시험하고 인연과 일부 보상을 건너뛴다. 서로 다른 시드 구간과 선택 정책을 쓰므로 실제 승률 또는 인과 비교가 아니다.
- tools/v8-smoke.js는 전용 임시 브라우저 프로필에서만 테스트 HTML 끝에 삽입한다. 적 체력 변경 없이 버튼을 조작하고 저장 내용과 엔딩 기록을 검사한다. 일반 플레이 페이지에는 포함하지 않는다.
- npm.cmd run typecheck와 npm.cmd run build, 기존 앱 테스트 88파일에서 1,199건 통과, 미작성 1건. 별도 HTML은 아래 시뮬레이션과 브라우저 시험으로 검증한다. Vite 번들 크기 경고가 남는다.

| 전략 | 1장 | 2장 | 3장 | 4장 | 5장 |
|---|---:|---:|---:|---:|---:|
| 축약 경로 | 400 | 398 | 398 | 299 | 117 |
| 항로 무작위·공격 우선 | 400 | 396 | 320 | 68 | 3 |
| 정비·방어·액티브 활용 | 400 | 399 | 372 | 247 | 128 |

다음 검증은 동일한 해역과 손패를 고정한 대응 비교다. 현재 실험에서는 4장 진입 전 방어 수단, 정비 접근성, 초반 카드 교체 과정부터 확인한다.


## 추가 대응 시험

인생 번호별 초기 시드와 각 장·노드의 선택용 난수를 재설정했다. 플레이가 갈라지면 덱 순환과 체력이 달라질 수 있다. 두 전략이 중간에 같은 카드를 뽑는다고 가정하지 않는다. 각 400회씩 별도 시험했다.

| 행동 정책 | 1장 | 2장 | 3장 | 4장 | 5장 |
|---|---:|---:|---:|---:|---:|
| 기본 | 400 | 397 | 307 | 60 | 2 |
| 방어·회복 활용 | 400 | 395 | 324 | 127 | 10 |
| 액티브 활용 | 400 | 398 | 334 | 72 | 5 |
| 두 정책 병행 | 400 | 397 | 342 | 151 | 22 |

위 수치는 전투 종료까지 플레이한 진단용 정책의 결과다. 카드 교체 보상과 인연은 자동 시험에서 건너뛴다. 이 결과만으로 적 체력을 일괄 낮추지 않는다. 재굴림·카드 교체·실제 플레이 습관 포함 후 재평가한다.
