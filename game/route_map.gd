extends Control

signal selected(node:String)

const Lines=preload("res://route_lines.gd")
const History=preload("res://route_history.gd")
var visited={}
var preview=-1
const ROWS = 7
const RADIUS = 23.0
const GOLD = Color("#ffcf65")
const INK = Color("#0b1430")
const ICE = Color("#c5e4f8")
const MUTED = Color("#67819b")
var road:Array = []
var step = 0
var first = 0
var stops:Array = []
var scroll = VScrollBar.new()
var recenter=Compass.new()
var key_hint=Label.new()

func _init():
	custom_minimum_size = Vector2(0,430)
	size_flags_horizontal = SIZE_EXPAND_FILL
	clip_contents = true
	key_hint.hide()
	key_hint.mouse_filter=MOUSE_FILTER_IGNORE
	key_hint.z_index=2
	key_hint.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	key_hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	key_hint.add_theme_color_override("font_color",ICE)
	var frame=StyleBoxFlat.new()
	frame.bg_color=Color("#101e38")
	frame.set_border_width_all(1)
	frame.border_color=GOLD
	frame.set_corner_radius_all(6)
	frame.set_content_margin_all(6)
	key_hint.add_theme_stylebox_override("normal",frame)
	add_child(key_hint)
	add_child(scroll)
	add_child(recenter)
	recenter.tooltip_text="현재 항로로 돌아가기"
	recenter.pressed.connect(_return_to_step)
	scroll.step = 1
	scroll.page = ROWS
	scroll.value_changed.connect(_scrolled)
	resized.connect(_layout)

func setup(route:Array, current:int, trip=null):
	key_hint.hide()
	road = route.duplicate(true)
	step = current
	preview=-1
	visited=History.visited(trip,road,current)
	for stop in stops:
		remove_child(stop)
		stop.queue_free()
	stops.clear()
	for i in range(road.size()):
		for j in range(road[i].size()):
			var stop = Port.new()
			stop.level = i
			stop.lane = j
			stop.kind = road[i][j]
			stop.disabled = i!=step
			stop.past = i<step
			stop.chosen=visited.get(i,-1)==j
			stop.tooltip_text = preload("res://forecast.gd").node_hint(trip,i,stop.kind)
			stop.focus_mode = FOCUS_NONE if stop.disabled else FOCUS_ALL
			stop.mouse_default_cursor_shape = CURSOR_ARROW if stop.disabled else CURSOR_POINTING_HAND
			if stop.chosen: stop.tooltip_text+=" · 방문 완료"
			if not stop.disabled:
				stop.mouse_entered.connect(_preview.bind(j))
				stop.mouse_exited.connect(_preview.bind(-1))
				stop.focus_entered.connect(_preview.bind(j))
				stop.focus_entered.connect(_focus_hint.bind(stop))
				stop.focus_exited.connect(key_hint.hide)
				stop.focus_exited.connect(_preview.bind(-1))
			stop.pressed.connect(_pick.bind(stop))
			add_child(stop)
			stops.append(stop)
	scroll.visible = road.size()>ROWS
	scroll.max_value = maxi(ROWS,road.size())
	scroll.value = maxi(0,road.size()-ROWS-step+int(visited.has(step-1)))
	_scrolled(scroll.value)

func _focus_hint(stop):
	key_hint.text=stop.tooltip_text
	key_hint.size=Vector2(maxf(50,size.x-68),0)
	key_hint.position=Vector2(20,8 if stop.position.y>size.y/2 else size.y-key_hint.get_combined_minimum_size().y-8)
	key_hint.show()

func navigate(key):
	if step not in range(road.size()): return false
	if key==KEY_HOME:
		_return_to_step()
		return true
	if key in [KEY_PAGEUP,KEY_PAGEDOWN]:
		if not scroll.visible: return false
		scroll.value+=(ROWS-1)*(-1 if key==KEY_PAGEUP else 1)
		return true
	var lane=key-KEY_1
	if lane not in range(road[step].size()): return false
	for stop in stops:
		if stop.level==step and stop.lane==lane and not stop.disabled:
			if not stop.visible: _return_to_step()
			stop.grab_focus()
			_focus_hint(stop)
			return true
	return false

