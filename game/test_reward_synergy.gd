extends SceneTree

const Combat=preload("res://combat.gd")
const FINISHER="회전 뒤꿈치차기"
const SETUP="턱밑 두 번 치기"

func _initialize():
	var decks=[["베기","돌파 명령"],["잽","연환권",SETUP],["엄호","연막"],["잽","속공"]]
	var before=var_to_bytes(decks)
	var both=Combat.Signatures.reward_hint(decks,1,1,FINISHER)
	assert("연막" in both and SETUP in both and "조건부" in both,both)
	var shared=Combat.Signatures.reward_hint(decks,1,2,FINISHER)
	assert("연막" in shared and SETUP not in shared and "조건부" not in shared,shared)
	assert(Combat.Signatures.reward_hint(decks,1,1,"잽")=="")
	assert(before==var_to_bytes(decks))
	decks[2]=["엄호","공동 방어"]
	var personal=Combat.Signatures.reward_hint(decks,1,0,FINISHER)
	assert(SETUP in personal and "조건부" in personal and "연막" not in personal,personal)
	assert("없음" in Combat.Signatures.reward_hint(decks,1,2,FINISHER))
	assert("없음" in Combat.Signatures.reward_hint(decks,3,1,FINISHER))
	print("PASS replacement-aware reward hints, shared setup, conditional sources and owner isolation")
	quit()
