extends Control
const Backdrop=preload("res://sea_stage.gd")
const Figure=preload("res://deck_figure.gd")
const Portrait=preload("res://portrait_button.gd")
var scenery=Backdrop.new()
var figures=[]
var portraits=[]
var foe=Figure.new()
var escort=null
const Flash=preload("res://impact_flash.gd")
const COLORS={"hit":Color("#ff9472"),"block":Color("#86eaff"),"heal":Color("#7affad"),"break":Color("#ffd876")}
const PREFIX={"hit":"−","block":"방어 +","heal":"+","break":"방어 −"}
var foe_button=Portrait.new()
var enemy_side=false
var drag_start=null
var manual=false
var observer:Callable
var banner=Label.new()

func setup(ui,show_attack=false):
	name="BattleStage"
	size_flags_horizontal=SIZE_EXPAND_FILL
	size_flags_vertical=SIZE_EXPAND_FILL
	custom_minimum_size.y=166
	clip_contents=true
	add_child(scenery)
	scenery.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	scenery.mouse_filter=MOUSE_FILTER_IGNORE
	observer=ui.inspect_enemy
	var c=ui.state
	var t=ui.trip
	for k in t.crew():
		var f=Figure.new()
		f.role=t.roles[k]
		f.weapon=t.items.gear[k] if k<t.items.gear.size() else ""
		f.profile=t.boons.get("profiles",{}).get(k,-1)
		f.active=k==c.actor
		f.fallen=c.hp[k]<=0
		f.mouse_filter=MOUSE_FILTER_IGNORE
		add_child(f)
		figures.append(f)
		var b=Portrait.new()
		b.name="Crew%d"%k
		b.role=f.role
		b.profile=f.profile
		b.active=f.active
		b.chosen=k==c.target
		b.ratio=float(c.hp[k])/maxi(c.max_hp[k],1)
		b.disabled=f.fallen
		if ui.options.tips:
			b.tooltip_text="%s    체력 %d / %d    방어 %d\n패기    %s\n%s"%[ui.owner_name(k),c.hp[k],c.max_hp[k],c.block[k],ui.haki_summary(k),ui.fruit_menu.summary(t,k)]
			b.tooltip_text+="\n무기    "+ui.weapon_label(f.weapon)+"\nA / D  아군 대상 변경"
		b.pressed.connect(_select.bind(ui,k))
		portraits.append(b)
		add_child(b)
	foe.enemy=true
	foe.mouse_filter=MOUSE_FILTER_IGNORE
	add_child(foe)
	if c.echoes.get("support_hp",0)>0:
		escort=preload("res://guard_escort.gd").new()
		escort.chapter=c.chapter
		escort.ratio=float(c.echoes.support_hp)/c.chapter
		escort.mouse_filter=MOUSE_FILTER_IGNORE
		add_child(escort)
	foe_button.name="EnemyPortrait"
	foe.variant=posmod(hash(t.foe[0]),5)
	foe_button.variant=foe.variant
	foe_button.enemy=true
	if show_attack and not ui.options.reduced: foe.strike()
	foe_button.ratio=float(c.enemy)/maxi(c.enemy_max,1)
	if ui.options.tips:
		foe_button.tooltip_text=t.foe[0]+"    ·    Q  적과 아군 전환\n"+c.intent_detail()
		var cycle=c.child_pattern()
		if cycle!="": foe_button.tooltip_text+="\n"+cycle
	foe_button.pressed.connect(func(): switch_side(not enemy_side))
	add_child(foe_button)
	banner.mouse_filter=MOUSE_FILTER_IGNORE
	banner.add_theme_font_size_override("font_size",17 if ui.options.large else 15)
	banner.add_theme_color_override("font_outline_color",Color("#071123"))
	banner.add_theme_constant_override("outline_size",6)
	banner.text="%s   ♥ %d / %d    방어 %d"%[ui.owner_name(c.target),c.hp[c.target],c.max_hp[c.target],c.block[c.target]]
	add_child(banner)
	resized.connect(_layout)
	_show(show_attack or ui.inspected_encounter==c)
	if show_attack:
		var timer=Timer.new()
		timer.wait_time=0.7
		timer.one_shot=true
		timer.autostart=true
		timer.timeout.connect(_resume)
		add_child(timer)

func cycle_target(ui,direction:int):
	var alive=ui.state.living()
	if alive.is_empty(): return
	var current=alive.find(ui.state.target)
	var next=posmod(current+direction,alive.size()) if current>=0 else (0 if direction>0 else alive.size()-1)
	if alive[next]==ui.state.target:
		switch_side(false)
		return
	_select(ui,alive[next])

func _select(ui,k):
	observer.call(false)
	ui.commit(func(): ui.state.target=k)

