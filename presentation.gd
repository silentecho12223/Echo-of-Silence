extends RefCounted
# All positions are logical screen pixels. Art is independent of simulation.
const GOLD=Color("#d4bc86")
const PALE=Color("#dbe5e7")
const BLUE=Color("#8ad9e6")
var lab
var art={}
var health_trail=100.0
var shield_trail=100.0
var clock=0.0
var text_count=0
var text_budget=0.0
var line_clock=0.0
var note_last=""
var notice_age=0.0
var system_last=""
var system_age=0.0
var draws=0
func _init(owner):
	lab=owner
	for key in ["health","systems","nav","dialogue","notice","boss","record","shield","memory","impulse","charge","lattice","reserve","sentinel","custodian","weighmaster"]:
		var path="res://assets/presentation/"+key+".png"
		if ResourceLoader.exists(path):art[key]=load(path)
func tick(dt:float):
	clock+=dt
	health_trail=move_toward(health_trail,float(lab.player_hp),dt*(15 if health_trail>lab.player_hp else 170))
	shield_trail=move_toward(shield_trail,lab.shield_charge,dt*40)
	if note_last!=lab.note:
		note_last=lab.note;notice_age=0
	notice_age+=dt
	var e=lab.expedition
	var state=str(e.impulse)+str(e.memory)+str(e.lattice)+str(lab.resonance)+str(e.field)
	if state!=system_last:system_last=state;system_age=0
	system_age+=dt
func panel(key:String,r:Rect2,tint:Color=Color.WHITE):
	if art.has(key):lab.draw_texture_rect(art[key],r,false,tint)
	else:lab.draw_rect(r,Color("#12222b"))
func text(s:String,x:float,y:float,size:int=10,c:Color=PALE):
	lab.label(s,x,y,size,c)
func segments(x:float,y:float,w:float,n:int,ratio:float,trail:float,color:Color):
	var cell=w/n
	for i in range(n):
		var left=x+i*cell;var a=clampf(ratio*n-i,0,1);var b=clampf(trail*n-i,0,1)
		lab.box(left,y,cell-1,6,Color("#293b43"))
		if b>0:lab.box(left,y,(cell-1)*b,6,Color("#92654e"))
		if a>0:
			lab.box(left,y,(cell-1)*a,6,color)
			lab.box(left,y,(cell-1)*a,1,color.lightened(.35))
			lab.box(left,y+5,(cell-1)*a,1,color.darkened(.35))
func icon(name:String,x:float,y:float,on:bool,ready:bool=true):
	if not on:return
	var tint=Color.WHITE if ready else Color(.46,.56,.61,1)
	panel(name,Rect2(x,y,12,12),tint)
func hud():
	draws+=1
	var e=lab.expedition
	panel("health",Rect2(5,3,226,37))
	panel("systems",Rect2(235,3,176,37))
	panel("nav",Rect2(415,3,218,37))
	var hp=float(lab.player_hp)/lab.max_integrity
	var hc=GOLD if hp>.25 else Color("#f0a17d").lerp(Color("#be6359"),.5+.5*sin(clock*8))
	text("INTEGRITY",15,15,9,GOLD)
	text("%03d / %03d"%[lab.player_hp,lab.max_integrity],144,16,11,PALE)
	segments(15,20,205,20,hp,health_trail/lab.max_integrity,hc)
	text("SUIT VITALS",15,35,7,Color("#8ba0a8"))
	if lab.max_integrity>100:text("CORE +%d"%(lab.max_integrity-100),161,35,8,GOLD)
	icon("shield",244,10,true,not lab.shield_exhausted)
	text("FIELD",261,16,9,BLUE)
	text("%03d"%int(lab.shield_charge),369,16,10)
	segments(246,21,154,16,lab.shield_charge/100,shield_trail/100,BLUE)
	var x=246.0
	for pair in [["impulse",e.impulse,e.impulse_ready],["charge",e.memory,lab.shield_charge>=18],["lattice",e.lattice,true],["reserve",e.field,e.field_ready],["memory",e.vessel,true]]:
		icon(pair[0],x,29,pair[1],pair[2])
		if pair[1]:x+=17
	if e.memory and e.charge_time>0:lab.box(320,31,80*clampf(e.charge_time/.55,0,1),3,GOLD)
	text("AURELION   /   "+("DEPTHS" if e.is_depth() else "SURFACE"),426,14,9,GOLD)
	var zone:String=e.name_for(e.room) if e.is_depth() else ("THE SILENT NAVE" if lab.actor.position.x>2940 else "THE FALLEN SHORE")
	text(zone,426,26,11,PALE)
	var cells=ceili(e.width()/160.0) if e.is_depth() else 14
	var ix=clampi(int(lab.actor.position.x/(160 if e.is_depth() else 320)),0,cells-1)
	var cw=minf(9,198.0/cells)
	for n in range(cells):
		var found=false
		if e.is_depth():
			for j in range(3):
				if e.visited_cells.has(e.room+":"+str(n)+":"+str(j)):found=true
		else:found=e.visited_shore.has(str(n))
		lab.box(426+n*cw,31,cw-1,4,GOLD if n==ix else (Color("#638b95") if found else Color("#283942")))
	if lab.note_time>0:
		var a=smoothstep(0,.22,notice_age)*smoothstep(0,.35,lab.note_time)
		var y=316+8*(1-a)
		panel("notice",Rect2(105,y,430,31),Color(1,1,1,a))
		var lines=text_wrap(lab.note,410,10)
		for i in range(mini(lines.size(),2)):text(lines[i],115,y+13+i*11,10,Color(GOLD,a))
