@tool
extends Node2D

const GameArt = preload("res://assets/art.gd")
@export var art: GameArt = GameArt.new()
@export var map_photo: Texture2D = preload("res://deep_field.jpg")
@export_group("Planet Siege")
@export var cannon_center := Vector2(245,139)
@export_range(0.4,5.0,0.05) var fire_interval := 1.05
@export_range(40,400,5) var plasma_speed := 154.0
@export_group("Solar Transit")
@export var sun_center := Vector2(240,139)
@export var orbit_axes := Vector2(122,67)
@export_range(1.0,12.0,0.1) var orbit_period := 3.6
@export_range(-180,180,1) var orbit_start := -125.0
@export_group("Gameplay")
@export var gravity_strength := Vector4(0.8,1.4,2.2,3.0)
@export_range(50,500) var thrust := 230.0
@export_range(1,40) var fuel_rate := 14.0

const SIEGE = 16
const TRANSIT = 17
const SHOWER = 18
const PASSAGE = 19
const METEOR = preload("res://assets/meteor.gd")
var plasma: Array[Laser] = []
var countdown := 0.0
var aim := Vector2.LEFT
var orbit_pos: Vector2
var depth: float

func ship_texture(i:int) -> Texture2D:
	return [art.pioneer,art.ember,art.manta,art.phantom][i]

func icon(tex:Texture2D, center:Vector2, size:Vector2, tint:=Color.WHITE):
	draw_texture_rect(tex,Rect2(center-size*0.5,size),false,tint)

func update_orbit():
	var angle = deg_to_rad(orbit_start)+elapsed*TAU/orbit_period
	orbit_pos = sun_center+Vector2.from_angle(angle)*orbit_axes
	depth = sin(angle)

func planet_attack(dt):
	countdown -= dt
	if countdown>0.22:
		aim = cannon_center.direction_to(pos)
	if countdown<=0:
		plasma.append(Laser.new(cannon_center+aim*28,aim))
		countdown += fire_interval
		play_effect(art.plasma_sound)
	for i in range(plasma.size()-1,-1,-1):
		var shot = plasma[i]
		shot.tip += shot.direction*plasma_speed*dt
		if not flight_area.grow(6).has_point(shot.tip):
			plasma.remove_at(i)

func draw_siege():
	glow(cannon_center,40,RED)
	icon(art.planet,cannon_center,Vector2(47,47))
	world_transform(cannon_center,aim.angle())
	icon(art.turret,Vector2(21,0),Vector2(15,11))
	world_transform(Vector2.ZERO)
	if phase=="flight" and countdown<=0.4:
		var muzzle = cannon_center+aim*28
		glow(muzzle,14,GOLD)
		ring(muzzle,4+countdown*20,GOLD)
	for shot in plasma:
		glow(shot.tip,10,RED)
		icon(art.plasma,shot.tip,Vector2(9,9))

func draw_transit():
	for i in 64:
		var point = sun_center+Vector2.from_angle(i*TAU/64)*orbit_axes
		box(point.x,point.y,2,2,Color(CYAN,0.45))
	glow(sun_center,44,GOLD)
	icon(art.sun,sun_center,Vector2(39,39))
	var radius = 11.0+7.0*depth
	if depth>-0.38:
		ring(orbit_pos,radius+4,RED if depth>=0 else GOLD)
	icon(art.ocean,orbit_pos,Vector2.ONE*(radius*2+1),Color(WHITE,0.6+depth*0.4))


# Allow room for the arrival ring and the spinning exit arms at both edges.
const EDGE_PADDING = 40
# Measured to the solid entry rim and the outermost rotating exit pixels.
const ENTRY_RADIUS_X = 10
const EXIT_RADIUS_X = 31
const ENTRY_OFFSET = Vector2(18,0)
const START = Vector2(EDGE_PADDING+ENTRY_RADIUS_X+ENTRY_OFFSET.x,148)
const EXIT_X = 480-EDGE_PADDING-EXIT_RADIUS_X
const STEP = 1.0/120
const CYAN = Color("56faff")
const GOLD = Color("ffda51")
const RED = Color("ff486b")
const WHITE = Color("effaff")
const INK = Color("090b24")
const COLORS = [Color("ab67ff"),Color("ff356d"),Color("ff5729"),Color("ff32bf")]

# Exit, wells (x,y,tier), rock lanes (top x, bottom x, signed vertical speed, delay)
const MAPS = [
 ["FIRST SLINGSHOT",Vector2(EXIT_X,83),[[246,148,0]],[]],
 ["GRAVITY WELLS",Vector2(EXIT_X,182),[[224,97,1]],[[345,285,126,0]]],
 ["TWIN HORIZONS",Vector2(EXIT_X,110),[[206,173,0],[326,72,1]],[[175,85,-112,0]]],
 ["ALIEN CORRIDOR",Vector2(EXIT_X,78),[[211,92,0],[320,184,1]],[]],
 ["ASTEROID BELT",Vector2(EXIT_X,170),[[242,93,2]],[[180,105,-130,0],[339,307,139,0.55],[180,105,130,2.8]]],
 ["ECLIPSE PASS",Vector2(EXIT_X,133),[[207,78,1],[320,194,2]],[[106,150,125,0],[106,150,-125,2.8]]],
 ["RIFT RUN",Vector2(EXIT_X,185),[[189,191,0],[316,88,2]],[[54,125,-127,0]]],
 ["TRIPLE ORBIT",Vector2(EXIT_X,124),[[176,94,0],[244,179,1],[318,76,0]],[[65,129,-128,0]]],
 ["PLASMA STORM",Vector2(EXIT_X,70),[[217,165,2],[320,96,1]],[[169,90,130,0],[169,90,-130,2.8]]],
 ["SINGULARITY FINALE",Vector2(EXIT_X,88),[[244,156,3],[325,62,0]],[[195,109,137,0]]],
 ["ORBITAL SLALOM",Vector2(EXIT_X,83),[[194,62,0]],[[306,321,120,0]]],
 ["SWITCHEROO",Vector2(EXIT_X,174),[],[]],
 ["COMET CROSSING",Vector2(EXIT_X,100),[],[]],
 ["SALVAGE YARD",Vector2(EXIT_X,168),[],[]],
 ["MAGNETIC TIDE",Vector2(EXIT_X,105),[],[]],
 ["MIRROR DRIFT",Vector2(EXIT_X,117),[],[]],
 ["PLANET SIEGE",Vector2(EXIT_X,96),[],[]],
 ["SOLAR TRANSIT",Vector2(EXIT_X,176),[],[]],
 ["METEOR SHOWER",Vector2(EXIT_X,91),[[249,182,1]],[
  [245,125,156,0],[325,205,156,0.32],[405,285,156,0.64],
  [205,85,178,2.65],[285,165,178,2.97],[365,245,178,3.29],[445,325,178,3.61]
 ]],
 ["ASTEROID PASSAGE",Vector2(EXIT_X,124),[],[]]
]
# Keep the inner edges continuous so the ship must follow both bends.
const PASSAGE_ROCKS = [
 Vector2(125,55),Vector2(166,43),Vector2(207,64),Vector2(242,96),
 Vector2(281,122),Vector2(322,125),Vector2(361,103),
 Vector2(240,48),Vector2(278,77),Vector2(317,82),Vector2(358,58),
 Vector2(122,170),Vector2(163,145),Vector2(204,164),Vector2(240,198),
 Vector2(279,224),Vector2(322,227),Vector2(361,204),
 Vector2(126,214),Vector2(167,190),Vector2(203,211),Vector2(241,242)
]
const SLALOM_ROCKS = [Vector2(154,164),Vector2(255,109),Vector2(365,168)]
const TRICK = 11
const COMETS = 12
const SALVAGE = 13
const MAGNETS = 14
const MIRROR = 15
const MINES = [Vector2(196,103),Vector2(330,181)]
const ICE = [Vector2(145,191),Vector2(253,118),Vector2(368,81)]
const CROSSINGS = [Vector2(190,0),Vector2(337,1.1)]
const RIFT_IN = Vector2(173,148)
const RIFT_OUT = Vector2(255,182)
const REAL_EXIT = Vector2(EXIT_X,78)
var rift_locked = false
var switched = false
var exit_point: Vector2
var boulders = []
var level = 0
var attempts = 0
var retries = 0
var pos: Vector2
const TURN_RATE = 2.5*PI
var heading = Vector2.RIGHT
var firing = false
var vel: Vector2
var phase = "idle"
var fuel = 100.0
var clock_time = 0.0
var elapsed = 0.0
var skip_arrival = false
var delay = 0.0
var sound = true
const STICK_TRAVEL = 23.0
const STICK_THRESHOLDS = [9.0,5.0,2.0]
var stick_owner = null
var stick_offset = Vector2.ZERO
var wells = []
const OPEN_TIME = 0.65
const CLOSE_TIME = 0.19
var portal_rng = RandomNumberGenerator.new()
var portal_pos = Vector2.ZERO
var portal_age = -1.0
var hunter = Vector2.ZERO
var hunting = false
const GAME_SCALE = 0.75
const FIELD = Vector2(480,270)
const SETTINGS_SIZE = Vector2(236,171)
const LAYOUT_BUTTON = Rect2(10,134,216,29)
const DEFAULT_CONTROLS = [Vector2(0,1),Vector2(1,1)]
const EDIT_ACTIONS = ["CANCEL","RESET","SAVE"]
var control_positions = DEFAULT_CONTROLS.duplicate()
var pending_positions = DEFAULT_CONTROLS.duplicate()
var editing_controls = false
var drag_id = null
var drag_index = 0
var grab_offset = Vector2.ZERO
const SOUND_ROW = Rect2(2,31,232,32)
const STICK_ROW = Rect2(2,63,232,32)
const GUIDE_BUTTON = Rect2(10,99,216,29)
const VALUE_X = 179
const SENSITIVITY_NAMES = ["LOW","NORMAL","HIGH"]
var sensitivity = 1
var guide_open = false
var shop_open = false
const PAINTS = [Color.WHITE,Color("ff8378"),Color("65ffac"),Color("c79aff"),Color("ffdb6a")]
const SHOP_ROWS = ["PAINT","FUEL","LASER","SHIP DESIGN"]
const SHOP_OPTIONS = [
	["ORIGINAL","CORAL","MINT","LILAC","GOLD"],
	["STANDARD","ECO","ULTRA"],
	["SINGLE","TWIN","SPREAD"]
]
const SHOP_KEYS = ["paint","engine","cannon"]
const BURN_FACTORS = [1.0,0.8,0.6]
const EQUIP_BUTTON = Rect2(224,196,152,34)
var loadout = [0,0,0]
var selection = [0,0,0]
var shop_row = 0
var hull = 0
var preview = 0
var settings_open = false:
	set(value):
		settings_open = value
		guide_open = false
		shop_open = false
		if is_inside_tree() and not Engine.is_editor_hint():
			get_tree().auto_accept_quit = not value