func _resume():
	if not manual: _show(false)

func switch_side(value):
	manual=true
	observer.call(value)
	_show(value)

func _show(value):
	enemy_side=value
	scenery.enemy_side=value
	scenery.queue_redraw()
	foe.visible=value
	if escort: escort.visible=value
	banner.visible=not value
	for f in figures: f.visible=not value

func _gui_input(event):
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT or event is InputEventScreenTouch:
		if event.pressed: drag_start=event.position
		elif drag_start!=null:
			var delta=event.position-drag_start
			if absf(delta.x)>45 and absf(delta.x)>absf(delta.y): switch_side(delta.x>0)
			drag_start=null

func _layout():
	var height=minf(182,size.y*0.81)
	var bottom=size.y*0.9
	var rows=clampi(int((size.y-4)/48),1,7)
	var left=12+50*ceili(float(figures.size())/rows)
	var span=maxf(100,size.x-left-78)
	var gap=minf(height*1.06,span/figures.size())
	for i in range(figures.size()):
		var f=figures[i]
		var h=minf(height,1.48*gap)*(1.0 if f.active else 0.86)
		f.size=Vector2(h*0.75,h)
		f.position=Vector2(left+maxf(span*0.43,gap*figures.size()*0.5)+(i-(figures.size()-1)*0.5)*gap-f.size.x*0.5,bottom-h)
		var b=portraits[i]
		b.size=Vector2(46,46)
		b.position=Vector2(6+50*(i/rows),5+48*(i%rows))
	foe.size=Vector2(height*0.8,height*1.07)
	foe.position=Vector2(size.x*0.68-foe.size.x/2,bottom-foe.size.y)
	if escort:
		escort.size=Vector2(height*0.55,height*0.74)
		escort.position=Vector2(foe.position.x-escort.size.x-12,bottom-escort.size.y)
	foe_button.size=Vector2(46,46)
	foe_button.position=Vector2(size.x-53,6)
	banner.position=Vector2(left+5,2)

func feedback(changes,crew,reduced=false):
	if changes.is_empty(): return
	call_deferred("_animate",changes,crew,reduced)

func _animate(changes,crew,reduced=false):
	if not is_inside_tree() or is_queued_for_deletion(): return
	var offsets={}
	if not reduced and changes.any(func(change): return change[0]==-1 and change[1] in ["hit","break"]):
		for f in figures:
			if f.active: f.strike()
	for change in changes:
		var owner=change[0]
		var kind=change[1]
		var index=crew.find(owner)
		if owner!=-1 and index<0: continue
		var target=foe if owner==-1 else figures[index]
		var compact=not target.visible
		if compact: target=foe_button if owner==-1 else portraits[index]
		if kind=="hit" and not reduced:
			if compact:
				target.self_modulate=Color(1.4,0.48,0.4)
				create_tween().tween_property(target,"self_modulate",Color.WHITE,0.22)
			else:
				target.react()
		var center=target.position+target.size*0.5
		var diameter=64 if compact else 124
		if not reduced and not offsets.has(owner):
			var flash=Flash.new()
			flash.mouse_filter=MOUSE_FILTER_IGNORE
			flash.kind="block" if kind=="break" else kind
			flash.size=Vector2.ONE*diameter
			flash.position=center-flash.size*0.5
			add_child(flash)
			var effect=create_tween()
			effect.tween_property(flash,"progress",1.0,0.45)
			effect.tween_callback(flash.queue_free)
		var label=Label.new()
		label.mouse_filter=MOUSE_FILTER_IGNORE
		label.text=PREFIX[kind]+str(change[2])
		label.add_theme_color_override("font_color",COLORS[kind])
		label.add_theme_color_override("font_outline_color",Color("#111429"))
		label.add_theme_constant_override("outline_size",6)
		label.add_theme_font_size_override("font_size",18 if compact else 23)
		add_child(label)
		var shift=offsets.get(owner,0)
		offsets[owner]=shift+1
		var x=center.x-label.get_minimum_size().x*0.5
		if compact: x=target.position.x-label.get_minimum_size().x-8 if owner==-1 else target.position.x+50
		elif owner==-1: x=target.position.x+target.size.x+8
		label.position=Vector2(clampf(x,4,size.x-label.get_minimum_size().x-4),clampf(center.y-8+shift*25,19,size.y-29))
		if reduced:
			create_tween().tween_callback(label.queue_free).set_delay(0.85)
			continue
		var tween=create_tween().set_parallel()
		tween.tween_property(label,"position:y",label.position.y-18,0.56)
		tween.tween_property(label,"modulate:a",0.0,0.23).set_delay(0.4)
		tween.chain().tween_callback(label.queue_free)
