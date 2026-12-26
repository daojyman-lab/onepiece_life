extends SceneTree
const Save = preload("res://checkpoint.gd")
const Life = preload("res://childhood.gd")
const Voyage = preload("res://voyage.gd")
var prefix = "res://.test-save-"+str(OS.get_process_id())+"-"

func check(l,t=null,c=null):
	var store = Save.new(prefix)
	store.resume()
	assert(store.save(l,t,c))
	var fresh = Save.new(prefix)
	var restored = fresh.resume()
	assert(restored.size()==3)
	assert(fresh.fields(l)==fresh.fields(restored[0]))
	if t:
		assert(fresh.fields(t)==fresh.fields(restored[1]))
		assert(restored[1].life==restored[0])
	if c: assert(fresh.fields(c)==fresh.fields(restored[2]))
	return restored

func _initialize():
	seed(43)
	var old_origin={"version":1,"origin":Save.new(prefix).fields(Life.new())}
	old_origin.origin.erase("ascension")
	assert(Save.new(prefix).decode(old_origin)[0].ascension==0)
	old_origin.origin.ascension=11
	assert(Save.new(prefix).decode(old_origin).is_empty())
	var l = Life.new()
	for i in range(3):
		l.choose(i)
		l=check(l)[0]
	var t = Voyage.new(l)
	var c = t.fight()
	c.roll()
	c.play(c.actor,0)
	var old_store = Save.new(prefix)
	var legacy = {"origin":old_store.fields(l),"version":1,"trip":old_store.fields(t),"combat":old_store.fields(c)}
	legacy.origin.erase("background")
	legacy.origin.erase("talent")
	legacy.combat.erase("birth")
	legacy.combat.erase("talent")
	legacy.origin.erase("friend_id")
	legacy.origin.erase("promised")
	for status in ["cover_bonus","slash_bonus","oil","meal_bonus","serving","meal_used","supper","wet","weak","mark","reduction","healing_bonus","previous_skill"]:
		legacy.combat.erase(status)
	for field in ["discounts","retained","held","wait_turns"]: legacy.combat.erase(field)
	legacy.combat.erase("max_hp")
	legacy.origin.erase("mentor")
	legacy.combat.erase("mentor")
	legacy.combat.erase("active_used")
	legacy.origin.erase("gift")
	legacy.origin.erase("gift_options")
	for field in ["journal","boons","roles","candidates","recruit_id","farewell","relics","stock","serviced","items","cache_step","found","weapon_owner"]: legacy.trip.erase(field)
	legacy.combat.erase("weapon_bonus")
	legacy.trip.erase("first_fight")
	legacy.combat.erase("bonus_roll")
	legacy.combat.erase("enemy_max")
	legacy.combat.erase("cannon_disabled")
	var migrated = old_store.decode(legacy)
	assert(migrated[0].gift=="" and not migrated[2].bonus_roll)
	assert(migrated[2].enemy_max==45 and not migrated[2].cannon_disabled)
	var restored = check(l,t,c)
	t=restored[1]
	l=t.life
	c=restored[2]
	c.end_turn()
	c.enemy=0
	t.victory(c)
	check(l,t)
	t.advance(true)
	check(l,t)
	t.enter("전투")
	c=t.fight()
	c.enemy=0
	t.victory(c)
	t.selected=1
	check(l,t)
	t.equip(1)
	t.page="inventory"
	t.inventory_owner=1
	t.bag_slot=0
	check(l,t)
	var store=Save.new(prefix)
	var saved=store.resume()
	assert(saved[1].page=="inventory")
	var bad = FileAccess.open(store.slot(store.generation),FileAccess.WRITE)
	bad.store_8(1)
	bad.close()
	var recovered=Save.new(prefix)
	var old=recovered.resume()
	assert(old[1].page=="reward" and not recovered.warning.is_empty())
	assert(recovered.save(old[0],old[1],null))
	for i in range(2):
		bad=FileAccess.open(store.slot(i),FileAccess.WRITE)
		bad.store_8(1)
		bad.close()
	var blocked=Save.new(prefix)
	assert(blocked.resume().is_empty() and not blocked.save(l,t,null))
	for i in range(2): DirAccess.remove_absolute(ProjectSettings.globalize_path(store.slot(i)))
	print("PASS checkpoint, interrupted save recovery, incompatible data protection")
	quit()