var settings_row = 0
const SAVE_PATH = "user://sectors.cfg"
var unlocked = 0
const GALAXIES = ["LYRA","VELA","AURORA","NOVA","SOL"]
const STAGES = 4
const JUMP_TIME = 1.85
const FORMATION_TIME = 3.4
var formation_time = FORMATION_TIME

func forming():
	return phase=="map" and formation_time<FORMATION_TIME

func draw_formation(size:Vector2):
	var center = size*0.5
	var t = formation_time
	var expand = 1.0-pow(1.0-clampf(t/0.83,0,1),3)
	var swirl = smoothstep(0.38,1.88,t)
	var release = smoothstep(2.02,FORMATION_TIME,t)
	var radius = minf(size.x,size.y)*0.42
	var fade = 1.0-release
	draw_rect(Rect2(Vector2.ZERO,size),Color(INK,0.97*fade))
	var tilt = Transform2D(-0.28,center).scaled_local(Vector2(1,1-0.42*swirl))
	draw_set_transform_matrix(tilt)
	# A deterministic star field keeps the intro independent of gameplay randomness.
	for i in 1340:
		var r = sqrt(fmod(i*0.41421356,1.0))
		var scatter = fmod(i*2.399963,TAU)-PI
		var angle = i%3*TAU/3+4.8*r+scatter*lerpf(1.0,0.09 if i%6 else 0.52,swirl)+t*0.62
		var distance = radius*r*expand*(1.28-0.28*swirl)
		var at = Vector2.from_angle(angle)*distance
		var tint = GOLD.lerp(Color("89c5ff"),r) if i%3 else WHITE
		var spark = 1.0+0.33*sin(i*2.1+t*5)
		draw_circle(at,spark,Color(tint,fade*(0.94-0.44*r)))
	draw_set_transform(Vector2.ZERO)
	var flash = 1.0-smoothstep(0.05,0.88,t)
	glow(center,radius*(0.43+flash),Color(GOLD,fade))
	draw_circle(center,(6+flash*15)*fade,WHITE)
	if t<2.45:
		label("TAP TO SKIP",center.x,size.y-18,Color(WHITE,0.7),true)


# Normalized positions shared by the route, galaxy sprites and touch targets.
const CORES = [
	Vector2(0.084,0.481), Vector2(0.123,0.214), Vector2(0.282,0.285), Vector2(0.403,0.472),
	Vector2(0.472,0.342), Vector2(0.502,0.571), Vector2(0.368,0.735), Vector2(0.185,0.918),
	Vector2(0.472,0.884), Vector2(0.576,0.473), Vector2(0.648,0.116), Vector2(0.771,0.264),
	Vector2(0.734,0.654), Vector2(0.862,0.386), Vector2(0.952,0.551), Vector2(0.803,0.886),
	Vector2(0.627,0.892), Vector2(0.643,0.62), Vector2(0.525,0.18), Vector2(0.309,0.105)
]
const CORE_COLORS = [Color("8bdcff"),Color("ffb452"),Color("acacff"),Color("ffdfa1")]

var deep_field: Texture2D
var load_fraction = 0.0
var map_from = 0
var map_time = 0.0
var fire_center: Vector2
var fire_radius: float
var exit_button: Rect2
var flight_area = Rect2(Vector2.ZERO,FIELD)
const BOLT_SPEED = 620.0
const BOLT_LENGTH = 12.0
class Laser:
	var tip: Vector2
	var direction: Vector2

	func _init(origin:Vector2, aim:Vector2):
		tip = origin
		direction = aim

var lasers: Array[Laser] = []
var fire_inputs = {}
var shots_left = 0
var shot_delay = 0.0
var recharge = 0.0
var particles = []
var popup = ""
var popup_at: Vector2
var popup_time = 0.0
var mobile = OS.has_feature("mobile") or DisplayServer.is_touchscreen_available() or "--touch" in OS.get_cmdline_user_args()
var pad: Vector2
var margin: Vector2

func _ready():
	if Engine.is_editor_hint():
		set_physics_process(false)
		set_process_input(false)
		mobile = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	portal_rng.randomize()
	var loading = OS.has_feature("android") and not Engine.is_editor_hint()
	if loading:
		phase = "loading"
		set_physics_process(false)
		set_process_input(false)
		queue_redraw()
		await RenderingServer.frame_post_draw
	seed(792)
	deep_field = map_photo
	if loading:
		load_fraction = 1.0
		queue_redraw()
		await RenderingServer.frame_post_draw
		set_physics_process(true)
		set_process_input(true)
	load_progress()
	show_map(level)
	if not Engine.is_editor_hint():
		formation_time = 0.0
	layout()

func layout():
	var window = get_window()
	var required = Vector2i(FIELD)
	if not Engine.is_editor_hint() and window.content_scale_size!=required:
		window.content_scale_size = required
	var spare = (get_viewport_rect().size-Vector2(required)).max(Vector2.ZERO)
	margin = (spare/2).floor()
	if phase=="map" and not editing_controls:
		margin = Vector2.ZERO
	position = margin
	# Keep sector coordinates centered and open the extra width to flight.
	var screen = Rect2(-margin,get_viewport_rect().size)
	# Expand world coordinates around the sector center so physics and art scale together.
	var world_size = screen.size/GAME_SCALE
	var bounds = Rect2(screen.get_center()-world_size/2,world_size)
	if flight_area!=bounds:
		var extra_width = bounds.end.x-flight_area.end.x
		flight_area = bounds
		if phase=="idle":
			pos = start_position()
		if phase!="map":
			exit_point.x += extra_width
	var controls = pending_positions if editing_controls else control_positions
	pad = control_point(controls[0])
	fire_center = control_point(controls[1]) if mobile or editing_controls else Vector2(364,screen.end.y-19)
	fire_radius = 31 if mobile or editing_controls else 16
	exit_button = Rect2(screen.position+Vector2(8,8),Vector2(17,17))

func control_bounds() -> Rect2:
	return Rect2(56-margin.x,86,368+margin.x*2,get_viewport_rect().size.y-margin.y-126)

func control_point(anchor:Vector2) -> Vector2:
	var bounds = control_bounds()
	return (bounds.position+anchor*bounds.size).round()

func edit_button(i:int) -> Rect2:
	return Rect2(114+i*86,15,80,33)

func edit_layout():
	pending_positions = control_positions.duplicate()
	editing_controls = true
	layout()

