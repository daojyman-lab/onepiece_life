extends RefCounted

const Combat=preload("res://combat.gd")
const DATA={
	"ember":["불씨 열매","자연계","행동 턴 첫 공격의 첫 타격 피해 +3"],
	"shell":["갑각 열매","동물계","매 턴 시작 시 자신에게 방어 4"],
	"lynx":["살쾡이 열매","동물계","행동 턴 첫 공격 후 에너지 +1"],
	"mist":["해무 열매","자연계","전투 중 처음 받는 타격의 피해 −6"],
	"frost":["서리 열매","자연계","젖은 적을 공격할 때마다 방어 3"],
	"hawk":["매 열매","동물계","행동 턴 첫 공격 후 적에게 표식 2턴"],
	"resin":["수지 열매","초인계","행동 턴 첫 방어 카드 사용 후 적에게 기름 3턴"],
	"eel":["전기뱀장어 열매","동물계","젖음을 소모하는 번개 공격의 첫 타격 피해 +4"],
	"echo":["울림 열매","초인계","행동 턴 세 번째 카드 사용 후 에너지 +1"],
	"tide":["밀물 열매","초인계","행동 턴 첫 공격 후 적에게 젖음 2턴"]
}
const PATHS={"power":"행동 턴 첫 타격 피해 +2","guard":"매 턴 시작 시 방어 +2"}

var student=-1
var reveal=-1
var chosen=-1
var picking=false
var forget=-1
var forgotten=""

func summary(t,k):
	var id=t.boons.get("fruits",{}).get(k,"")
	var path=t.boons.get("fruit_paths",{}).get(k,"")
	var result="비능력자"
	if id in DATA:
		result="%s    ·    %s"%[DATA[id][0],DATA[id][2]]
		if path in PATHS: result+="    /    "+PATHS[path]
	if k in t.boons.get("discipline",[]): result+="    /    첫 턴 방어 +3"
	return result

func select(k):
	student=k
	chosen=-1
	picking=false
	forget=-1

func pick_slot(index):
	picking=false
	if index>=0:
		chosen=index
		forget=-1

func slot_menu(ui,t):
	ui.caption("전용 카드를 장착할 자리를 고르세요. 기존 카드는 보관함으로 이동합니다.",18)
	var line
	for i in range(t.decks[student].size()):
		if i%3==0: line=ui.row()
		var card=t.decks[student][i]
		ui.archive_button(line,"%d번 · %s\n%s"%[i+1,card,Combat.describe(card)],pick_slot.bind(i),not t.valid_fruit_slot(student,i))
	ui.archive_button(ui.row(),"변경 취소",pick_slot.bind(-1))

func choose_forget(index):
	forget=index

func consume(t):
	var k=student
	if k<0 or t.page=="map": return
	if t.full_deck(k) and (forget<0 or not t.can_forget(k,forget)): return
	var removed=t.reserve[k][forget] if forget>=0 else ""
	t.eat_fruit(k,forget,chosen)
	if t.page=="map":
		reveal=k
		forgotten=removed
		select(-1)

func choose_reserve(ui,t):
	if forget>=0:
		var card=t.reserve[student][forget]
		ui.caption("보관함에서 영구 삭제    "+card+"    ·    "+Combat.describe(card),18)
		ui.button(ui.row(),"삭제 선택 취소",choose_forget.bind(-1))
		return
	ui.caption("보관함이 가득 찼습니다. 열매를 먹을 때 영구 삭제할 카드를 선택하세요.",18)
	var line
	var available=false
	for i in range(t.reserve[student].size()):
		if i%3==0: line=ui.row()
		var allowed=t.can_forget(student,i)
		available=available or allowed
		var card=t.reserve[student][i]
		ui.button(line,"%d. %s"%[i+1,card],choose_forget.bind(i),not allowed)
		line.get_child(-1).tooltip_text=Combat.describe(card)
	if not available: ui.caption("삭제 가능한 카드가 없습니다. 다른 사람이나 보상을 선택하세요.",17)

func study(t,path):
	if path=="": t.train_mundane(student)
	else: t.train_fruit(student,path)
	student=-1

func entry(ui,box):
	var t=ui.trip
	if t.port in ["보물","상점","강적"]:
		var id=t.boons.get("fruit_offer","")
		if id not in DATA: return
		var title=DATA[id][0] if t.fruit_visible() else "정체불명의 열매"
		if t.port=="상점": title+="   %d만 베리"%t.fruit_price()
		var eligible=t.crew().filter(func(k): return t.fruit_slot(k)>=0)
		ui.button(box,title+"    ·    먹을 사람 선택",select.bind(eligible.front() if eligible else -1),eligible.is_empty())
	else:
		ui.button(box,"개인 특훈",select.bind(0))

func awakening_hint(ui,k):
	var t=ui.trip
	var skill=preload("res://awakening.gd")
	if not skill.available(t,k): return ""
	var result=skill.preview(t,k)
	if result.is_empty(): return "잠재력 · 강화할 카드가 없어 이번 특훈에서 기회가 소진됩니다."
	return "잠재력 · %s %d번 · %s → %s    %s"%[ui.owner_name(result.owner),result.slot+1,result.card,result.upgraded,Combat.describe(result.upgraded)]