func _return_to_step():
	scroll.value=maxi(0,road.size()-ROWS-step+int(visited.has(step-1)))
	for stop in stops:
		if stop.level==step and stop.visible:
			stop.grab_focus()
			break

func _preview(lane):
	preview=lane
	queue_redraw()

func _pick(stop):
	if stop.level==step and stop.visible and not stop.disabled:
		selected.emit(stop.kind)

func _scrolled(value):
	key_hint.hide()
	preview=-1
	first = maxi(0,road.size()-ROWS-int(value))
	_layout()

func _point(i,j):
	var height = size.y/ROWS
	var spacing = minf(size.x*0.22,222)
	var x = size.x/2 + (j-(road[i].size()-1)*0.5)*spacing
	return Vector2(x,size.y-height*(i-first+0.5)).round()

func _layout():
	recenter.visible=step in range(road.size()) and (step<first or step>=first+ROWS)
	recenter.position=Vector2(6,6 if step>=first+ROWS else size.y-50)
	recenter.size=Vector2(44,44)
	scroll.position = Vector2(size.x-22,12)
	scroll.size = Vector2(12,maxf(0,size.y-24))
	for stop in stops:
		stop.visible = stop.level>=first and stop.level<first+ROWS
		stop.position = _point(stop.level,stop.lane)-Vector2.ONE*RADIUS
		stop.size = Vector2.ONE*RADIUS*2
		if stop.has_focus() and stop.visible: _focus_hint(stop)
	queue_redraw()

func _gui_input(event):
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_WHEEL_UP:
			scroll.value -= 1
			accept_event()
		elif event.button_index==MOUSE_BUTTON_WHEEL_DOWN:
			scroll.value += 1
			accept_event()

func _draw():
	draw_rect(Rect2(Vector2.ZERO,size),INK)
	for i in range(maxi(0,first-1),mini(first+ROWS,road.size()-1)):
		_connections(i)
	for y in [1.0,size.y-1.0]:
		draw_line(Vector2(0,y),Vector2(size.x,y),Color("#af8947"),1.5,true)

# All lanes merge between rows. Only paint the outer bends once.
func _connections(i):
	if road[i].is_empty() or road[i+1].is_empty(): return
	if i<step-1 and visited.has(i) and visited.has(i+1):
		Lines.paint(self,Lines.path(_point(i,visited[i]),_point(i+1,visited[i+1])),Color("#bc9a54"),2.2)
		return
	var sources=range(road[i].size())
	if i<step and visited.has(i): sources=[visited[i]]
	var targets=range(road[i+1].size())
	var color=Color("#6684ab") if i>=step else MUTED
	if i==step-1: color=GOLD
	var edges=[]
	for j in sources: edges.append(_point(i,j))
	for j in targets: edges.append(_point(i+1,j))
	var left=edges[0].x
	var right=left
	for p in edges:
		left=minf(left,p.x)
		right=maxf(right,p.x)
	var middle=(edges[0].y+edges[-1].y)*0.5
	if left==right:
		Lines.paint(self,Lines.path(edges[0],edges[-1]),color,1.8)
	else:
		var radius=minf(7.0,(right-left)*0.5)
		Lines.paint(self,Lines.path(Vector2(left+radius,middle),Vector2(right-radius,middle)),color,1.8)
		for p in edges:
			var branch=PackedVector2Array([p,Vector2(p.x,middle)])
			if p.x==left or p.x==right:
				var other=Vector2(right if p.x==left else left,2*middle-p.y)
				var curve=Lines.path(p,other)
				branch=curve.slice(0,curve.size()/2)
			Lines.paint(self,branch,color,1.8)
	if i==step-1 and preview in targets and visited.has(i):
		var chosen=Lines.path(_point(i,visited[i]),_point(i+1,preview))
		draw_polyline(chosen,GOLD,3.0,true)

class Compass extends Button:
	func _init():
		flat=true
		mouse_default_cursor_shape=CURSOR_POINTING_HAND

	func _draw():
		var mid=size*0.5
		var color=ICE if is_hovered() or has_focus() else GOLD
		draw_circle(mid,17,INK)
		draw_circle(mid,15,color,false,2,true)
		draw_circle(mid,5,color,true,-1,true)
		for d in [Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]:
			draw_line(mid+d*10,mid+d*20,color,2,true)