func finish_layout(apply:bool):
	if apply:
		control_positions = pending_positions.duplicate()
		save_progress()
	drag_id = null
	editing_controls = false
	layout()

func layout_press(point:Vector2,id:int):
	if drag_id!=null:
		return
	for i in EDIT_ACTIONS.size():
		if edit_button(i).has_point(point):
			if i==1:
				pending_positions = DEFAULT_CONTROLS.duplicate()
				layout()
			else:
				finish_layout(i==2)
			return
	for i in 2:
		var center = control_point(pending_positions[i])
		if point.distance_to(center)<=42:
			drag_id = id
			drag_index = i
			grab_offset = center-point
			return

func move_control(point:Vector2):
	var bounds = control_bounds()
	var anchor = ((point+grab_offset-bounds.position)/bounds.size).clamp(Vector2.ZERO,Vector2.ONE)
	var center = control_point(anchor)
	if center.distance_to(control_point(pending_positions[1-drag_index]))<86:
		return
	pending_positions[drag_index] = anchor
	layout()

func load_progress():
	var save = ConfigFile.new()
	if Engine.is_editor_hint() or save.load(SAVE_PATH)!=OK:
		return
	unlocked = clampi(save.get_value("run","unlocked",0),0,MAPS.size()-1)
	level = unlocked
	for i in 2:
		var anchor = save.get_value("controls",str(i),DEFAULT_CONTROLS[i])
		if anchor is Vector2 and anchor.is_finite():
			control_positions[i] = anchor.clamp(Vector2.ZERO,Vector2.ONE)
	for row in SHOP_KEYS.size():
		loadout[row] = clampi(save.get_value("shop",SHOP_KEYS[row],0),0,SHOP_OPTIONS[row].size()-1)
	attempts = save.get_value("run","attempts",0)
	retries = save.get_value("run","retries",0)
	sound = save.get_value("run","sound",true)
	hull = clampi(save.get_value("settings","hull",0),0,HULL_NAMES.size()-1)
	sensitivity = clampi(save.get_value("settings","sensitivity",1),0,2)

func save_progress():
	if Engine.is_editor_hint():
		return
	var save = ConfigFile.new()
	for i in 2:
		save.set_value("controls",str(i),control_positions[i])
	save.set_value("run","unlocked",unlocked)
	save.set_value("run","attempts",attempts)
	save.set_value("run","retries",retries)
	save.set_value("run","sound",sound)
	save.set_value("settings","hull",hull)
	save.set_value("settings","sensitivity",sensitivity)
	for row in SHOP_KEYS.size():
		save.set_value("shop",SHOP_KEYS[row],loadout[row])
	if save.save(SAVE_PATH)!=OK:
		push_warning("Could not save sector progress")

func show_map(next:int):
	formation_time = FORMATION_TIME
	map_from = level
	level = next
	reset()
	phase = "map"
	map_time = 0.0

func galaxy_of(i:int) -> int:
	return floori(float(i)/STAGES)

func galaxy_center(i:int) -> Vector2:
	return get_viewport_rect().size * CORES[i]

func galaxy_scale() -> float:
	var size = get_viewport_rect().size
	return minf(size.x/480.0,size.y/270.0)*1.17

func gear_center():
	return Vector2(get_viewport_rect().size.x-24,24)

func settings_origin():
	return ((get_viewport_rect().size-panel_size())/2).floor()

const SHOP_CENTER = Vector2(24,24)

func open_shop():
	settings_open = true
	shop_open = true
	preview = hull
	selection = loadout.duplicate()
	shop_row = 0
	play_effect(art.navigation_sound)

func shop_tab(index:int) -> Rect2:
	return Rect2(10+index*92,40,88,33)

func shop_options(row:int):
	return HULL_NAMES if row==3 else SHOP_OPTIONS[row]

func shop_card(row:int,column:int) -> Rect2:
	var width = 368.0/shop_options(row).size()
	return Rect2(10+column*width,82,width-4,100)

func equip_loadout():
	hull = preview
	loadout = selection.duplicate()
	save_progress()
	settings_open = false
	play_effect(art.equip_sound)

func panel_size():
	if shop_open:
		return Vector2(388,240)
	return Vector2(380,248) if guide_open else SETTINGS_SIZE

func change_setting(row:int,step:int):
	match row:
		0: sound = !sound
		1: sensitivity = clampi(sensitivity+step,0,2)
		3:
			edit_layout()
			return
		2:
			guide_open = true
			return
	save_progress()
	play_effect(art.settings_sound)

func settings_press(point:Vector2):
	var local = point-settings_origin()
	var size = panel_size()
	if not Rect2(Vector2.ZERO,size).has_point(local) or Rect2(size.x-36,0,36,31).has_point(local):
		if guide_open:
			guide_open = false
		else:
			settings_open = false
		return
	if shop_open:
		for row in SHOP_ROWS.size():
			if shop_tab(row).has_point(local):
				shop_row = row
				play_effect(art.change_sound)
				return
		for col in shop_options(shop_row).size():
			if shop_card(shop_row,col).has_point(local):
				if shop_row==3:
					preview = col
				else:
					selection[shop_row] = col
				play_effect(art.change_sound)
				return
		if EQUIP_BUTTON.has_point(local):
			equip_loadout()
		return
	if guide_open:
		if Rect2(120,210,140,30).has_point(local):
			guide_open = false
		return
	if SOUND_ROW.has_point(local):
		settings_row = 0
		change_setting(0,1)
	elif STICK_ROW.has_point(local) and local.x>=128:
		settings_row = 1
		change_setting(1,-1 if local.x<VALUE_X else 1)
	elif LAYOUT_BUTTON.has_point(local):
		settings_row = 3
		edit_layout()
	elif GUIDE_BUTTON.has_point(local):
		settings_row = 2
		guide_open = true

func settings_key(key):
	if editing_controls:
		match key:
			KEY_ESCAPE,KEY_BACK: finish_layout(false)
			KEY_ENTER: finish_layout(true)
			KEY_R:
				pending_positions = DEFAULT_CONTROLS.duplicate()
				layout()
		return
	if shop_open:
		match key:
			KEY_ESCAPE,KEY_BACK: settings_open = false
			KEY_UP,KEY_DOWN: shop_row = posmod(shop_row+(1 if key==KEY_DOWN else -1),SHOP_ROWS.size())
			KEY_LEFT,KEY_RIGHT:
				var step = 1 if key==KEY_RIGHT else -1
				if shop_row==3:
					preview = posmod(preview+step,HULL_NAMES.size())
				else:
					selection[shop_row] = posmod(selection[shop_row]+step,SHOP_OPTIONS[shop_row].size())
				play_effect(art.change_sound)
			KEY_ENTER,KEY_SPACE: equip_loadout()
		return
	if guide_open:
		if key in [KEY_ESCAPE,KEY_BACK,KEY_SPACE,KEY_ENTER]:
			guide_open = false
		return
	match key:
		KEY_ESCAPE,KEY_BACK: settings_open = false
		KEY_UP: settings_row = posmod(settings_row-1,4)
		KEY_DOWN: settings_row = (settings_row+1)%4
		KEY_LEFT,KEY_RIGHT,KEY_ENTER,KEY_SPACE:
			change_setting(settings_row,-1 if key==KEY_LEFT else 1)

func traveling():
	return map_from!=level and map_time<JUMP_TIME

func select_sector(next:int):
	if next!=level:
		map_from = level
		level = next
		map_time = 0
		play_effect(art.select_sound)

func map_press(point:Vector2):
	if forming():
		formation_time = FORMATION_TIME
		return
	if traveling():
		return
	if settings_open:
		settings_press(point)
		return
	if point.distance_to(SHOP_CENTER)<=21:
		open_shop()
		return
	if point.distance_to(gear_center())<=21:
		settings_open = true
		settings_row = 0
		play_effect(art.navigation_sound)
		return
	var nearest = -1
	var distance = 26.0*galaxy_scale()
	for i in MAPS.size():
		var separation = point.distance_to(galaxy_center(i))
		if separation<distance:
			nearest = i
			distance = separation
	if nearest<0:
		return
	level = nearest
	reset()

func start_position() -> Vector2:
	return START+Vector2(flight_area.position.x,0)

func place_exit(target:Vector2) -> Vector2:
	return target+Vector2(flight_area.end.x-FIELD.x,0)