func show(ui):
	var t=ui.trip
	if reveal>=0:
		var k=reveal
		ui.caption(ui.owner_name(k)+"의 새로운 능력",28)
		ui.caption(summary(t,k),20)
		var skill=Combat.FRUIT_SKILLS[t.boons.fruits[k]]
		ui.caption("전용 카드    "+skill+"    ·    "+Combat.describe(skill),18)
		ui.caption("보관함으로 이동    "+t.reserve[k].back(),17)
		if forgotten!="": ui.caption("보관함에서 삭제    "+forgotten,17)
		ui.button(ui.row(),"항로로",func(): reveal=-1)
		return
	var eating=t.port in ["보물","강적","상점"]
	if eating:
		var id=t.boons.fruit_offer
		if t.fruit_visible():
			ui.caption(DATA[id][0]+"    ·    "+DATA[id][1],28)
			ui.caption(DATA[id][2],19)
		else:
			ui.caption("정체불명의 열매",28)
			ui.caption("먹고 나면 이름과 효과가 공개됩니다.",19)
		ui.caption("한 사람당 한 개만 먹을 수 있습니다. 다른 보상을 고르면 이 열매는 사라집니다.",17)
	else:
		ui.caption("개인 특훈    ·    한 명 선택",28)
	var tabs=ui.row()
	for k in t.crew():
		ui.button(tabs,ui.owner_name(k),select.bind(k),student==k)
	ui.caption(ui.owner_name(student)+"    /    "+summary(t,student),18)
	var powered=t.boons.get("fruits",{}).has(student)
	if eating:
		if picking:
			slot_menu(ui,t)
			return
		var slot=t.fruit_slot(student) if chosen<0 else chosen
		if slot>=0:
			var change=t.decks[student][slot]+" 보관    →    "
			if t.fruit_visible():
				var skill=Combat.FRUIT_SKILLS[t.boons.fruit_offer]
				change+=skill+"    ·    비용 %d    "%Combat.CARDS[skill][0]+Combat.describe(skill)
			else: change+="섭취 후 전용 카드 공개"
			ui.caption(change,18)
			ui.archive_button(ui.row(),"보관 카드 변경",func(): picking=true)
		var price=t.fruit_price() if t.port=="상점" else 0
		var cost=("%d만 베리 결제    ·    "%price if price else "")
		if price>t.gold: ui.caption("보유 %d만 베리    ·    %d만 베리 부족"%[t.gold,price-t.gold],17)
		var full=slot>=0 and t.full_deck(student)
		if full: choose_reserve(ui,t)
		if not full or forget>=0:
			var confirm="삭제 확정    ·    " if full else ""
			ui.button(ui.row(),confirm+cost+ui.owner_name(student)+"에게 먹이기",consume.bind(t),powered or slot<0 or t.gold<price)
	elif powered:
		if t.boons.get("fruit_paths",{}).has(student): ui.caption("이미 열매 특훈을 마쳤습니다.",18)
		else:
			var hint=awakening_hint(ui,student)
			if hint: ui.caption(hint,17)
			for path in PATHS:
				ui.button(ui.row(),"열매 강화    ·    "+PATHS[path],study.bind(t,path))
	else:
		ui.button(ui.row(),"기초 단련    ·    전투 첫 턴 방어 +3",study.bind(t,""),student in t.boons.get("discipline",[]))
		ui.caption("비능력자만 배울 수 있습니다. 나중에 열매를 먹어도 효과는 유지됩니다.",17)
	ui.button(ui.row(),"다른 보상 보기",select.bind(-1))

func journal(ui):
	var t=ui.trip
	var owners=t.boons.get("fruits",{})
	var consumed=t.boons.get("consumed",[])
	var known=t.boons.get("fruit_known",{})
	ui.caption("열매 수첩    ·    이번 항해",26)
	ui.caption("불씨와 갑각은 항상 공개됩니다. 다른 열매의 이름과 효과는 이번 항해에서 알아낸 것만 표시합니다.",17)
	var unknown=0
	for id in DATA:
		var holder=owners.find_key(id)
		var tag="공개"
		if holder!=null: tag=ui.owner_name(holder)
		elif id in consumed: tag="작별한 동료"
		elif id not in ["ember","shell"] and not known.get(id,false):
			unknown+=1
			continue
		var skill=Combat.FRUIT_SKILLS[id]
		ui.caption("%s   ·   %s   ·   %s     %s\n%s   ·   비용 %d     %s"%[DATA[id][0],DATA[id][1],tag,DATA[id][2],skill,Combat.CARDS[skill][0],Combat.describe(skill)],17)
	if unknown>0: ui.caption("미공개 열매 %d종"%unknown,17)
	ui.archive_button(ui.row(),"항로로",func(): ui.fruit_journal=false)