func text_wrap(s:String,width:float,size:int)->Array[String]:
	var lines:Array[String]=[]
	var line=""
	for word in s.split(" "):
		var trial=line+(" " if line!="" else "")+word
		if line!="" and ThemeDB.fallback_font.get_string_size(trial,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width:
			lines.append(line);line=word
		else:line=trial
	if line!="":lines.append(line)
	return lines
func reset_text():
	text_count=0;text_budget=0;line_clock=0
func reveal(s:String,dt:float):
	line_clock+=dt;text_budget+=dt
	while text_count<s.length():
		var ch=s[text_count]
		var cost=.022 if ch!=" " else .012
		if text_count>0:
			var prev=s[text_count-1]
			if prev in [".","?","!"]:cost+=.19
			elif prev in [",",";",":"]:cost+=.07
		if text_budget<cost:break
		text_budget-=cost;text_count+=1
		if text_count%4==0 and ch!=" ":lab.sfx("text_tick",-24,.94 if text_count%8==0 else 1.06)
func dialogue(speaker:String,sentence:String,index:int,total:int):
	var a=smoothstep(0,.17,line_clock)
	var y=269+7*(1-a)
	lab.draw_rect(Rect2(0,0,640,37),Color("#080f19"))
	panel("dialogue",Rect2(12,y,616,88),Color(1,1,1,a))
	var key="sentinel" if speaker=="SENTINEL" else ("weighmaster" if speaker=="WEIGHMASTER" else ("memory" if speaker=="DISTANT SIGNAL" else "custodian"))
	panel(key,Rect2(23,y+12,62,62),Color(1,1,1,a))
	text(speaker,98,y+18,11,Color(GOLD,a))
	var lines=text_wrap(sentence,510,13)
	var remaining=text_count
	for i in range(lines.size()):
		var l=lines[i];var shown=clampi(remaining,0,l.length())
		text(l.substr(0,shown),98,y+37+i*16,13,Color(PALE,a))
		remaining-=l.length()+1
	for i in range(total):
		lab.box(99+i*5,y+75,3,3,Color(GOLD,a) if i<=index else Color("#364a54"))
	var hint="ENTER / START  ·  CONTINUE" if text_count>=sentence.length() else "ENTER / START  ·  REVEAL"
	text(hint,440,y+77,9,Color(GOLD,a))
func boss_bar(hp:int,maxhp:int,state:String):
	panel("boss",Rect2(175,43,290,26))
	text("THE WEIGHMASTER",185,54,10,GOLD)
	text(state,365,54,8,BLUE)
	segments(185,59,270,24,float(hp)/maxhp,float(hp)/maxhp,GOLD)
var acquisition={}
var acquire_clock=0.0
func acquire(name:String,desc:String,control:String,icon_name:String):
	if lab.testing:return
	acquisition={"name":name,"desc":desc,"control":control,"icon":icon_name}
	acquire_clock=0.0
	lab.sfx("anchor",-7,.72)
func acquisition_tick(dt:float):
	acquire_clock+=dt
	if acquire_clock>.38 and (Input.is_action_just_pressed("begin") or Input.is_action_just_pressed("interact")):acquisition={}
func draw_acquisition():
	if acquisition.is_empty():return
	var a=smoothstep(0,.28,acquire_clock)
	lab.draw_rect(Rect2(0,0,640,360),Color(.015,.03,.05,.82*a))
	var y=103+8*(1-a)
	panel("record",Rect2(76,y,488,162),Color(1,1,1,a))
	panel(acquisition.icon,Rect2(299,y+14,42,42),Color(1,1,1,a))
	var font=ThemeDB.fallback_font
	var title:String=acquisition.name
	text(title,320-font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x*.5,y+80,22,Color(GOLD,a))
	for i in range(text_wrap(acquisition.desc,430,12).size()):
		var line=text_wrap(acquisition.desc,430,12)[i]
		text(line,320-font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x*.5,y+102+i*14,12,Color(PALE,a))
	text(acquisition.control,104,y+137,10,Color(BLUE,a))
	text("ENTER / START  CONTINUE",399,y+148,9,Color(GOLD,a))
func pause_panel():
	var e=lab.expedition
	lab.draw_rect(Rect2(0,0,640,360),Color(.01,.018,.025,.92))
	panel("record",Rect2(20,19,600,321))
	text("SENTINEL  /  FIELD STATUS",38,43,17,GOLD)
	text("PAUSED   ·   ESC / START TO RESUME",391,42,10,BLUE)
	panel("sentinel",Rect2(38,58,76,76))
	text("INTEGRITY",128,72,10,GOLD)
	text("%d / %d"%[lab.player_hp,lab.max_integrity],128,92,16,PALE)
	segments(128,101,185,20,float(lab.player_hp)/lab.max_integrity,float(lab.player_hp)/lab.max_integrity,GOLD)
	text("FIELD",128,122,10,BLUE)
	segments(168,116,145,16,lab.shield_charge/100,lab.shield_charge/100,BLUE)
	text("SYSTEMS FITTED",38,154,11,GOLD)
	var entries=[
		["shield","Resonance",lab.resonance,"Return stronger pulses"],
		["shield","Field harmonics",lab.shore_cache,"Reduced active field drain"],
		["impulse","Impulse",e.impulse,"Second jump in midair"],
		["charge","Memory core",e.memory,"Charged cannon / integrity +20"],
		["lattice","Lattice",e.lattice,"Reduced reflection cost"],
		["reserve","Drift",e.field,"Directional field burst"],
		["memory","Vessel",e.vessel,"Integrity capacity +20"]]
	for i in range(entries.size()):
		var d=entries[i];var y=166+i*19
		panel(d[0],Rect2(39,y,14,14),Color.WHITE if d[2] else Color(.31,.39,.45,1))
		text(d[1] if d[2] else "— — —",60,y+10,11,PALE if d[2] else Color("#5a6870"))
		if d[2]:text(d[3],158,y+10,9,Color("#a0b1b8"))
	text("EXPEDITION",352,73,11,GOLD)
	var objective="Follow the signal through the ruined nave."
	if lab.resonance:objective="Find the source beneath the stone."
	if e.impulse:objective="Return to the upper passage in the cistern."
	if e.memory:objective="Investigate the pressure fault below the archive."
	if e.weigh_defeated:objective="The restored passages lead to the lower houses."
	if e.signal_found:objective="A signal remains beyond the valley."
	for i in range(text_wrap(objective,244,12).size()):text(text_wrap(objective,244,12)[i],352,94+i*15,12)
	text("ROOMS  %d / %d"%[e.discovered.size(),e.ROOMS.size()+1],352,137,11,BLUE)
	text("RECORDS  %d / %d"%[e.lore.size(),e.LORE.size()],352,154,11,BLUE)
	text("LAST ANCHOR",352,180,10,GOLD)
	text(e.name_for(e.checkpoint.room),352,197,11)
	text("CONTROLS",352,223,10,GOLD)
	for i in range(5):
		text(["A / D   ·   D-PAD  MOVE","SPACE / A  JUMP   ·   X / X FIRE","C / B  SHIELD   ·   Q / LB CHARGE","V / R3  DRIFT   ·   E / Y INTERACT","TAB / SELECT  CHART"][i],352,239+i*15,9)
	text("ECHOES OF SILENCE   /   EXPEDITION 0.0.18",38,324,9,Color("#82949b"))
