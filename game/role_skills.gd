extends RefCounted
const BASE=preload("res://skills_sea.gd").ROWS+preload("res://skills_deck.gd").ROWS+preload("res://skills_command.gd").ROWS
const ADVANCED=BASE+preload("res://skills_adv_sea.gd").ROWS+preload("res://skills_adv_deck.gd").ROWS+preload("res://skills_adv_command.gd").ROWS
const CHAIN=preload("res://skills_chain_sea.gd").ROWS+preload("res://skills_chain_deck.gd").ROWS+preload("res://skills_chain_command.gd").ROWS
const RELAY=preload("res://skills_relay_sea.gd").ROWS+preload("res://skills_relay_deck.gd").ROWS+preload("res://skills_relay_command.gd").ROWS
const PRESSURE=preload("res://skills_pressure_sea.gd").ROWS+preload("res://skills_pressure_deck.gd").ROWS+preload("res://skills_pressure_command.gd").ROWS
const CYCLE=preload("res://skills_cycle_sea.gd").ROWS+preload("res://skills_cycle_deck.gd").ROWS+preload("res://skills_cycle_command.gd").ROWS
const WATCH=preload("res://skills_watch_sea.gd").ROWS+preload("res://skills_watch_deck.gd").ROWS+preload("res://skills_watch_command.gd").ROWS
const CREW_FINISH=[["두 줄의 항해일지",2,0,0,6,"both_spent","team",5]]
const ROWS=ADVANCED+CHAIN+RELAY+PRESSURE+CYCLE+WATCH+CREW_FINISH
const NAMES=["항해사","검사","선의","저격수","요리사","선목수","격투가","선장","공용"]
const LEVELS=[1,2,2,3,4,5]
const CHAPTERS=[2,2,3,3,4,5]
static var ids=index_cards()

static func index_cards():
	var result={}
	for i in range(ROWS.size()): result[ROWS[i][0]]=i
	return result

static func job_of(id:int) -> int:
	if id==ROWS.size()-1: return 8
	return id/6 if id<BASE.size() else ((id-BASE.size())/3)%NAMES.size()

static func level_of(id:int) -> int:
	if id==ROWS.size()-1: return 5
	return LEVELS[id%6] if id<BASE.size() else 3+(id-BASE.size())%3

static func chapter_of(id:int) -> int:
	return CHAPTERS[id%6] if id<BASE.size() else level_of(id)

static func eligible(owner,roles,level,chapter):
	var job=7 if owner==0 else (8 if owner==2 else roles[owner])
	var result=[]
	if job not in range(9): return result
	for i in range(ROWS.size()):
		if job_of(i)==job and level>=level_of(i) and chapter>=chapter_of(i): result.append(ROWS[i][0])
	return result

static func clue(card):
	var id=ids[card]
	return "항해 레벨 %d · %d장부터 %s 전투 보상"%[level_of(id),chapter_of(id),NAMES[job_of(id)]]
