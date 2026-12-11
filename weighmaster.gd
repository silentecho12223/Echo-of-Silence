extends RefCounted
# The Weighmaster holds the plant's pressure in its own shell.
# It cannot be overcome by blind fire: return a pulse, then exploit the aperture.
const CORE=Vector2(830,232)
const GOLD=Color("#e1ba75")
const BLUE=Color("#84d4df")
var lab

var art:Texture2D
var motion:Texture2D
var hp=18
var state="dormant"
var clock=0.0
var attack_count=0
var returned=0
var blocked=0
var flash=0.0
var waves=[]
var opening_count=0
var wave_count=0
var charged_hits=0
var seen_intro=false
var defeated=false
var completion_clock=0.0
func _init(owner,e):
	lab=owner
	if ResourceLoader.exists("res://assets/expedition/weighmaster.png"):art=load("res://assets/expedition/weighmaster.png")
	if ResourceLoader.exists("res://assets/expedition/weighmaster_motion.png"):motion=load("res://assets/expedition/weighmaster_motion.png")
func reset(complete:bool):
	hp=0 if complete else 18;defeated=complete;state="quiet" if complete else "dormant";clock=0;attack_count=0;returned=0;blocked=0;waves.clear();seen_intro=complete;opening_count=0;wave_count=0;charged_hits=0;completion_clock=0
func active()->bool:return seen_intro and not defeated
func update(dt:float):
	clock+=dt;flash=maxf(0,flash-dt)
	if defeated:
		completion_clock+=dt
		return
	if not seen_intro:
		if lab.actor.position.x>400:
			seen_intro=true;state="guard";clock=0;lab._begin_dialogue("weigh_intro")
		return
	if lab.actor.position.x<345:
		lab.actor.position.x=345;lab.actor.velocity.x=maxf(0,lab.actor.velocity.x)
	if lab.actor.position.x>735:
		lab.actor.position.x=735;lab.actor.velocity.x=minf(0,lab.actor.velocity.x)
	if state=="guard" and clock>1.0:
		state="warning";clock=0;lab.sfx("custodian_charge",-7,.65)
	elif state=="warning" and clock>.72:
		state="pulse";clock=0;attack_count+=1
		var dir=(lab.actor.position+Vector2(0,-32)-CORE).normalized()
		lab.shots.append({"p":CORE,"v":dir*235,"life":3.3,"hostile":true,"weigh":true,"age":0.0,"travel":0.0})
		lab.sfx("charge_release",-8,.76)
	elif state=="pulse" and clock>3.0:
		state="sweep" if hp<=9 else "guard";clock=0
	elif state=="exposed" and clock>2.35:
		state="sweep" if hp<=9 else "guard";clock=0
	elif state=="sweep" and clock>.82:
		state="wave";clock=0;wave_count+=1
		waves.append({"x":CORE.x,"age":0.0});lab.sfx("land_heavy",-3,.62);lab.shake=4
	elif state=="wave" and clock>2.9:
		state="guard";clock=0
	for i in range(waves.size()-1,-1,-1):
		var w=waves[i];w.x-=245*dt;w.age+=dt
		if absf(w.x-lab.actor.position.x)<20 and lab.actor.position.y>278:lab._hurt(18)
		if w.x<330:waves.remove_at(i)
	if lab.actor.position.distance_to(CORE+Vector2(0,44))<70:lab._hurt(16)
func hit(s:Dictionary)->bool:
	if defeated or not seen_intro:return false
	if s.p.distance_to(CORE)>48:return false
	if s.get("weigh",false) and s.get("reflected",false):
		returned+=1;opening_count+=1;hp=maxi(1,hp-1);state="exposed";clock=0;flash=.25
		lab._burst(CORE,GOLD,35,110);lab.sfx("impact",-5,.62)
		lab.expedition.notice("The aperture is open. Release the stored charge.")
		return true
	if state=="exposed":
		if s.get("charged",false):charged_hits+=1
		hp=maxi(0,hp-(3 if s.get("charged",false) else 1));flash=.18
		lab._burst(s.p,GOLD,12,85);lab.sfx("impact",-8,.8)
		if hp==0:
			defeated=true;state="quiet";clock=0;waves.clear();lab.expedition.weigh_defeated=true
			lab.shots.clear();lab._begin_dialogue("weigh_outro")
		return true
	blocked+=1;lab._burst(s.p,BLUE,6,50)
	if blocked==1:lab.expedition.notice("Its shell absorbs the cannon. Watch the reactor.")
	return true
func draw(cx:float):
	var p=CORE-Vector2(cx,0)
	if not defeated:
		var breath=sin(clock*4)*1.2 if state!="exposed" else -2.0
		var tint=Color(1.4,1.28,1.05) if flash>0 else Color.WHITE
		if motion:
			var row=0;var f=int(lab.time*7)%8
			match state:
				"warning":row=1;f=clampi(int(clock/.72*8),0,7)
				"pulse":row=1;f=7
				"exposed":row=2;f=int(clock*12)%8
				"sweep":row=3;f=clampi(int(clock/.82*8),0,7)
				"wave":row=3;f=clampi(7-int(clock*8),0,7)
			lab.draw_texture_rect_region(motion,Rect2(p-Vector2(112,64),Vector2(224,142)),Rect2(f*448,row*284,448,284),tint)
		elif art:
			lab.draw_texture_rect(art,Rect2(p-Vector2(112,64+breath),Vector2(224,142)),false,tint)
		else:
			lab.draw_rect(Rect2(p-Vector2(85,100),Vector2(170,140)),Color("#34474a"))
		if state=="warning" or state=="exposed":
			var strength=clampf(clock/.72,0,1) if state=="warning" else .85
			lab._glow(p,35+40*strength,.65)
			lab.draw_arc(p,17+sin(lab.time*13)*3,0,TAU,30,Color(GOLD,.7),2,false)
		if state=="sweep":
			for j in range(9):
				var xx=p.x-28-j*8
				lab.box(xx,301,4,2,Color(GOLD,.45+.4*sin(clock*14-j*.4)))
		if active():
			var barrier=Vector2(345-cx,310)
			for j in range(20):lab.box(barrier.x+sin(j*1.7+lab.time*8)*2,barrier.y-j*10,2,8,Color(.45,.78,.82,.45))
	else:
		if art:lab.draw_texture_rect(art,Rect2(p-Vector2(112,64),Vector2(224,142)),false,Color(.46,.51,.53,.9))
	for w in waves:
		var x=w.x-cx
		lab._glow(Vector2(x,302),25,.65)
		for j in range(8):
			var yy=310-j*4;var xx=x+sin(j*.6+w.age*7)*9
			lab.box(xx,yy,7-j*.5,3,GOLD)
