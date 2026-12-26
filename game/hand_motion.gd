extends RefCounted

var encounter
var actor=-1
var turn=-1
var previous={}
var fresh={}
var sequence=0

func spent(owner,index):
	if previous.has(owner) and index>=0 and index<previous[owner].size():
		previous[owner].remove_at(index)

func begin(c):
	if encounter!=c:
		previous.clear()
		encounter=c
	fresh.clear()
	sequence=0
	for k in [c.actor,2]:
		var old=previous.get(k,[]).duplicate()
		if k!=2 and (actor!=c.actor or turn!=c.turn): old=[]
		var slots=[]
		for i in range(c.hands[k].size()):
			var card=c.hands[k][i]
			if card in old: old.erase(card)
			else: slots.append(i)
		fresh[k]=slots
		previous[k]=c.hands[k].duplicate()
	actor=c.actor
	turn=c.turn

func dealt(owner,index):
	return index in fresh.get(owner,[])

func attach(b:Button,owner:int,index:int,reduced=false):
	b.set_meta("hand_slot",Vector2i(owner,index))
	if reduced: return
	b.resized.connect(func(): b.pivot_offset=Vector2(b.size.x*0.5,b.size.y))
	b.mouse_entered.connect(_hover.bind(b,true))
	b.mouse_exited.connect(_hover.bind(b,false))
	b.focus_entered.connect(_focus.bind(b,true))
	b.focus_exited.connect(_focus.bind(b,false))
	if dealt(owner,index):
		b.set_meta("arrival",true)
		b.modulate.a=0.65
		b.scale=Vector2(0.92,0.8)
		b.rotation=-0.035 if owner!=2 else 0.035
		_move(b,Vector2.ONE,0.19,sequence*0.026)
		sequence+=1

func _hover(b,active):
	b.set_meta("pointed",active)
	_refresh(b)

func _focus(b,active):
	b.set_meta("focused",active)
	_refresh(b)

func _refresh(b):
	var lifted=not b.disabled and (b.get_meta("pointed",false) or b.get_meta("focused",false))
	b.z_index=2 if lifted else 0
	_move(b,Vector2(1.04,1.09) if lifted else Vector2.ONE,0.12,0.0)

func _move(b,goal,duration,delay):
	if b.has_meta("lift"): b.get_meta("lift").kill()
	var tween=b.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	b.set_meta("lift",tween)
	tween.tween_property(b,"modulate:a",1.0,duration).set_delay(delay)
	tween.tween_property(b,"scale",goal,duration).set_delay(delay)
	tween.tween_property(b,"rotation",0.0,duration).set_delay(delay)

func launch(ui,owner,index):
	if not ui.is_inside_tree(): return
	for b in ui.content.find_children("*","Button",true,false):
		if b.get_meta("hand_slot",Vector2i(-1,-1))!=Vector2i(owner,index): continue
		var ghost=b.duplicate(0)
		for key in ghost.get_meta_list(): ghost.remove_meta(key)
		ghost.mouse_filter=Control.MOUSE_FILTER_IGNORE
		ghost.focus_mode=Control.FOCUS_NONE
		ghost.z_index=5
		ghost.position=b.global_position
		ghost.size=b.size
		ghost.pivot_offset=b.size*0.5
		ghost.theme=ui.content.theme
		ui.get_tree().root.add_child(ghost)
		var tween=ghost.create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		ghost.set_meta("flight",tween)
		tween.tween_property(ghost,"position:y",ghost.position.y-84,0.24)
		tween.tween_property(ghost,"scale",Vector2(0.72,0.72),0.24)
		tween.tween_property(ghost,"modulate:a",0.0,0.16).set_delay(0.08)
		tween.chain().tween_callback(ghost.queue_free)
		break

func link_cards(target:Button,setup:Button):
	if not setup.has_meta("chain_highlight"):
		setup.set_meta("chain_highlight",false)
		setup.draw.connect(_draw_link.bind(setup))
	target.mouse_entered.connect(_mark_link.bind(setup,1))
	target.mouse_exited.connect(_mark_link.bind(setup,-1))
	target.focus_entered.connect(_mark_link.bind(setup,1))
	target.focus_exited.connect(_mark_link.bind(setup,-1))

func _mark_link(setup,delta:int):
	if not is_instance_valid(setup): return
	var count=maxi(0,setup.get_meta("chain_count",0)+delta)
	setup.set_meta("chain_count",count)
	setup.set_meta("chain_highlight",count>0)
	setup.queue_redraw()

func _draw_link(setup:Button):
	if not setup.get_meta("chain_highlight",false): return
	var edge=Rect2(Vector2(2,2),setup.size-Vector2(4,4))
	setup.draw_rect(edge,Color("#081429"),false,5)
	setup.draw_rect(edge,Color("#83ffbb"),false,3)
