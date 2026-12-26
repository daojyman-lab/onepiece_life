extends Button

const INK=Color("#0b1430")
const GOLD=Color("#ffcf65")
const IVORY=Color("#fff2d4")
const FOAM=Color("#65ead1")
const COATS=["#dc5547","#2695b7","#7353ae","#329681","#b76438","#e2a749","#2875aa","#bf476a"]

const Art=preload("res://pixel_assets.gd")
var variant=0
var profile=-1
var role=-1:
	set(value):
		role=value
		queue_redraw()
var enemy=false:
	set(value):
		enemy=value
		queue_redraw()
var active=false:
	set(value):
		active=value
		queue_redraw()
var chosen=false:
	set(value):
		chosen=value
		queue_redraw()
var ratio=1.0:
	set(value):
		ratio=clampf(value,0.0,1.0)
		queue_redraw()

func _init():
	custom_minimum_size=Vector2(46,46)
	size_flags_horizontal=SIZE_SHRINK_CENTER
	size_flags_vertical=SIZE_SHRINK_CENTER
	flat=true
	mouse_default_cursor_shape=CURSOR_POINTING_HAND
	for state in ["normal","hover","focus","pressed","hover_pressed","disabled"]:
		add_theme_stylebox_override(state,StyleBoxEmpty.new())

func _dot(x,y,r,color):
	draw_circle(Vector2(x,y),r,color,true,-1,true)

func _line(x,y,u,v,color,width=2.0):
	draw_line(Vector2(x,y),Vector2(u,v),color,width,true)

func _shape(coords,color):
	var points=PackedVector2Array()
	for i in range(0,coords.size(),2):
		points.append(Vector2(coords[i],coords[i+1]))
	draw_colored_polygon(points,color)

func _draw():
	var scale_factor=minf(size.x,size.y)/46.0
	draw_set_transform(size/2,0,Vector2.ONE*scale_factor)
	var fallen=ratio<=0
	var coat=Color("#bc4a60") if enemy else Color(COATS[clampi(role+1,0,7)])
	var skin=Color("#cb825d") if role in [3,6] else Color("#ffbf80")
	var hot=not disabled and (has_focus() or is_hovered())
	_dot(0,0,21,INK)
	_dot(0,0,18,coat.darkened(0.61))
	var face=Art.texture("ninja/"+Art.actor(role,enemy,variant,profile)+"_Faceset")
	if face:
		texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		Art.face_disc(self,face,Vector2.ZERO,18,Art.tint(profile))
	else:
		_shape([-12,12,-10,8,-5,6,5,6,10,8,12,12,7,16,0,17,-7,16],coat)
		_shape([-6,6,0,15,6,6],IVORY)
		_line(-6,7,0,14,INK,1.5)
		_line(6,7,0,14,INK,1.5)
		_dot(0,-1,10,INK)
		_dot(0,0,8,skin)
		_line(-5,-2,-2,-1,INK)
		_line(5,-2,2,-1,INK)
		for x in [-3,3]: _dot(x,0,1.15,INK)
		_line(-2,4,2,4,INK,1.4)
		if enemy:
			_shape([-8,0,0,2,8,0,6,6,0,10,-6,6],INK)
			_line(-3,4,0,6,GOLD,1.4)
			_line(3,4,0,6,GOLD,1.4)
			_shape([-11,-10,0,-16,11,-10,8,-5,-8,-5],IVORY)
			_line(-10,-5,10,-5,INK,3)
			_line(-8,-7,8,-7,GOLD)
			_dot(0,-11,2,coat)
			for side in [-1,1]: _line(side*7,8,side*12,10,GOLD,3)
		else:
			match role:
				-1: # Captain's tricorn and eye patch
					_line(-7,-3,7,2,INK,1.5)
					_dot(3,0,3,INK)
					_shape([-13,-10,-6,-8,0,-16,6,-8,13,-10,9,-4,-9,-4],INK)
					_line(-11,-6,11,-6,GOLD)
					_dot(0,-10,2,IVORY)
					_dot(-8,4,1.6,GOLD)
				0: # Brass goggles
					_dot(0,-7,8,coat)
					_line(-10,-6,10,-6,INK,3)
					for x in [-4,4]:
						_dot(x,-7,3.6,GOLD)
						_dot(x,-7,2.3,INK)
						_dot(x-0.5,-7.5,1,FOAM)
				1: # Topknot and sword hilt
					_dot(0,-12,4,INK)
					_line(-5,-10,5,-10,GOLD)
					_line(-9,-5,9,-5,coat,4)
					_line(8,9,15,-2,INK,4)
					_line(9,2,15,6,GOLD)
					_dot(15,-2,1.8,GOLD)
				2: # Medical cap
					_shape([-8,-12,8,-12,9,-4,-9,-4],IVORY)
					_line(0,-11,0,-5,coat)
					_line(-3,-8,3,-8,coat)
				3: # Broad brim and monocular sight
					_shape([-8,-6,-6,-13,6,-13,8,-6],coat)
					_line(-13,-5,13,-5,GOLD)
					_dot(4,0,4,INK)
					_dot(4,0,2.5,FOAM)
					_dot(4,0,1,INK)
				4: # Chef's toque and scarf
					for x in [-6,0,6]: _dot(x,-10 if x else -12,4.5,IVORY)
					_line(-8,-6,8,-6,IVORY,4)
					_line(-6,8,6,8,Color("#e85749"),3)
				5: # Carpenter's cap and pencil
					_dot(0,-7,8,coat)
					_line(-9,-5,12,-5,GOLD,3)
					_line(-9,3,-12,-6,GOLD)
					_line(-12,-6,-13,-8,IVORY)
				6: # Knotted headband and wrapped fists
					_line(-9,-5,9,-5,coat,4)
					_shape([-8,-5,-13,-10,-13,-2],coat)
					for x in [-10,10]:
						_dot(x,8,4,IVORY)
						_line(x-3,8,x+3,8,coat,1.4)
	if fallen: _dot(0,0,19,Color(0.04,0.08,0.17,0.77))
	else:
		var hp_color=Color("#ff776b") if enemy or ratio<=0.25 else FOAM
		draw_arc(Vector2.ZERO,19.3,-PI/2,TAU*ratio-PI/2,64,hp_color,2.5,true)
	if chosen or hot:
		draw_circle(Vector2.ZERO,22,GOLD if chosen else IVORY,false,1.8,true)
	if active and not fallen:
		_dot(14,-14,5,INK)
		_shape([14,-18,18,-14,14,-10,10,-14],GOLD)
