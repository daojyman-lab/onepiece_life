extends RefCounted

const Stories=preload("res://crew_stories.gd")
const GREETINGS=[
	"등대 불빛이 세 번 돌면 순풍이야. 돛 올릴까?",
	"칼집 소리로 알아봤어? 이젠 뽑을 땐 소리도 안 나.",
	"손 좀 줘 봐. 맥이 빠르네. 나도 그래.",
	"수평선에 돛이 뜨기도 전에 깃발 끝부터 알아봤어.",
	"딱 맞춰 왔네. 등대 아래에 한 솥 끓여 놨어.",
	"부두가 삐걱대길래 고쳐 놨어. 이제 마음껏 뛰어와!",
	"등대 계단을 한숨에 올랐네? 어디, 내려갈 땐 경주할까?"
]
# Each pair follows the two role rewards in CrewStories.
const BONDS=[
	["이번 항해도 내가 뱃삯까지 벌어 올게.","오늘도 느긋하게 쉬어 갈 포구를 찾아뒀어."],
	["이번엔 내 첫 칼을 받아 봐, 선장.","등 뒤는 그때처럼 내게 맡겨."],
	["오늘은 내가 먼저 소매를 걷을게.","출항 전에 다 같이 검진부터 하자."],
	["이번엔 상금으로 다 같이 한턱내자.","숨을 맞춰 봐. 둘이 쏴도 한 발처럼 들릴걸."],
	["선장 몫은 두 그릇이야. 다 먹고 가.","이번엔 나도 같이 앉을게. 옆자리 비었지?"],
	["솜씨가 늘었어. 다음 항구에선 두 배로 받을걸.","선장이 디딜 자리는 벌써 단단히 손봐 뒀어."],
	["그때보다 숨이 길어졌네. 한 바퀴 더 뛸까?","네 보폭을 따라잡는 데 꼬박 두 해가 걸렸어."]
]

static func dialogue(t,k:int) -> String:
	if k==0: return "두 해 동안 이 등대를 몇 번이나 그렸는지 몰라. 다들 어서 와!"
	if k<=0 or k==2 or k>=t.roles.size(): return ""
	var role=t.roles[k]
	if role not in range(GREETINGS.size()): return ""
	var id=t.boons.get("profiles",{}).get(k,-1)
	if not id is int or id not in range(Stories.PERSONAL.size()): return GREETINGS[role]
	if Stories.Directory.role(id)!=role: return GREETINGS[role]
	var choice=t.boons.get("conversations",{}).get(id)
	if choice is bool:
		return "‘%s’ 기억나? %s"%[Stories.PERSONAL[id][0],BONDS[role][0 if choice else 1]]
	return GREETINGS[role]