func reset():
	phase = "idle"
	release_stick()
	vel = Vector2.ZERO
	heading = Vector2.RIGHT
	firing = false
	pos = start_position()
	fuel = 100
	elapsed = 0
	plasma.clear()
	countdown = fire_interval*0.65
	aim = cannon_center.direction_to(pos)
	update_orbit()
	skip_arrival = false
	popup_time = 0
	wells.clear()
	rift_locked = false
	switched = false
	exit_point = place_exit(MAPS[level][1])
	boulders = []
	if level==10:
		boulders = SLALOM_ROCKS
	elif level==PASSAGE:
		boulders = PASSAGE_ROCKS
	elif level==TRICK:
		boulders = [Vector2(183,84),Vector2(216,207),Vector2(325,214)]
	portal_age = -1.0
	hunting = false
	lasers.clear()
	fire_inputs.clear()
	shots_left = 0
	shot_delay = 0.0
	recharge = 0.0
	for data in MAPS[level][2]:
		wells.append([Vector2(data[0],data[1]),data[2],false])

func play_effect(stream:AudioStream):
	if not sound or stream==null:
		return
	var player = AudioStreamPlayer.new()
	add_child(player)
	player.stream = stream
	player.finished.connect(player.queue_free)
	player.play()

func direction():
	var axis = Vector2(int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),int(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-int(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
	if stick_offset.length()>=STICK_THRESHOLDS[sensitivity]:
		axis += stick_offset.normalized()
	return axis.limit_length()

func press(point:Vector2,id):
	if editing_controls:
		layout_press(point,id)
		return
	if phase=="map":
		map_press(point)
		return
	if phase=="victory":
		if Rect2(186,179,108,24).has_point(point):
			show_map(unlocked)
		return
	if exit_button.has_point(point):
		save_progress()
		show_map(level+1 if phase=="clear" and level<MAPS.size()-1 else level)
		return
	if phase=="clear":
		return
	if phase in ["idle","flight"] and point.distance_to(fire_center)<=fire_radius:
		fire_inputs[id] = true
		shoot()
	elif mobile and stick_owner==null and point.distance_to(pad)<=42:
		stick_owner = id
		drag_stick(point)

func drag_stick(point:Vector2):
	stick_offset = (point-pad).limit_length(STICK_TRAVEL)

func release_stick():
	stick_owner = null
	stick_offset = Vector2.ZERO

func release_control(id):
	if drag_id==id:
		drag_id = null
	if stick_owner==id:
		release_stick()
	fire_inputs.erase(id)

func _notification(what):
	if what==NOTIFICATION_WM_GO_BACK_REQUEST and settings_open:
		settings_key(KEY_BACK)
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		drag_id = null
		release_stick()
		fire_inputs.clear()

func _input(event):
	if forming() and event is InputEventKey and event.pressed:
		formation_time = FORMATION_TIME
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if phase=="map":
			if settings_open:
				settings_key(event.keycode)
				return
			if event.keycode==KEY_ESCAPE:
				settings_open = true
				return
			if traveling():
				return
			if event.keycode==KEY_B:
				open_shop()
			elif event.keycode in [KEY_ENTER,KEY_SPACE]:
				reset()
			elif event.keycode in [KEY_RIGHT,KEY_LEFT]:
				var next = clampi(level+(1 if event.keycode==KEY_RIGHT else -1),0,MAPS.size()-1)
				select_sector(next)
			return
		if event.keycode==KEY_ESCAPE and phase in ["idle","flight","dead"]:
			save_progress()
			show_map(level)
			return
		if event.keycode==KEY_SPACE:
			shoot()
		if event.keycode==KEY_R and phase!="victory":
			retry()
	if event is InputEventScreenTouch:
		if not mobile:
			mobile = true
			layout()
		if event.pressed:
			press(event.position-margin,event.index)
		else:
			release_control(event.index)
	elif event is InputEventScreenDrag and drag_id==event.index:
		move_control(event.position-margin)
	elif event is InputEventScreenDrag and stick_owner==event.index:
		drag_stick(event.position-margin)
	elif event is InputEventMouseButton and event.device!=-1 and event.button_index==1:
		if event.pressed:
			press(event.position-margin,-2)
		else:
			release_control(-2)
	elif event is InputEventMouseMotion and drag_id==-2:
		move_control(event.position-margin)
	elif event is InputEventMouseMotion and stick_owner==-2:
		drag_stick(event.position-margin)

func retry():
	retries += 1
	reset()

func gravity(p:Vector2):
	var d: Vector2
	var acc = Vector2.ZERO
	for w in wells:
		d = w[0]-p
		if d.length()<84:
			acc += d.normalized()*gravity_strength[w[1]]*285000/maxf(225,d.length_squared())
	if level==MAGNETS:
		for mine in MINES:
			var delta = mine-p
			if delta.length()<72:
				acc += delta.normalized()*180*(1-delta.length()/72)
		if p.x>205 and p.x<310:
			acc.y += 190
	if level==MIRROR:
		acc.y += -120 if switched else 32
	d = exit_point-p
	if d.length()<50:
		acc += d.normalized()*320
	return acc

func comet_position(track):
	var age = fposmod(elapsed+track.y,2.65)-0.75
	return Vector2(track.x-54*age,305-270*age)

func satellite():
	return Vector2(308+26*sin(elapsed*1.6),144+67*cos(elapsed*2.3))

func contact(p):
	for lane in MAPS[level][3]:
		if rock_time(lane)>=0 and p.distance_to(rock(lane))<14:
			return "rock"
	match level:
		COMETS:
			for track in CROSSINGS:
				if p.distance_to(comet_position(track))<15:
					return "comet"
		SALVAGE:
			if p.distance_to(satellite())<19:
				return "satellite"
			for chunk in ICE:
				if p.distance_to(chunk)<18:
					return "ice"
		MAGNETS:
			for mine in MINES:
				if p.distance_to(mine)<16:
					return "mine"
	for center in boulders:
		if p.distance_to(center)<27:
			return "rock"
	if p.distance_to(exit_point)<17:
		return "goal"
	for w in wells:
		if p.distance_to(w[0])<=12+w[1]:
			return "core"
	if not flight_area.has_point(p):
		return "lost"
	return ""

func burst(at,color,count):
	for i in count:
		particles.append([at,Vector2.from_angle(randf()*TAU)*randf_range(12,75),randf_range(0.15,0.6),color])

func message(s):
	popup = s
	popup_at = pos
	popup_time = 1.0

func die():
	phase = "dead"
	delay = 0.55
	burst(pos,RED,32)
	popup_time = 0
	play_effect(art.impact_sound)

const ROCK_WARNING = 0.75

# Reuse the same segment for rendering, collision and portal clearance.
func rock_entry(data):
	return Vector2(data[0],-15) if data[2]>0 else Vector2(data[1],285)

func rock_velocity(data):
	return Vector2((data[1]-data[0])/300.0,1)*data[2]

func rock_time(data):
	return fposmod(elapsed-data[3],5.6)-ROCK_WARNING

func rock(data):
	return rock_entry(data)+rock_velocity(data)*rock_time(data)

func near_lane(point):
	for data in MAPS[level][3]:
		var closest = Geometry2D.get_closest_point_to_segment(point,Vector2(data[0],-15),Vector2(data[1],285))
		if point.distance_to(closest)<46:
			return true
	return false

func draw_rock(data):
	var velocity = rock_velocity(data)
	var age = rock_time(data)
	if age<0:
		var edge = 36 if velocity.y>0 else 232
		var warning = rock(data)+velocity*((edge-rock(data).y)/velocity.y)
		var tint = RED if int(age*10)%2 else GOLD
		arrow(warning,velocity.angle(),tint)
		arrow(warning+velocity.normalized()*8,velocity.angle(),tint)
		return
	var point = rock(data)
	if point.y < flight_area.position.y-14 or point.y > flight_area.end.y+14:
		return
	if level==SHOWER:
		world_transform(point.round(),velocity.angle())
		METEOR.draw(self,age)
		world_transform(Vector2.ZERO)
		return
	for j in 6:
		var spark = point-velocity.normalized()*(12+j*3)
		box(spark.x,spark.y,2,2,Color(GOLD,0.8-j*0.13))
	world_transform(point.round(),floor(age*6)*PI/8)
	icon(art.asteroid,Vector2.ZERO,Vector2(22,20))
	world_transform(Vector2.ZERO)

func open_portal():
	# Leave room for the warning, the ship, and the exit vortex.
	for attempt in 49:
		var point = Vector2(portal_rng.randf_range(22,458),portal_rng.randf_range(52,214))
		if attempt==48:
			point = Vector2(447,52 if exit_point.y>135 else 214)
		if point.distance_to(pos)<118 or point.distance_to(exit_point)<52:
			continue
		if boulders.any(func(center):return point.distance_to(center)<48) or wells.any(func(w):return point.distance_to(w[0])<80):
			continue
		if near_lane(point):
			continue
		portal_pos = point
		portal_age = 0
		play_effect(art.portal_sound)
		return

func destroy_hunter():
	hunting = false
	portal_age = -1.0
	burst(hunter,Color.GREEN,12)

func shoot():
	if phase in ["idle","flight"] and recharge<=0 and shots_left==0:
		if phase=="idle":
			skip_arrival = true
		shots_left = 3

func volley(origin:Vector2,axis:Vector2,mode:int) -> Array[Laser]:
	var muzzle = origin+axis*10
	var shots: Array[Laser] = []
	match mode:
		1:
			var offset = axis.orthogonal()*5
			shots.append(Laser.new(muzzle+offset,axis))
			shots.append(Laser.new(muzzle-offset,axis))
		2:
			for angle in [-0.24,0.0,0.24]:
				shots.append(Laser.new(muzzle,axis.rotated(angle)))
		_:
			shots.append(Laser.new(muzzle,axis))
	return shots

func update_cannon(dt):
	recharge -= dt
	shot_delay -= dt
	if Input.is_key_pressed(KEY_SPACE) or not fire_inputs.is_empty():
		shoot()
	if shots_left>0 and shot_delay<=0:
		lasers.append_array(volley(pos,heading,loadout[2]))
		play_effect(art.cannon_sound)
		shots_left -= 1
		shot_delay = 0.09
		if shots_left==0:
			recharge = 0.45
	for i in range(lasers.size()-1,-1,-1):
		var bolt = lasers[i]
		bolt.tip += bolt.direction*BOLT_SPEED*dt
		var collision = contact(bolt.tip)
		if collision in ["core","rock"]:
			burst(bolt.tip,GOLD,4)
		elif hunting and bolt.tip.distance_to(hunter)<11:
			destroy_hunter()
			message("ALIEN DOWN")
		elif collision!="lost":
			continue
		lasers.remove_at(i)

func update_portal(dt):
	if portal_age>=0:
		portal_age += dt
		if portal_age>=OPEN_TIME and not hunting:
			hunter = portal_pos
			hunting = true
			burst(hunter,Color.GREEN,9)
			play_effect(art.hunter_sound)
		if portal_age>=OPEN_TIME+CLOSE_TIME:
			portal_age = -1.0
	if hunting:
		# Slide around the outer ring rather than passing through the disk.
		var next = hunter.move_toward(pos,(58+level*4)*dt)
		for well in wells:
			var offset = next-well[0]
			var clearance = 73 if well[1]==3 else 66
			if offset.length()<clearance:
				next = well[0]+offset.normalized()*clearance
		# A second ring can redirect the step back into the first one.
		for well in wells:
			if next.distance_to(well[0])<(72 if well[1]==3 else 65):
				next = hunter
				break
		for center in boulders:
			if next.distance_to(center)<39:
				next = hunter
				break
		# Intercept approaching rocks before the two sprite outlines meet.
		for lane in MAPS[level][3]:
			if rock_time(lane)>=0 and next.distance_to(rock(lane))<36:
				destroy_hunter()
				return
		hunter = next
		if hunter.distance_to(pos)<13:
			die()

func trick_sector():
	var at_entry = pos.distance_to(RIFT_IN)<18
	var at_exit = pos.distance_to(RIFT_OUT)<18
	if not at_entry and not at_exit:
		rift_locked = false
	elif not rift_locked:
		rift_locked = true
		burst(pos,CYAN,16)
		pos = RIFT_OUT if at_entry else RIFT_IN
		burst(pos,GOLD,16)
		play_effect(art.rift_sound)
	if level==MIRROR:
		if not switched and pos.x>=236:
			switched = true
			message("GRAVITY FLIP")
			boulders.append(Vector2(366,179))
			burst(Vector2(366,179),GOLD,16)
			play_effect(art.flip_sound)
		return
	if not switched and pos.x>=245:
		switched = true
		burst(exit_point,GOLD,24)
		boulders.append(exit_point)
		exit_point = place_exit(REAL_EXIT)
		burst(exit_point,CYAN,24)
		play_effect(art.shift_sound)
		message("EXIT MOVED")

func tick(dt):
	if phase in ["idle","flight"]:
		elapsed += dt
	if level==TRANSIT and phase in ["idle","flight"]:
		update_orbit()
	if phase=="flight":
		if level==SIEGE:
			planet_attack(dt)
		update_portal(dt)
	if phase=="dead" or phase=="clear":
		delay -= dt
		if delay<=0:
			if phase=="dead":
				retry()
			elif level==MAPS.size()-1 and unlocked==level:
				phase = "victory"
			else:
				show_map(mini(level+1,MAPS.size()-1))
		return
	var axis = direction()
	if phase=="idle":
		if axis.is_zero_approx():
			update_cannon(dt)
			return
		phase = "flight"
		attempts += 1
		if level>=3 and level<TRICK:
			open_portal()
	firing = not axis.is_zero_approx() and fuel>0
	# Turn the hull and exhaust together, easing into the requested heading.
	var target = axis if firing else vel
	if firing or target.length()>1:
		var turn = heading.angle_to(target)
		var step = minf(TURN_RATE,absf(turn)*18)*dt
		heading = heading.rotated(clampf(turn,-step,step)).normalized()
	update_cannon(dt)
	if firing:
		var rate = fuel_rate*BURN_FACTORS[loadout[1]]
		var burn = minf(dt,fuel/rate)
		vel += axis*burn*thrust
		fuel = maxf(0,fuel-burn*rate)
		if Engine.get_physics_frames()%3==0:
			particles.append([pos-heading*9,-heading*65,0.15,GOLD])
		if Engine.get_physics_frames()%6==0:
			play_effect(art.engine_sound)
	vel += gravity(pos)*dt
	pos += vel*dt
	if level in [TRICK,MIRROR]:
		trick_sector()
	if phase!="flight":
		return
	if level==SIEGE:
		if pos.distance_to(cannon_center)<29:
			die()
			return
		for shot in plasma:
			if pos.distance_to(shot.tip)<10:
				die()
				return
	elif level==TRANSIT:
		if pos.distance_to(sun_center)<25:
			die()
			return
		if depth>=0 and pos.distance_to(orbit_pos)<17+7*depth:
			die()
			return
	match contact(pos):
		"comet": die()
		"satellite": die()
		"ice": die()
		"mine": die()
		"rock": die()
		"core": die()
		"lost": die()
		"goal":
			if level==unlocked:
				unlocked = mini(level+1,MAPS.size()-1)
			save_progress()
			phase = "clear"
			delay = 1.35
			message("SECTOR CLEAR")
			burst(pos,GOLD,36)
			play_effect(art.clear_sound)
			get_tree().create_timer(0.16).timeout.connect(play_effect.bind(art.victory_sound))
	for w in wells:
		var dist = pos.distance_to(w[0])
		if dist<46:
			w[2] = true
		elif dist>=84 and w[2]:
			w[2] = false
			if vel.length()>180 and phase=="flight":
				message("SLINGSHOT")
				burst(pos,GOLD,18)
				play_effect(art.slingshot_sound)

func _physics_process(dt):
	if phase=="map":
		map_time += dt
		formation_time = minf(FORMATION_TIME,formation_time+dt)
	elif phase!="victory":
		for i in 2:
			tick(dt/2)
	clock_time += dt
	popup_time -= dt
	for part in particles.duplicate():
		part[0] += part[1]*dt
		part[2] -= dt
		if part[2]<=0:
			particles.erase(part)
	layout()
	queue_redraw()

const FONT = {
"A":"7e1111117e","B":"7f49494936","C":"3e41414122","D":"7f4141221c","E":"7f49494941","F":"7f09090901","G":"3e41495172","H":"7f0808087f","I":"00417f4100","J":"2040413f01","K":"7f08142241","L":"7f40404040","M":"7f020c027f","N":"7f0204087f","O":"3e4141413e","P":"7f09090906","Q":"3e4151215e","R":"7f09192946","S":"2649494932","T":"01017f0101","U":"3f4040403f","V":"1f2040201f","W":"7f2018207f","X":"6314081463","Y":"0304780403","Z":"6151494543",
"0":"3e4551493e","1":"00427f4000","2":"6249515146","3":"2241494936","4":"1814127f10","5":"2f49494931","6":"3e49494932","7":"0109710503","8":"3649494936","9":"264949493e",".":"0000600000",":":"0000360000","/":"6010080403","+":"08083e0808","-":"0808080808","%":"6313086463"
}
func box(x,y,w,h,c):
	draw_rect(Rect2(round(x),round(y),w,h),c)

func label(s:String,x,y,c=WHITE,center=false,size=1,bold=false):
	if center:
		x -= floor(s.length()*3*size)
	for ch in s:
		if FONT.has(ch):
			for i in 5:
				var bits = FONT[ch].substr(i*2,2).hex_to_int()
				for j in 7:
					if bits & (1<<j):
						box(x+i*size+(floor((7-j)/3.0) if bold else 0),y+j*size,size+int(bold),size,c)
		x += 6*size

func glow(p,r,c):
	for i in range(12,0,-1):
		draw_circle(p,r*i/12,Color(c,0.047))

func ring(p,r,c):
	for i in 60:
		var v = p+Vector2.from_angle(i*TAU/60+clock_time*0.06)*r
		box(v.x,v.y,2,1,c)

func hole(w):
	var p = w[0]
	var tier = w[1]
	var c = COLORS[tier]
	var r = 9+tier
	glow(p,40,c)
	ring(p,46,Color(c,0.8))
	if tier==3:
		ring(p,51+sin(clock_time*5)*2,GOLD)
	for i in 26+tier*10:
		var f = fmod(i*0.618+clock_time*0.29,1)
		var v = p+Vector2.from_angle(i*2.4+f)*(46-34*f)
		box(v.x,v.y,1,1,Color(c,0.85))
	for layer in 2:
		for band in 7:
			for i in 88:
				var a = i*TAU/88
				if int(sin(a)>0)!=layer or sin(a*3+band*4-clock_time*(4+band*0.3))>0.74:
					continue
				var v = p+Vector2(cos(a)*(16+band*2),sin(a)*(4+band*0.7)).rotated(-0.29)
				box(v.x,v.y,2,1,Color(c.lerp(WHITE,0.65 if band<2 else 0.12),1-band*0.115))
		if layer==0:
			draw_circle(p,r+4,c)
			draw_circle(p,r+2,c.lerp(WHITE,0.7))
			icon(art.well,p,Vector2.ONE*(2*r+1),c)
	world_label("%.1fG"%gravity_strength[tier],p+Vector2(0,31),c)

func vortex(p):
	glow(p,45,CYAN)
	for arm in 6:
		var c = CYAN if arm%2==0 else GOLD
		for i in 48:
			var v = p+Vector2.from_angle(arm*TAU/6+(1 if arm%2 else -1)*(i*0.041+clock_time*1.8))*(5+i*0.51)
			box(v.x,v.y,3 if i<32 else 2,2,Color(c,1-i/60.0))
	icon(art.exit,p,Vector2(29,29))
	world_label("EXIT",p+Vector2(0,35),GOLD)

const HULL_NAMES = ["PIONEER","EMBER","MANTA","PHANTOM"]
const EMERGE_END = 0.73
const ENTRY_END = 1.04

func arrival_gate(entry:Vector2):
	var scale_px = smoothstep(0.0,0.2,elapsed)*(1.0-smoothstep(EMERGE_END,ENTRY_END,elapsed))
	if scale_px<0.02:
		return
	world_transform(entry,0,Vector2(0.55,1)*scale_px)
	glow(Vector2.ZERO,29,CYAN)
	icon(art.gate,Vector2.ZERO,Vector2(37,37))
	for arm in 4:
		for j in 26:
			var a = arm*PI/2+j*0.08-elapsed*7
			var p = Vector2.from_angle(a)*(4+j*0.52)
			box(p.x,p.y,2,2,Color(CYAN,0.3+j*0.026))
	for i in 16:
		var angle = i*TAU/16+elapsed*4
		var v = Vector2.from_angle(angle)*(19+fmod(19*i+elapsed*35,9))
		box(v.x,v.y,2,2,GOLD if i%3==0 else CYAN)
	world_transform(Vector2.ZERO)

func spaceship():
	var at = pos
	var visible_rows = 16
	# Animate only the sprite so the level starts at rest and accepts input immediately.
	if phase=="idle" and not skip_arrival and elapsed<ENTRY_END and not Engine.is_editor_hint():
		var entry = pos-ENTRY_OFFSET
		arrival_gate(entry)
		var progress = smoothstep(0.18,EMERGE_END,elapsed)
		at = (entry-Vector2(8,0)).lerp(pos,progress)
		visible_rows = clampi(roundi(at.x-entry.x)+8,0,16)
		if elapsed<0.18:
			return
	world_transform(at.round(),heading.angle()+PI/2)
	if firing:
		var flame = 5+int(clock_time*24)%4
		icon(art.exhaust,Vector2(0,8+flame*0.5),Vector2(4,flame))
	var ship = ship_texture(hull)
	draw_texture_rect_region(ship,Rect2(-8,-8,16,visible_rows),Rect2(0,0,ship.get_width(),ship.get_height()*visible_rows/16.0),PAINTS[loadout[0]])
	if shot_delay>0.045:
		box(-2,-12,4,4,CYAN)
		box(-1,-13,2,5,WHITE)
	world_transform(Vector2.ZERO)

func arrow(p,a,c):
	for i in 5:
		var v = p+Vector2(2-i,0).rotated(a)
		var s = Vector2(0,i).rotated(a)
		draw_line(v-s,v+s+Vector2(0.1,0.1),c,1.6)

func button(x,y,w,h,s,c=WHITE):
	box(x,y,w,h,Color("343762"))
	box(x+1,y+1,w-2,h-2,Color("10132f"))
	label(s,x+w/2,y+(h-7)/2,c,true)

func draw_joystick():
	var active = stick_offset.length()>=STICK_THRESHOLDS[sensitivity]
	var knob = pad+stick_offset
	icon(art.joystick,pad,Vector2(73,73))
	for i in 4:
		var angle = i*PI/2
		var axis = Vector2.from_angle(angle)
		var lit = active and axis.dot(stick_offset.normalized())>0.5
		arrow(pad+axis*29,angle,GOLD if lit else CYAN)
	draw_circle(knob,12,CYAN if active else Color("56669f"))
	draw_circle(knob,10,Color("183768"))
	if active:
		arrow(knob,stick_offset.angle(),WHITE)
	else:
		draw_circle(knob,4,CYAN)

# Vertical arc heights for the links between consecutive galaxy centers.
const ROUTE_BENDS = [8,-8,7,-4,6,-9,6,10,18,-8,9,-7,6,-5,9,7,-8,6,-5]

func route_point(index:int,t:float) -> Vector2:
	var a = galaxy_center(index)
	var b = galaxy_center(index+1)
	var bend = ROUTE_BENDS[index]
	return a.lerp(b,t)+Vector2(0,bend*galaxy_scale()*sin(t*PI))

func draw_routes(reveal:float):
	for i in MAPS.size()-1:
		var path = PackedVector2Array()
		for j in 17:
			path.append(route_point(i,j/16.0))
		var active = i==level or i+1==level
		var tint = GOLD if active else CYAN
		draw_polyline(path,Color(INK,0.9*reveal),4,true)
		draw_polyline(path,Color(tint,0.26*reveal),3,true)
		draw_polyline(path,Color(tint,(0.96 if active else 0.64)*reveal),1,true)
		var t = fposmod(clock_time*0.42+i*0.37,1.0)
		var at = route_point(i,t)
		draw_circle(at,2.5,Color(tint,0.4*reveal))
		draw_circle(at,1.2,Color(WHITE,reveal))

func draw_jump():
	var t = smoothstep(0.1,JUMP_TIME-0.15,map_time)
	var forward = level>map_from
	var index = mini(map_from,level)
	var progress = t if forward else 1.0-t
	var ship = route_point(index,progress)
	for i in range(10,0,-1):
		var tail = route_point(index,clampf(progress+(-1 if forward else 1)*i*0.017,0,1))
		draw_circle(tail,2.6-i*0.17,Color(CYAN,1-i/11.0))
	var heading = route_point(index,progress+0.001)-ship
	draw_set_transform(ship,heading.angle()+PI/2+(0 if forward else PI))
	icon(ship_texture(hull),Vector2.ZERO,Vector2(16,16),PAINTS[loadout[0]])
	draw_set_transform(Vector2.ZERO)

func draw_stage_galaxies(size:Vector2,reveal:float):
	var scale_px = galaxy_scale()
	for i in MAPS.size():
		var target = galaxy_center(i)
		var center = target
		if reveal<1.0:
			var r = sqrt((i+1.0)/MAPS.size())
			var angle = i%3*TAU/3+clock_time*0.62+4.8*r
			var offset = Vector2.from_angle(angle)*size.y*0.42*r*Vector2(1,0.58)
			center = (size/2+offset.rotated(-0.28)).lerp(target,reveal)
		var pulse = sin(clock_time*(1.6+i%5*0.21)+i*2.4)
		var radius = (21+i%3*2+pulse*1.8)*scale_px*lerpf(0.2,1.0,reveal)
		var tint = CORE_COLORS[i%CORE_COLORS.size()]
		var speed = (0.38+i%4*0.09) * (1 if i%2==0 else -1)
		var tilt = Transform2D(i*2.4,center).scaled_local(Vector2(1,0.62+0.12*(i%3)))
		draw_set_transform_matrix(tilt.rotated_local(clock_time*speed))
		draw_texture_rect(art.galaxy,Rect2(-radius,-radius,2*radius,2*radius),false,Color(tint,0.94+0.06*pulse))
		draw_set_transform(Vector2.ZERO)
		draw_circle(center,2.3*scale_px,WHITE)
		if reveal<1.0:
			continue
		var selected = i==level
		if selected:
			for j in 4:
				var start = clock_time*0.65+j*PI/2
				draw_arc(center,19*scale_px,start,start+0.95,16,GOLD,1.5,true)
		var badge = center+Vector2(-13,-12)*scale_px
		draw_circle(badge,8.4,INK)
		draw_arc(badge,8,0,TAU,32,GOLD if selected else tint,1,true)
		label("%02d"%(i+1),badge.x,badge.y-3,GOLD if selected else WHITE,true)

func draw_map():
	var size = get_viewport_rect().size
	draw_texture_rect(deep_field,Rect2(Vector2.ZERO,size),false)
	draw_rect(Rect2(Vector2.ZERO,size),Color(INK,0.37))
	var reveal = smoothstep(2.02,FORMATION_TIME,formation_time)
	if forming():
		draw_formation(size)
		if reveal<=0:
			return
	draw_routes(smoothstep(0.6,1.0,reveal))
	draw_stage_galaxies(size,reveal)
	if forming():
		return
	if traveling():
		draw_jump()
		return
	draw_map_button(gear_center())
	icon(art.gear,gear_center(),Vector2(21,21))
	draw_map_button(SHOP_CENTER)
	draw_set_transform(SHOP_CENTER)
	box(-8,-9,16,2,GOLD)
	for i in 5:
		var stripe = GOLD if i%2==0 else WHITE
		box(-10+i*4,-7,4,5,stripe)
		box(-9+i*4,-2,2,1,stripe)
	box(-9,0,18,9,CYAN)
	box(-7,1,7,5,INK)
	box(2,2,5,7,INK)
	draw_set_transform(Vector2.ZERO)
	if settings_open:
		draw_settings()

func draw_map_button(center:Vector2):
	draw_circle(center,16,Color("0b102e"))
	draw_arc(center,16,0,TAU,48,Color("43527a"),1)

func draw_laser_preview(center:Vector2,mode:int,chosen:bool):
	var panel_origin = settings_origin()
	var color = [CYAN,GOLD,Color("d19aff")][mode]
	var ship = center+Vector2(0,12)
	var muzzle = ship+Vector2.UP*13
	var pulse = fmod(clock_time,1.1)
	for bolt in volley(ship,Vector2.UP,mode):
		var start = muzzle+(bolt.tip-ship-Vector2.UP*10)*1.4
		draw_line(start,start+bolt.direction*41,Color(color,0.28),1.0)
		for shot in 3:
			var travel = fposmod(pulse-shot*0.17,1.1)
			if travel>0.55:
				continue
			var point = start+bolt.direction*(5+travel*55)
			glow(point,8,color)
			draw_set_transform(panel_origin+point,bolt.direction.angle())
			icon(art.laser,Vector2.ZERO,Vector2(11,4),color)
			box(-4,-1,9,2,WHITE)
			draw_set_transform(panel_origin)
	glow(ship,19,color)
	icon(ship_texture(preview),ship,Vector2(24,24),PAINTS[selection[0]])
	if chosen:
		draw_polyline(PackedVector2Array([center+Vector2(39,-38),center+Vector2(42,-35),center+Vector2(49,-42)]),color,2)

func draw_shop():
	var accents = [CYAN,GOLD,Color("c79aff"),Color("85ffad")]
	for row in SHOP_ROWS.size():
		var tab = shop_tab(row)
		var active = row==shop_row
		button(tab.position.x,tab.position.y,tab.size.x,tab.size.y,SHOP_ROWS[row],accents[row] if active else WHITE)
		if active:
			box(tab.position.x,tab.end.y-3,tab.size.x,3,accents[row])
	var accent = accents[shop_row]
	var options = shop_options(shop_row)
	var selected = preview if shop_row==3 else selection[shop_row]
	for col in options.size():
		var card = shop_card(shop_row,col)
		var chosen = selected==col
		draw_rect(card,accent if chosen else Color("343762"))
		draw_rect(card.grow(-2),Color("1a2451") if chosen else INK)
		var center = card.get_center()
		var at = center-Vector2(0,10)
		match shop_row:
			0,3:
				var paint = PAINTS[col] if shop_row==0 else PAINTS[selection[0]]
				glow(at,30,paint)
				icon(ship_texture(preview if shop_row==0 else col),at,Vector2(44,44),paint)
			1:
				for j in 5:
					box(at.x-29+j*12,at.y-11,10,22,GOLD if j<3+col else Color("343762"))
				label("%d%% USE"%roundi(100*BURN_FACTORS[col]),center.x,center.y+10,GOLD,true)
			2:
				draw_laser_preview(center,col,chosen)
		label(options[col],center.x,center.y+27,accent if chosen else WHITE,true,1,true)
	if shop_row==2:
		var pattern = ["ONE STRAIGHT SHOT","TWO PARALLEL SHOTS","THREE SHOTS IN A FAN"]
		label(options[selected],14,200,accent,false,1,true)
		label(pattern[selected],14,216,WHITE)
	else:
		label(SHOP_ROWS[shop_row]+"  "+options[selected],14,209,accent)
	button(224,196,152,34,"DONE" if selection==loadout and preview==hull else "EQUIP",CYAN)

func draw_settings():
	var size = panel_size()
	draw_rect(get_viewport_rect(),Color(INK,0.78))
	draw_set_transform(settings_origin())
	box(0,0,size.x,size.y,Color("405782"))
	box(1,1,size.x-2,size.y-2,Color("0a0e27"))
	box(1,1,size.x-2,30 if size==SETTINGS_SIZE else 33,Color("161d40"))
	label("SHIP SHOP" if shop_open else ("HOW TO PLAY" if guide_open else "SETTINGS"),15,10,WHITE,false,2,true)
	var x = size.x-19
	draw_line(Vector2(x-5,12),Vector2(x+5,22),CYAN,2)
	draw_line(Vector2(x+5,12),Vector2(x-5,22),CYAN,2)
	if shop_open:
		draw_shop()
	elif guide_open:
		draw_guide()
	else:
		if settings_row<2:
			var row = SOUND_ROW if settings_row==0 else STICK_ROW
			draw_rect(row,Color("19274a"))
			box(2,row.position.y,2,row.size.y,CYAN)
		label("SOUND",12,44,WHITE)
		label("ON" if sound else "OFF",159,44,CYAN if sound else WHITE,true)
		box(184,39,37,17,CYAN if sound else Color("474b70"))
		box(204 if sound else 186,41,15,13,INK)
		label("STICK SENSITIVITY",12,76,WHITE)
		arrow(Vector2(VALUE_X-35,79),PI,CYAN)
		arrow(Vector2(VALUE_X+35,79),0,CYAN)
		label(SENSITIVITY_NAMES[sensitivity],VALUE_X,76,GOLD,true)
		button(GUIDE_BUTTON.position.x,GUIDE_BUTTON.position.y,GUIDE_BUTTON.size.x,GUIDE_BUTTON.size.y,"HOW TO PLAY",GOLD if settings_row==2 else CYAN)
		arrow(Vector2(211,113),0,CYAN)
		button(10,134,216,29,"MOVE CONTROLS",GOLD if settings_row==3 else CYAN)
		arrow(Vector2(211,148),0,CYAN)
	draw_set_transform(Vector2.ZERO)

func draw_guide():
	var steps = [
		["LAUNCH","TAP A GLOWING GALAXY TO FLY."],
		["STEER","DRAG THE STICK. RELEASE TO COAST." if mobile else "USE WASD OR ARROWS. RELEASE TO COAST."],
		["AIM","FACE THE ALIEN AND HOLD FIRE." if mobile else "FACE THE ALIEN AND HOLD SPACE."],
		["GRAVITY","CURVE AROUND WELLS. AVOID THE CORES."],
		["GOAL","REACH THE EXIT. COAST TO CONSERVE FUEL."]
	]
	for i in steps.size():
		var y = 48+i*32
		label(steps[i][0],15,y,CYAN)
		label(steps[i][1],15,y+12,WHITE)
	button(120,210,140,30,"BACK",CYAN)

func draw_fire():
	var tint_fire = GOLD if editing_controls or (recharge<=0 and shots_left==0) else RED
	var diameter = fire_radius*2
	icon(art.fire,fire_center,Vector2.ONE*diameter,tint_fire)
	var large = mobile or editing_controls
	label("FIRE",fire_center.x,fire_center.y-(7 if large else 3),tint_fire,true,2 if large else 1,true)

func draw_control_editor():
	draw_texture_rect(art.sky,Rect2(-margin,get_viewport_rect().size),false)
	for i in EDIT_ACTIONS.size():
		var rect = edit_button(i)
		button(rect.position.x,rect.position.y,rect.size.x,rect.size.y,EDIT_ACTIONS[i],[RED,WHITE,CYAN][i])
	label("DRAG THE STICK AND FIRE BUTTON",240,4,WHITE,true)
	draw_joystick()
	draw_fire()

func hud():
	var screen = Rect2(-margin,get_viewport_rect().size)
	draw_set_transform(exit_button.get_center(),0,Vector2(0.5,0.5))
	draw_polyline(PackedVector2Array([
		Vector2(1,-8),Vector2(9,-8),Vector2(9,8),Vector2(1,8)
	]),RED,2)
	draw_line(Vector2(-9,0),Vector2(4,0),RED,2)
	draw_polyline(PackedVector2Array([
		Vector2(-4,-5),Vector2(-9,0),Vector2(-4,5)
	]),RED,2)
	draw_set_transform(Vector2.ZERO)
	var x = screen.get_center().x-68
	var y = screen.position.y+15
	var col = RED if fuel<25 else (GOLD if fuel<50 else CYAN)
	label("JET",x,y,col)
	for i in 20:
		box(x+29+i*4,y-1,3,9,col if fuel>i*5 else Color("343558"))
	label("%d%%"%ceil(fuel),x+113,y,WHITE)
	for w in wells:
		if pos.distance_to(w[0])<84:
			var right = screen.end.x-78
			label("PULL",right,y,WHITE)
			label("%.1fG"%gravity_strength[w[1]],right+31,y,COLORS[w[1]])
			break
	if phase in ["idle","flight"]:
		draw_fire()
	if mobile:
		draw_joystick()
	else:
		label("SPACE",306,y,GOLD)

func draw_space_hazards():
	match level:
		SIEGE:
			draw_siege()
		TRANSIT:
			draw_transit()
		COMETS:
			for track in CROSSINGS:
				var head = comet_position(track)
				if head.y>285:
					var marker = Vector2(track.x-14,228)
					arrow(marker,-1.77,RED if int(elapsed*10)%2 else GOLD)
					continue
				for i in 17:
					var tail = head+Vector2(i*0.8,i*4)
					var radius = 6-i/3
					box(tail.x-radius,tail.y,2*radius+1,4,Color(GOLD.lerp(RED,i/17.0),1-i/17.0))
				icon(art.comet,head,Vector2(19,19))
		SALVAGE:
			for chunk in ICE:
				icon(art.ice,chunk,Vector2(29,25))
			icon(art.satellite,satellite().round(),Vector2(35,21))
		MAGNETS:
			for x in range(217,307,16):
				for j in 5:
					var y = 50+fmod(elapsed*82+j*34+x,169)
					arrow(Vector2(x,y),PI/2,Color(GOLD,0.6))
			for mine in MINES:
				ring(mine,71,Color(RED,0.54))
				glow(mine,19,RED)
				world_transform(mine,elapsed)
				icon(art.mine,Vector2.ZERO,Vector2(25,25),RED if int(elapsed*6)%2 else GOLD)
				world_transform(Vector2.ZERO)
		MIRROR:
			for x in range(120,410,36):
				arrow(Vector2(x,44),-PI/2 if switched else PI/2,CYAN)
			if not switched:
				ring(Vector2(366,179),24,Color(RED,0.7))

func draw_loading():
	var center = get_viewport_rect().size / 2
	var width = minf(400, center.x * 2 - 80)
	var distance = roundf(width * load_fraction)
	draw_rect(get_viewport_rect(), INK)
	box(center.x-width/2,center.y-1,width,2,Color("33325b"))
	box(center.x-width/2,center.y-1,distance,2,CYAN)
	draw_set_transform(Vector2(center.x-width/2+distance,center.y),PI/2)
	box(-2,8,4,5,Color("ff7946"))
	box(-1,8,2,4,GOLD)
	icon(art.pioneer,Vector2.ZERO,Vector2(16,16))
	draw_set_transform(Vector2.ZERO)

func world_view() -> Transform2D:
	var center = flight_area.get_center()
	return Transform2D(0,Vector2.ONE*GAME_SCALE,0,center*(1.0-GAME_SCALE))

# Draw text at HUD resolution so thin strokes survive the gameplay zoom.
func world_label(value:String,point:Vector2,tint:Color):
	var at = (world_view()*point).round()
	draw_set_transform(Vector2.ZERO)
	var width = value.length()*6
	box(at.x-width/2-2,at.y-2,width+4,11,Color(INK,0.86))
	label(value,at.x,at.y,tint,true)
	draw_set_transform_matrix(world_view())

func world_transform(offset:Vector2,angle:float=0,stretch:Vector2=Vector2.ONE):
	draw_set_transform_matrix(world_view()*Transform2D(angle,stretch,0,offset))

func _draw():
	if phase=="loading":
		draw_loading()
		return
	if art == null:
		return
	draw_rect(Rect2(-margin,get_viewport_rect().size),INK)
	draw_set_transform(Vector2.ZERO)
	if editing_controls:
		draw_control_editor()
		return
	if phase=="map":
		draw_map()
		return
	world_transform(Vector2.ZERO)
	draw_texture_rect(art.sky,flight_area,false)
	for i in int(flight_area.size.x/9.6):
		var p = flight_area.position+Vector2((i*137)%int(flight_area.size.x),(i*73)%int(flight_area.size.y))
		var c = Color(WHITE,0.55+0.43*sin(clock_time*2+i))
		box(p.x-1,p.y,3,1,c)
		box(p.x,p.y-1,1,3,c)
	for w in wells:
		hole(w)
	for center in boulders:
		icon(art.asteroid,center,Vector2(44,40))
	if level in [TRICK,MIRROR]:
		for point in [RIFT_IN,RIFT_OUT]:
			glow(point,26,Color.MAGENTA)
			icon(art.rift,point,Vector2(33,33))
			for j in 60:
				var a = j*TAU/60+clock_time*2
				var pixel = point+Vector2(cos(a)*13,sin(a)*17)
				box(pixel.x,pixel.y,2,2,WHITE if j%10<3 else Color.MAGENTA)
			arrow(point,0 if point==RIFT_IN else PI,WHITE)
	draw_space_hazards()
	vortex(exit_point)
	for data in MAPS[level][3]:
		draw_rock(data)
	if portal_age>=0:
		var scale_factor = clampf(minf(portal_age/0.22,(OPEN_TIME+CLOSE_TIME-portal_age)/CLOSE_TIME),0,1)
		var col = RED if not hunting and int(portal_age*12)%2 else Color.GREEN
		glow(portal_pos,22*scale_factor,col)
		icon(art.hunter_portal,portal_pos,Vector2(17,33)*scale_factor,col)
		for i in 60:
			var v = portal_pos+Vector2(cos(i*0.105)*8,sin(i*0.105)*16)*scale_factor
			box(v.x,v.y,2,2,col)
	if phase in ["idle","flight"]:
		for bolt in lasers:
			var tail = bolt.tip-bolt.direction*BOLT_LENGTH
			world_transform(tail,bolt.direction.angle())
			icon(art.laser,Vector2(BOLT_LENGTH/2,0),Vector2(BOLT_LENGTH,3))
			world_transform(Vector2.ZERO)
	if hunting:
		icon(art.hunter_alt if int(elapsed*5)%2 else art.hunter,hunter,Vector2(22,16))
	for part in particles:
		icon(art.particle,part[0],Vector2(2,2),part[3])
	if phase in ["idle","flight"]:
		spaceship()
	if popup_time>0:
		label(popup,clampf(popup_at.x,68,412),clampf(popup_at.y-36+popup_time*15,39,228),GOLD,true)
	draw_set_transform(Vector2.ZERO)
	for y in range(int(-margin.y),int(get_viewport_rect().size.y-margin.y),2):
		box(-margin.x,y,get_viewport_rect().size.x,1,Color(0,0,0,0.055))
	if phase=="victory":
		draw_rect(Rect2(-margin,get_viewport_rect().size),Color(INK,0.89))
		label("MISSION COMPLETE",240,85,GOLD,true,2,true)
		label("%d ATTEMPTS    %d RETRIES"%[attempts,retries],240,130,WHITE,true)
		button(186,179,108,24,"SECTOR MAP",GOLD)
	else:
		hud()
