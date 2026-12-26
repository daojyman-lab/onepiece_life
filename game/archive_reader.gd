extends RefCounted
const Combat=preload("res://combat.gd")
const Relics=preload("res://relics.gd")
const Gear=preload("res://armory.gd")
const Fruit=preload("res://fruit_menu.gd")
const Gifts=preload("res://childhood.gd").GIFTS
const SIZE=6
var tabs=[]
var pages=[]
var tab=0
var page=0
var visibility=0
var category=""
var query=""
var groups={}
var catalog_open=false

func load_entry(entry,index):
	tabs=["연대기","편성 · 덱","전투"]
	for i in range(3):
		pages.append(preload("res://archive_detail.gd").lines(entry,i))
	tab=index-2

func load_catalog(entries,index):
	catalog_open=true
	tabs=["업적","카드","유물","무기","열매"]
	tab=index
	var achievements=[]
	for a in preload("res://achievements.gd").evaluate(entries):
		achievements.append("%s   ·   %s    %d / %d\n%s"%[a.category,a.title,a.current,a.target,a.hint])
	pages.append(achievements)
	var hires={}
	var outcomes={}
	var plays={}
	var found=[{},{},{},{}]
	var first=[{},{},{},{}]
	var serial=entries.size()
	for entry in entries:
		var members={}
		var dialogues=entry.get("conversations",{})
		if dialogues is Dictionary:
			for id in dialogues:
				if id is int and id in range(preload("res://crew_profiles.gd").DATA.size()) and dialogues[id] is bool:
					members[id]=true
		for id in entry.get("hires",[])+entry.get("profiles",{}).values(): members[id]=true
		for id in members:
			hires[id]=hires.get(id,0)+1
			var choice=dialogues.get(id) if dialogues is Dictionary else null
			if entry.get("win",false) and choice is bool:
				if not outcomes.has(id): outcomes[id]={}
				outcomes[id][choice]=true
		var items=entry.get("items",{})
		var cards=entry.get("plays",{}).keys()
		for pact in entry.get("pacts",[]):
			if pact in Combat.CURSES: cards.append(pact)
		for pile in entry.get("decks",[])+entry.get("reserve",[]): cards.append_array(pile)
		for key in entry.get("plays",{}): plays[key]=plays.get(key,0)+entry.plays[key]
		var inventory=[cards,entry.get("relics",[])+[entry.get("gift","")],items.get("gear",[])+items.get("bag",[]),entry.get("fruits",{}).values()+entry.get("consumed",[])]
		for i in range(4):
			var unique={}
			for key in inventory[i]: unique[key]=true
			for key in unique:
				found[i][key]=found[i].get(key,0)+1
				first[i][key]=serial
		serial-=1
	var relics=Gifts.duplicate()
	for key in Relics.CATALOG: relics[key]=Relics.CATALOG[key][0]
	var weapons=Gear.WEAPONS.duplicate()
	weapons["귀향검"]=0
	var catalogs=[Combat.CARDS,relics,weapons,Fruit.DATA]
	for i in range(4):
		var rows=[]
		var locked=[]
		var visible_groups=[]
		var hidden_groups=[]
		for key in catalogs[i]:
			if not found[i].has(key):
				var hint=["덱에 넣거나 사용하세요","시작 선물이나 항해 보상에서 획득하세요","동료를 영입하거나 무기를 발견하세요","열매를 먹고 결산하세요"][i]
				if i==0 and key in Combat.Signatures.ids:
					var owner=Combat.Signatures.ids[key]
					var directory=preload("res://crew_profiles.gd")
					var role=preload("res://voyage.gd").JOBS[directory.role(owner)]
					hint="선술집 %s 고유 카드 · 항해 레벨 %d부터"%[role,directory.level(owner)]
				elif i==0:
					var clue=preload("res://card_unlocks.gd").clue(key)
					hint=Combat.category_of(key)+" · "+(hint if clue=="" else clue)
				if i==0: hidden_groups.append(Combat.category_of(key))
				locked.append("미발견    ·    "+hint)
				continue
			if i==0: visible_groups.append(Combat.category_of(key))
			var title=key
			var effect=""
			match i:
				0:
					title+="   ·   %s   ·   사용 %d회"%[Combat.category_of(key),plays.get(key,0)]
					effect=("사용 불가" if key in Combat.CURSES else "비용 "+Combat.cost_text(key))+" · "+Combat.describe(key)
				1: effect=relics[key]
				2: effect=Gear.description(key)
				3:
					title=Fruit.DATA[key][0]
					effect=Fruit.DATA[key][1]+" · "+Fruit.DATA[key][2]
			rows.append("%s    ·    첫 발견 %d번째 인생 · 총 %d회\n%s"%[title,first[i][key],found[i][key],effect])
		tabs[i+1]+=" %d/%d"%[rows.size(),catalogs[i].size()]
		pages.append(rows+locked)
		if i==0: groups[1]=visible_groups+hidden_groups

	var profiles=preload("res://crew_profiles.gd").DATA
	var jobs=preload("res://voyage.gd").JOBS
	var known=[]
	var hidden=[]
	var visible_roles=[]
	var hidden_roles=[]
	for id in range(profiles.size()):
		var count=hires.get(id,0)
		var job=jobs[preload("res://crew_profiles.gd").role(id)]
		if count==0:
			hidden_roles.append(job)
			hidden.append("미발견    ·    항해 레벨 %d부터 선술집에서 %s 영입"%[preload("res://crew_profiles.gd").level(id),job])
			continue
		visible_roles.append(job)
		var person=profiles[id]
		known.append("%s %s    ·    %s    ·    영입 %d회    ·    후일담 %d/2\n%s"%[job,person[0],Combat.Signatures.ROWS[id][0],count,outcomes.get(id,{}).size(),person[1]])
	tabs.append("동료 %d/%d"%[known.size(),profiles.size()])
	groups[pages.size()]=visible_roles+hidden_roles
	pages.append(known+hidden)
	var adventures=preload("res://event_catalog.gd").collect(entries)
	tabs.append(adventures.title)
	pages.append(adventures.lines)
	var bosses=preload("res://boss_catalog.gd").collect(entries)
	tabs.append(bosses.title)
	pages.append(bosses.lines)
	var memories=preload("res://event_catalog.gd").memories(entries)
	tabs.append(memories.title)
	pages.append(memories.lines)
	crew_endings(hires,outcomes,jobs)

