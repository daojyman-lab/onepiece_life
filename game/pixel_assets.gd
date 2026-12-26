extends RefCounted
const PARTY=["Samurai","Woman","SamuraiBlue","Shaman","Hunter","Monk","OldMan","FighterRed"]
const FOES=["Vampire","RedGladiator","KnightGold","NinjaDark","NinjaRed"]
const ROSTER=[
	["Woman","Princess","NinjaBlue","Eskimo","NinjaYellow","Inspector","NinjaEskimo","Boy"],
	["SamuraiBlue","SamuraiRed","Knight","NinjaGray","NinjaGreen","NinjaMasked","GladiatorBlue","RedNinja3"],
	["Shaman","ShamanLion","NinjaMageBlack","NinjaMageOrange","Spirit","SorcererOrange","SorcererBlack"],
	["Hunter","CamouflageGreen","CamouflageRed","NinjaBomb","NinjaBlue2","NinjaRed2","MaskRacoon"],
	["Monk","Monk2","Villager","Villager2","Villager3","Sultan","Sultan2"],
	["OldMan","OldMan2","OldMan3","Villager4","Villager5","Villager6","Master"],
	["FighterRed","FighterWhite","MonkeyBoxerRed","MonkeyBoxerBlue","LionBoy","Caveman","Cavegirl"]
]
const TOOLS=["Golden Sword","Map","Iron Sword","Red Potion","Bow","Knife","Hammer","Iron Shield"]
const Profiles=preload("res://crew_profiles.gd")
static var cache={}

static func recruit(id:int) -> String:
	var job=Profiles.role(id)
	var index=Profiles.pool(job,13).find(id)
	return ROSTER[job][index%ROSTER[job].size()]

static func tint(id:int) -> Color:
	if id<0: return Color.WHITE
	var job=Profiles.role(id)
	return Color.WHITE if Profiles.pool(job,13).find(id)<ROSTER[job].size() else Color("#c2e3ff")


static func texture(key:String) -> Texture2D:
	if cache.has(key): return cache[key]
	var path="res://art/"+key+".png"
	var result:Texture2D
	if ResourceLoader.exists(path) and FileAccess.file_exists(path+".import"):
		result=load(path)
	elif FileAccess.file_exists(path):
		var image=Image.load_from_file(path)
		if image and not image.is_empty(): result=ImageTexture.create_from_image(image)
	cache[key]=result
	return result

static func actor(role:int,enemy:bool,variant:int,profile:int=-1) -> String:
	if profile>=0 and not enemy: return recruit(profile)
	return FOES[posmod(variant,FOES.size())] if enemy else PARTY[clampi(role+1,0,7)]

static func prop(c,source:Rect2,dest:Rect2,plant=false):
	var sheet=texture("terrain/TX "+("Plant" if plant else "Props")+" with Shadow")
	if sheet: c.draw_texture_rect_region(sheet,dest,source)

static func face_disc(canvas,face:Texture2D,center:Vector2,radius:float,color:Color):
	var points=PackedVector2Array()
	var uv=PackedVector2Array()
	for i in range(48):
		var direction=Vector2.from_angle(i*TAU/48.0)
		points.append(center+direction*radius)
		uv.append(Vector2.ONE*0.5+direction*0.5)
	canvas.draw_colored_polygon(points,color,uv,face)