class Port extends Button:
	const PixelAssets=preload("res://pixel_assets.gd")
	const ICONS={
		"전투":"Iron Sword","강적":"Golden Sword","보스":"Skull",
		"보물":"Chest","수련":"Book","정비":"Torch","상점":"Golden Coin",
		"선술집":"Beer","인연":"Heart","사건":"Scroll"
	}
	var level:int
	var lane:int
	var kind:String
	var past:bool
	var chosen=false

	func _init():
		texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		for key in ["normal","hover","pressed","hover_pressed","disabled","focus"]:
			add_theme_stylebox_override(key,StyleBoxEmpty.new())

	func _draw():
		var mid = size/2
		var color = (MUTED if past else ICE) if disabled else GOLD
		var hot = not disabled and (is_hovered() or has_focus())
		if chosen: color=Color("#e8bb60")
		if not disabled:
			draw_circle(mid,23,Color("#73542e"),true,-1,true)
		draw_circle(mid,20,GOLD if hot else INK,true,-1,true)
		draw_circle(mid,20,color,false,2.5 if not disabled else 1.4,true)
		if hot: color = INK
		if ICONS.has(kind):
			var icon:Texture2D=PixelAssets.texture("icons/"+ICONS[kind])
			if icon:
				var tint=Color("#8397ac") if past and not chosen else Color.WHITE
				draw_texture_rect(icon,Rect2(mid-Vector2(16,16),Vector2(32,32)),false,tint)
				if chosen: draw_circle(mid+Vector2(14,-14),4,GOLD,true,-1,true)
				return
		if chosen: draw_circle(mid+Vector2(14,-14),4,GOLD,true,-1,true)
		draw_set_transform(mid)
		match kind:
			"전투","강적":
				for side in [-1,1]:
					var dir = Vector2(side,-1)
					var guard = Vector2(3,side*3)
					draw_line(-dir*9,dir*9,color,2.8,true)
					draw_line(-dir*5-guard,-dir*5+guard,color,2,true)
				if kind=="강적":
					draw_circle(Vector2.ZERO,7,INK,true,-1,true)
					draw_circle(Vector2.ZERO,6,color,true,-1,true)
					for x in [-2.5,2.5]: draw_circle(Vector2(x,0),1.6,INK)
			"보스":
				draw_colored_polygon(PackedVector2Array([Vector2(-10,-6),Vector2(-5,0),Vector2(0,-10),Vector2(5,0),Vector2(10,-6),Vector2(8,6),Vector2(-8,6)]),color)
				draw_line(Vector2(-8,9),Vector2(8,9),color,2,true)
			"보물":
				draw_rect(Rect2(-10,-7,20,15),color,false,2)
				draw_line(Vector2(-10,-1),Vector2(10,-1),color,2)
				draw_rect(Rect2(-2,-3,4,6),color)
			"수련":
				for radius in [4,10]:
					draw_circle(Vector2.ZERO,radius,color,false,2,true)
				draw_line(Vector2.ZERO,Vector2(10,-10),color,2,true)
			"정비":
				draw_line(Vector2(-10,0),Vector2(10,0),color,6)
				draw_line(Vector2(0,-10),Vector2(0,10),color,6)
			"상점":
				draw_rect(Rect2(-9,-3,18,12),color,false,2)
				draw_rect(Rect2(-11,-9,22,6),color)
				draw_rect(Rect2(-3,1,6,8),color)
			"선술집":
				draw_arc(Vector2(5,1),5,-PI/2,PI/2,14,color,2.6,true)
				draw_rect(Rect2(-9,-5,14,15),color,false,2.4,true)
				for x in [-4,0]:
					draw_line(Vector2(x,-1),Vector2(x,6),color,1.8,true)
				for foam in [Vector3(-7,-7,3.6),Vector3(-2,-9,4.3),Vector3(3,-7,3.7)]:
					draw_circle(Vector2(foam.x,foam.y),foam.z,color,true,-1,true)
			"인연":
				for side in [-1,1]:
					draw_circle(Vector2(5*side,-4),5.7,color,true,-1,true)
				draw_colored_polygon(PackedVector2Array([Vector2(-10,-2),Vector2(10,-2),Vector2(0,10)]),color)
			_:
				draw_string(ThemeDB.fallback_font,Vector2(-10,8),"?",HORIZONTAL_ALIGNMENT_CENTER,20,23,color)