func crew_endings(hires,outcomes,jobs):
	var stories=preload("res://crew_stories.gd")
	var known=[]
	var hidden=[]
	var visible_jobs=[]
	var hidden_jobs=[]
	for id in range(stories.PERSONAL.size()):
		var job=jobs[stories.Directory.role(id)]
		var person=stories.PROFILES[id][0]
		var story=stories.PERSONAL[id]
		for first in [true,false]:
			var branch="첫 번째 선택" if first else "두 번째 선택"
			if outcomes.get(id,{}).has(first):
				visible_jobs.append(job)
				known.append("%s %s    ·    %s    ·    %s\n%s\n%s"%[job,person,story[0],branch,story[2 if first else 3],story[4 if first else 5]])
			else:
				hidden_jobs.append(job)
				var who=job+" "+person if hires.has(id) else job
				hidden.append("미발견    ·    %s    ·    %s\n동료와 대화한 항해를 완주하세요."%[who,branch])
	tabs.append("후일담 %d/%d"%[known.size(),known.size()+hidden.size()])
	groups[pages.size()]=visible_jobs+hidden_jobs
	pages.append(known+hidden)

func select(index):
	tab=index
	page=0
	visibility=0
	category=""
	query=""

func search(text:String):
	query=text
	page=0

func filter_by(mode,group):
	visibility=mode
	category=group
	page=0

func filtered():
	if not catalog_open or tab==0: return pages[tab]
	var result=[]
	var words=Array(query.to_lower().replace("\t"," ").replace("\n"," ").replace("　"," ").split(" ",false))
	for i in range(pages[tab].size()):
		var line=pages[tab][i]
		if visibility==1 and line.begins_with("미발견"): continue
		if visibility==2 and not line.begins_with("미발견"): continue
		if category!="" and groups.has(tab) and groups[tab][i]!=category: continue
		if not words.is_empty():
			var normalized=line.to_lower()
			if not words.all(func(word): return word in normalized): continue
		result.append(line)
	return result

func show(ui):
	var header=ui.row()
	for i in range(tabs.size()):
		if i==5 and tabs.size()>6: header=ui.row()
		ui.archive_button(header,tabs[i],select.bind(i),i==tab)
	if catalog_open and tab>0:
		var show_options=ui.row()
		for i in range(3):
			ui.archive_button(show_options,["모두","발견한 항목","미발견 항목"][i],filter_by.bind(i,category),visibility==i)
		if groups.has(tab):
			var filters=ui.row()
			ui.archive_button(filters,"전체",filter_by.bind(visibility,""),category=="")
			var labels=["공격","방어","기술","전술","지속","저주"] if tab==1 else preload("res://voyage.gd").JOBS
			for group in labels:
				ui.archive_button(filters,group,filter_by.bind(visibility,group),category==group)
	var field
	if catalog_open and tab>0:
		field=LineEdit.new()
		field.placeholder_text="이름 · 효과 · 발견 단서 검색    Ctrl+F"
		field.clear_button_enabled=true
		field.text=query
		field.custom_minimum_size.y=42
		field.add_theme_font_size_override("font_size",21 if ui.options.large else 17)
		ui.content.add_child(field)
	ui.caption("",22)
	var heading=ui.content.get_child(-1)
	var labels=[]
	for i in range(SIZE):
		ui.caption("",17)
		labels.append(ui.content.get_child(-1))
	var nav=ui.row()
	ui.archive_button(nav,"첫 쪽",func(): page=0)
	ui.archive_button(nav,"이전",func(): page-=1)
	ui.archive_button(nav,"기록부로",func(): ui.reader=null)
	ui.archive_button(nav,"다음",func(): page+=1)
	ui.archive_button(nav,"마지막 쪽",func(): page=maxi(0,ceili(filtered().size()/float(SIZE))-1))
	refresh(heading,labels,nav)
	if field:
		field.text_changed.connect(func(text):
			search(text)
			refresh(heading,labels,nav))

func refresh(heading,labels,nav):
	var lines=filtered()
	var count=maxi(1,ceili(lines.size()/float(SIZE)))
	heading.text="%s    ·    %d / %d"%[tabs[tab],page+1,count]
	if not query.strip_edges().is_empty(): heading.text+="    ·    검색 결과 %d개"%lines.size()
	if lines.is_empty(): lines=["기록이 없습니다." if query.strip_edges().is_empty() else "검색 결과가 없습니다."]
	for i in range(SIZE):
		var index=page*SIZE+i
		labels[i].visible=index<lines.size()
		labels[i].text=lines[index] if index<lines.size() else ""
	nav.get_child(0).disabled=page==0
	nav.get_child(1).disabled=page==0
	nav.get_child(3).disabled=page+1>=count
	nav.get_child(4).disabled=page+1>=count
