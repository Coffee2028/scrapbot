extends CharacterBody2D
## SCRAPBOT – robot, za kterého hráč hraje.
## Pohyb do 8 směrů, střelba do 4 směrů nezávisle na pohybu (jako v The Binding of Isaac),
## životy jsou články baterie, peníze jsou šrouby a bomby jsou EMP nálože.

signal stats_changed      # něco se změnilo na HUD (baterie, šrouby, nálože…)
signal died

const GARAGE := preload("res://scripts/garage.gd")   # vzhled robota (barva, kov, čepice, stopa)
const EMP_SCRIPT := preload("res://scripts/emp.gd")
const BODY_OFFSET := Vector2(0, 2)   # tělo (kolize) je o 2 px níž než střed obrázku

# --- vlastnosti, které mění předměty ---
var speed := 94.0
var fire_delay := 0.34       # sekundy mezi výstřely
var damage := 1.0
var shot_speed := 170.0
var shot_life := 0.62        # jak daleko střely doletí
var slow := 0.0              # robot stojí v mokré barvě nebo oleji (sekundy): jde pomaleji
var haste := 0.0             # zrychlovací plošina (sekundy): jde rychleji
var homing := 0.0            # magnetická cívka
var random_shots := false    # zaseknuté relé
var multishot := 1           # rozbočovač: kolik střel vyletí najednou
var magnet := false          # magnet na šrouby
var armor := false           # reaktivní pancíř
var emp_recharge := 8.0      # za kolik sekund se nabije EMP nálož (rychlonabíječka zkracuje)
var pierce := 0              # vrtací hrot
var ricochet := 0            # skákající jiskra
var bounce := 0              # gumové pouzdro
var blast := 0               # výbušné jádro
var crit := 0.0              # zaměřovací brýle (šance 0..1)
var emp_size := 1.0          # zesilovač EMP (násobek dosahu)
var boots := false           # raketové boty: tlačítkem „let“ robot na chvíli přeletí jámy
var boost_charge := 1.0      # 0 = právě letěl, 1 = boty jsou nabité
var flight := 0.0            # kolik sekund letu ještě zbývá (0 = robot stojí na zemi)
# --- verze 0.8: zbraně a stavy ---
var weapon := ""             # "" = obyčejné střely, jinak beam / laser / saw / flame (nová zbraň nahradí starou)
var burn_chance := 0.0       # šance, že zásah zapálí (Rozžhavená tryska)
var freeze_chance := 0.0     # … zmrazí (Chladicí kapalina)
var shock_chance := 0.0      # … přeskočí na další nepřátele (Teslova cívka)
var corrode_chance := 0.0    # … rozežere (Kyselý zásobník)
var capacitor := false       # paprsek se nabíjí 2× rychleji
var prism := false           # paprsek a laser se rozdělí na 3
var charge := 0.0            # paprskomet: nabití 0..1
var _aim_last := Vector2.RIGHT
# --- verze 0.9: tajné předměty ---
var backup := false          # Záložní jádro: jednou místo zničení obnoví 2 články
var twin_emp := false        # Dvojitá nálož: EMP bouchne podruhé o půl sekundy později
var golden := false          # Zlatý šroub: šroub má cenu dvou
const BUDDY := preload("res://scripts/buddy.gd")
const BEAM := preload("res://scripts/beam.gd")
const SAW := preload("res://scripts/saw.gd")
const BOOST_TIME := 1.2
const BOOST_RECHARGE := 5.0
const PIT_LAYER := 64

# --- zdroje ---
var max_cells := 3
var cells := 3
# šrouby: ve hře ve dvou má 2. robot odkaz na 1. (partner) a šrouby jsou společné
var partner: Node = null
var _screws := 0
var screws: int:
	get:
		return partner.screws if partner else _screws
	set(value):
		if partner:
			partner.screws = value
		else:
			_screws = value
var emp_charge := 1.0        # nabíjecí EMP nálož: 0 = právě použitá, 1 = připravená
var emps := 0                # nálože navíc (ze země a z obchodu), nenabíjejí se
var items: Array[String] = []

var room: Node2D             # aktuální místnost (do ní přidáváme střely)
# --- hra ve dvou ---
var who := 0                 # 0 = 1. hráč, 1 = 2. hráč (jiné ovládání a barva)
var leash := Rect2()         # kam až smí robot dojít (okraj obrazovky); prázdné = kamkoli
var _trail := ""             # Garáž: barva jisker za robotem ("" = bez stopy)
var controls_locked := false
var sprite: Sprite2D
var _cooldown := 0.0
var _invulnerable := 0.0
var _emp_gap := 0.0          # krátká pauza mezi dvěma náložemi, ať nejdou „vysypat“ najednou
var _eye := 1                # střídá levé a pravé „oko“, ze kterého střela vylétá
var _t := 0.0
var _dead := false
var _hover := 0.0            # jak dlouho už robot visí nad jámou po skončení letu


func _ready() -> void:
	sprite = Sprite2D.new()
	# obrázek v barvách z Garáže (2. hráč má výchozí barvu oranžovou)
	sprite.texture = GARAGE.texture(who)
	sprite.hframes = 4
	add_child(sprite)
	var look := GARAGE.look(who)
	if look["hat"] != "":                 # čepice je dítě obrázku: poskakuje a bliká s ním
		var hat := Sprite2D.new()
		hat.texture = GARAGE.HATS
		hat.hframes = 3
		hat.frame = GARAGE.HAT_FRAMES[look["hat"]]
		sprite.add_child(hat)
	if look["trail"] == "sparks":
		_trail = GARAGE.spark_color(who)
	add_to_group("player")    # aby ho našly věci na zemi (magnet)
	# tělo je kruh: o rohy zdí a beden se nezasekne, ale sklouzne kolem nich
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 5.0
	shape.shape = circle
	shape.position = BODY_OFFSET
	add_child(shape)
	collision_layer = 2       # vrstva 2: robot
	collision_mask = 1 | 64   # naráží do zdí, beden a jam (vrstva 7)
	# „Hurtbox“: zóna, která hlídá dotyk s nepřáteli
	var hurtbox := Area2D.new()
	hurtbox.name = "Hurtbox"
	hurtbox.collision_layer = 0
	hurtbox.collision_mask = 4
	var hshape := CollisionShape2D.new()
	var hrect := RectangleShape2D.new()
	hrect.size = Vector2(9, 11)
	hshape.shape = hrect
	hshape.position = Vector2(0, 1)
	hurtbox.add_child(hshape)
	add_child(hurtbox)


func _physics_process(delta: float) -> void:
	if _dead:
		return
	_t += delta
	_cooldown -= delta
	_emp_gap -= delta
	emp_charge = minf(emp_charge + delta / emp_recharge, 1.0)
	if boots:
		boost_charge = minf(boost_charge + delta / BOOST_RECHARGE, 1.0)
		if not controls_locked and flight <= 0.0 and boost_charge >= 1.0 and Input.is_action_just_pressed(act("boost")):
			_take_off()
	if flight > 0.0:
		_fly(delta)
	if _invulnerable > 0.0:
		_invulnerable -= delta
		sprite.visible = int(_invulnerable * 15) % 2 == 0 or _invulnerable <= 0.0

	var move := Vector2.ZERO
	var aim := Vector2.ZERO
	if not controls_locked:
		move = Input.get_vector(act("move_left"), act("move_right"), act("move_up"), act("move_down"))
		aim = _aim_direction()
	slow -= delta
	haste -= delta
	var pace := (0.55 if slow > 0.0 else 1.0) * (1.5 if haste > 0.0 else 1.0)
	velocity = velocity.move_toward(move * speed * pace, (1400.0 if haste > 0.0 else 900.0) * delta)
	if _trail != "" and move != Vector2.ZERO and int(_t * 20.0) % 4 == 0:
		Fx.sparks(get_parent(), position + Vector2(0, 7), _trail, 1, 12.0)        # Garáž: stopa
	if haste > 0.0 and move != Vector2.ZERO and int(_t * 20.0) % 3 == 0:
		Fx.sparks(get_parent(), position + Vector2(0, 6), "turquoise", 1, 15.0)   # stopa za robotem
	_door_assist(move)
	_keep_on_screen()
	move_and_slide()

	# animace: při chůzi střídá nohy (každý poskok jiná), když stojí, občas mrkne
	sprite.position.y = -absf(sin(_t * 14.0)) * 0.5 if move != Vector2.ZERO else 0.0
	if flight > 0.0:
		sprite.position.y = -5.0 + sin(_t * 18.0) * 0.7         # ve vzduchu se vznáší výš
	if move != Vector2.ZERO:
		sprite.frame = 2 + int(_t * 14.0 / PI) % 2
	else:
		sprite.frame = 1 if fmod(_t, 3.0) > 2.85 else 0
	if aim.x != 0.0:
		sprite.flip_h = aim.x < 0.0
	elif move.x != 0.0:
		sprite.flip_h = move.x < 0.0

	_fire(aim, delta)
	if not controls_locked and Input.is_action_just_pressed(act("emp")):
		_drop_emp()

	# dotyk s nepřítelem bolí
	for body in $Hurtbox.get_overlapping_bodies():
		if body.is_in_group("enemies") and body.is_active() and not body.harmless:
			take_damage(1)
			break


## Název akce pro tohohle robota: 2. hráč má akce s předponou „p2_“ (viz controls.gd).
func act(action: String) -> String:
	return "p2_" + action if who == 1 else action


## Ve hře ve dvou nesmí robot odejít z obrazovky (kamera je mezi oběma roboty).
func _keep_on_screen() -> void:
	if not leash.has_area():
		return
	if (position.x < leash.position.x and velocity.x < 0.0) or (position.x > leash.end.x and velocity.x > 0.0):
		velocity.x = 0.0
	if (position.y < leash.position.y and velocity.y < 0.0) or (position.y > leash.end.y and velocity.y > 0.0):
		velocity.y = 0.0


## Když robot míří do otevřených dveří a je jen kousek vedle, jemně ho navedeme
## do středu průchodu (jako v Isaacovi), aby se nezasekl o roh zdi.
func _door_assist(move: Vector2) -> void:
	if room == null or move == Vector2.ZERO or not room.has_method("door_offset"):
		return
	var fix: Vector2 = room.door_offset(position + BODY_OFFSET, move)
	if fix == Vector2.ZERO:
		return
	var along := fix.normalized()
	velocity -= along * velocity.dot(along)                     # zrušíme pohyb podél zdi…
	velocity += along * minf(fix.length() * 12.0, speed)        # …a posuneme robota ke středu


## Směr střelby: na klávesnici jen do 4 stran (převládající směr), na ovladači
## s volným míření kamkoli, kam ukazuje pravá páčka.
func _aim_direction() -> Vector2:
	var v := Input.get_vector(act("shoot_left"), act("shoot_right"), act("shoot_up"), act("shoot_down"))
	if v == Vector2.ZERO:
		return Vector2.ZERO
	if Settings.free_aim and (Controls.using_pad if who == 0 else Controls.p2_pad != Controls.NO_PAD):
		return v.normalized()
	# šipky / tlačítka: 8 směrů – dvě šipky naráz (třeba nahoru + doprava) střílí šikmo
	var d := Vector2(signf(v.x) if absf(v.x) > 0.3 else 0.0, signf(v.y) if absf(v.y) > 0.3 else 0.0)
	return d.normalized()


## Střelba podle zbraně (bez zbraně obyčejné střely).
func _fire(aim: Vector2, delta: float) -> void:
	if weapon == "beam":
		_charge_beam(aim, delta)
		return
	if aim == Vector2.ZERO or _cooldown > 0.0 or room == null:
		return
	match weapon:
		"laser":
			_cooldown = fire_delay * 1.5               # laser: okamžitý, ale pomalejší
			_fire_beams(aim, damage * 1.2, 2.0, 0.12, 1, Color(1.0, 0.25, 0.3))
			Sfx.play("zap_laser", -6.0)
		"saw":
			if get_tree().get_nodes_in_group("saws").size() < 1 + (multishot - 1) / 2:
				_cooldown = fire_delay
				room.add_child(SAW.new().setup(position + aim * 6.0, aim, damage * 1.4, self))
				Sfx.play("saw", -6.0)
		"flame":
			_cooldown = 0.05 * clampf(fire_delay / 0.34, 0.4, 2.0)
			for i in multishot:
				var a := (i - (multishot - 1) / 2.0) * 0.35 + randf_range(-0.28, 0.28)
				var b := Bullet.new().setup(position + aim * 6.0 + Vector2(0, -1),
					aim.rotated(a) * randf_range(120.0, 150.0) + velocity * 0.5, damage * 0.3, 0.4, true)
				b.flame = true
				b.shooter = self
				room.add_child(b)
			if fmod(_t, 0.16) < 0.05:
				Sfx.play("flame", -10.0, 0.2)
		_:
			_shoot(aim)


## Paprskomet: drž střelbu = nabíjí se (kroužek kolem robota), pusť = paprsek (jen když je nabitý).
func _charge_beam(aim: Vector2, delta: float) -> void:
	if aim != Vector2.ZERO and room:
		if charge == 0.0:
			Sfx.play("charge", -6.0)
		_aim_last = aim
		var before := charge
		charge = minf(charge + delta / _charge_time(), 1.0)
		if before < 1.0 and charge >= 1.0:
			Fx.sparks(get_parent(), position + BODY_OFFSET, "turquoise", 8, 50.0)
		queue_redraw()
	elif charge > 0.0:
		if charge >= 1.0 and room:
			_fire_beams(_aim_last, damage * 1.2, 8.0, 0.4, 4, Color(0.1, 0.9, 0.82))
			Sfx.play("beam")
		charge = 0.0
		queue_redraw()


## Doba nabití paprsku: 1 s, s větráčkem kratší, s Kondenzátorem poloviční.
func _charge_time() -> float:
	return clampf(fire_delay / 0.34, 0.3, 2.0) * (0.5 if capacitor else 1.0)


## Paprsek nebo laser. Rozbočovač a Hranol přidají boční paprsky (slabší, 60 %).
func _fire_beams(dir: Vector2, dmg: float, width: float, duration: float, ticks: int, color: Color) -> void:
	var count := multishot + (2 if prism else 0)
	for i in count:
		var a := (i - (count - 1) / 2.0) * 0.28
		var main := i == (count - 1) / 2
		var d := dir.rotated(a)
		room.add_child(BEAM.new().setup(position + d * 6.0 + Vector2(0, -1), d, dmg if main else dmg * 0.6,
			width if main else width * 0.7, duration, ticks, color, self, main))


## Zásah nepřítele zbraní (paprsek, laser, pila): kritický zásah, výbušné jádro a stavy.
func strike(e: Node, dmg: float, dir: Vector2) -> void:
	if randf() < crit:
		dmg *= 2.0
		Fx.float_text(get_parent(), e.position + Vector2(0, -10), tr("KRIT!"), Color(1.0, 0.9, 0.2), 6)
	e.hit(dmg, dir)
	if blast > 0:
		var r := 14.0 + 4.0 * blast
		Fx.sparks(get_parent(), e.position, "orange", 6 + 2 * blast, 60.0 + 10.0 * blast)
		for other in get_tree().get_nodes_in_group("enemies"):
			if other != e and other.position.distance_to(e.position) <= r:
				other.hit(dmg * 0.5, e.position.direction_to(other.position), true)
	inflict(e, dmg)


## Stavy z předmětů po zásahu. proc = násobek šance (plamínků je hodně, tak mají menší).
func inflict(e: Node, dmg: float, proc := 1.0) -> void:
	if not is_instance_valid(e) or not e.is_active():
		return
	if randf() < burn_chance * proc:
		e.add_status("burn", damage)
	if randf() < freeze_chance * proc:
		e.add_status("freeze")
	if randf() < corrode_chance * proc:
		e.add_status("corrode")
	if randf() < shock_chance * proc:
		_chain(e, dmg)


## Teslova cívka: výboj přeskočí na 2 nejbližší další nepřátele (do 70 px), polovičním poškozením.
func _chain(from: Node, dmg: float) -> void:
	var others := get_tree().get_nodes_in_group("enemies").filter(func(o):
		return o != from and o.is_active() and o.position.distance_to(from.position) < 70.0)
	others.sort_custom(func(a, b): return a.position.distance_to(from.position) < b.position.distance_to(from.position))
	var start: Vector2 = from.position
	for o in others.slice(0, 2):
		Fx.lightning(get_parent(), start, o.position)
		o.hit(dmg * 0.5, start.direction_to(o.position))
		start = o.position
	if not others.is_empty():
		Sfx.play("zap", -4.0)


func _shoot(dir: Vector2) -> void:
	if room == null:
		return
	_cooldown = fire_delay
	_eye = -_eye
	var dmg := damage
	var spd := shot_speed
	var size := 1.0
	if random_shots:              # zaseknuté relé: každá střela je trochu jiná
		var k := randf_range(0.6, 1.9)
		dmg *= k
		size = clampf(k, 0.7, 1.7)
		spd *= randf_range(0.8, 1.25)
	var start := position + dir * 6.0 + dir.orthogonal() * 2.0 * _eye + Vector2(0, -1)
	var vel := dir * spd + velocity * 0.25   # střela si „vezme“ trochu rychlosti robota
	for i in multishot:                      # rozbočovač: vějíř střel
		var a := (i - (multishot - 1) / 2.0) * 0.2
		_bullet(start, vel.rotated(a), dmg, size)
	if random_shots and randf() < 0.15:  # občas relé vystřelí rovnou tři
		for a in [-0.25, 0.25]:
			_bullet(start, vel.rotated(a), dmg, size)
	Sfx.play("shoot", -8.0)


## Jedna střela robota se všemi schopnostmi z předmětů.
func _bullet(start: Vector2, vel: Vector2, dmg: float, size: float) -> void:
	var b := Bullet.new().setup(start, vel, dmg, shot_life, true, homing, size)
	b.pierce = pierce
	b.ricochet = ricochet
	b.bounce = bounce
	b.blast = blast
	b.crit = crit
	b.shooter = self
	room.add_child(b)


## Raketové boty: vzlet. Robot přestane narážet do jam (vrstva 7), zdi ho zastaví dál.
func _take_off() -> void:
	flight = BOOST_TIME
	boost_charge = 0.0
	_hover = 0.0
	collision_mask = 1
	Sfx.play("jet")
	Fx.sparks(get_parent(), position + Vector2(0, 7), "orange", 10, 60.0)
	stats_changed.emit()


## Během letu: plamínky pod nohama. Když let skončí nad jámou, robot ještě chvíli visí
## (hráč má čas uletět na kraj); po 1,5 s ho boty samy posadí na nejbližší podlahu.
func _fly(delta: float) -> void:
	flight -= delta
	queue_redraw()
	if int(_t * 30.0) % 2 == 0:
		Fx.sparks(get_parent(), position + Vector2(randf_range(-2, 2), 7), "orange", 1, 25.0)
	if flight > 0.0:
		return
	if room and room.has_method("is_pit") and room.is_pit(position + BODY_OFFSET):
		flight = 0.0001                 # ještě „letí“, ale jen do příštího snímku
		_hover += delta
		sprite.modulate = Color(1.6, 0.8, 0.6) if int(_t * 12.0) % 2 == 0 else Color.WHITE   # varování
		if _hover < 1.5:
			return
		position = room.nearest_floor(position + BODY_OFFSET) - BODY_OFFSET
	flight = 0.0
	_hover = 0.0
	sprite.modulate = Color.WHITE
	collision_mask = 1 | PIT_LAYER
	Fx.sparks(get_parent(), position + Vector2(0, 7), "white", 6, 40.0)
	queue_redraw()


## Stín pod robotem, když letí (ať je vidět, kde přistane).
func _draw() -> void:
	if charge > 0.0:                   # paprskomet: kroužek nabití (plný = bliká bíle)
		var c := Color(0.1, 0.9, 0.82, 0.5 + 0.5 * charge)
		if charge >= 1.0 and int(_t * 12.0) % 2 == 0:
			c = Color.WHITE
		draw_arc(BODY_OFFSET, 9.0, -PI / 2.0, -PI / 2.0 + TAU * charge, 24, c, 1.0)
	if flight > 0.0:
		draw_set_transform(BODY_OFFSET + Vector2(0, 4), 0.0, Vector2(1.0, 0.45))
		draw_circle(Vector2.ZERO, 6.0, Color(0, 0, 0, 0.45))


## Nejdřív se použije nabíjecí nálož, a když se ještě nabíjí, tak nálož navíc.
func _drop_emp() -> void:
	if room == null or _emp_gap > 0.0:
		return
	if emp_charge >= 1.0:
		emp_charge = 0.0
	elif emps > 0:
		emps -= 1
	else:
		return
	_emp_gap = 0.5
	stats_changed.emit()
	var emp := EMP_SCRIPT.new()
	emp.radius *= emp_size
	emp.position = position
	room.add_child(emp)
	if twin_emp:                         # Dvojitá nálož: druhá na stejném místě o kousek později
		var pos := position
		var r := room
		get_tree().create_timer(0.5, false).timeout.connect(func():
			if is_instance_valid(r):
				var second := EMP_SCRIPT.new()
				second.radius *= emp_size
				second.position = pos
				r.add_child(second))


func take_damage(amount: int) -> void:
	if _invulnerable > 0.0 or _dead:
		return
	cells -= amount
	_invulnerable = 1.0
	Sfx.play("hurt")
	Controls.vibrate(0.5, 0.7, 0.25)
	Fx.sparks(get_parent(), position, "turquoise", 12)
	if room and room.has_method("shake"):
		room.shake(3.0)
	stats_changed.emit()
	if armor:
		call_deferred("_armor_burst")   # odloženě: zásah přišel uprostřed fyziky
	if cells <= 0 and backup:           # Záložní jádro: druhá šance
		backup = false
		cells = 2
		_invulnerable = 2.0
		Sfx.play("record")
		Fx.sparks(get_parent(), position, "turquoise", 24, 110.0)
		Fx.float_text(get_parent(), position + Vector2(0, -12), tr("Záložní jádro!"), Color(0.1, 0.9, 0.82), 8)
		stats_changed.emit()
		return
	if cells <= 0:
		_die()


## Reaktivní pancíř: po zásahu vystřelí kruh 8 střel.
func _armor_burst() -> void:
	if room == null:
		return
	for i in 8:
		var dir := Vector2.RIGHT.rotated(TAU * i / 8.0)
		room.add_child(Bullet.new().setup(position + dir * 6.0, dir * shot_speed, damage, shot_life, true))


func _die() -> void:
	_dead = true
	sprite.visible = true
	sprite.modulate = Color(0.4, 0.4, 0.45)
	velocity = Vector2.ZERO
	Fx.explosion(get_parent(), position, true)
	Sfx.play("explode", 3.0)
	collision_layer = 0              # vrak: střely nepřátel jím prolétají
	flight = 0.0
	charge = 0.0
	queue_redraw()
	died.emit()


## Hra ve dvou: zničený robot se v další místnosti vrátí s jedním článkem.
func revive() -> void:
	_dead = false
	cells = 1
	_invulnerable = 2.0
	sprite.modulate = Color.WHITE
	collision_layer = 2
	collision_mask = 1 | PIT_LAYER
	Fx.sparks(get_parent(), position, "turquoise", 16, 80.0)
	stats_changed.emit()


func is_dead() -> bool:
	return _dead


func heal(amount: int) -> bool:
	if cells >= max_cells:
		return false
	cells = mini(cells + amount, max_cells)
	stats_changed.emit()
	return true


## Účinek předmětu (seznam předmětů je v items.gd).
func apply_item(id: String) -> void:
	items.append(id)
	match id:
		"fan":
			fire_delay = maxf(fire_delay * 0.65, 0.08)   # předměty se můžou opakovat: strop
		"coil":
			homing += 6.0
		"chip":
			damage *= 1.6
			speed *= 0.9
		"battery":
			max_cells += 1
			cells = max_cells
		"relay":
			random_shots = true
		"charger":
			emp_recharge = maxf(emp_recharge * 0.5, 2.0)
			emp_charge = 1.0
		"spring":
			speed = minf(speed * 1.2, 150.0)
		"lens":
			shot_speed *= 1.2
			shot_life *= 1.35
		"splitter":
			multishot += 2
			fire_delay *= 1.35
		"magnet":
			magnet = true
		"armor":
			armor = true
		# --- verze 0.5 ---
		"drill":
			pierce += 1
		"arc":
			ricochet += 1
		"rubber":
			bounce += 1
		"blast":
			blast += 1
		"goggles":
			crit = minf(crit + 0.1, 0.5)
		"amp":
			emp_size = minf(emp_size * 1.25, 2.0)
			emp_recharge = maxf(emp_recharge * 0.8, 2.0)
		# --- verze 0.6 ---
		"boots":
			boots = true
			boost_charge = 1.0
		# --- verze 0.8 ---
		"beam", "laser", "saw", "flame":
			weapon = id
			charge = 0.0
		"burn":
			burn_chance += 0.5
		"freeze":
			freeze_chance += 0.5
		"shock":
			shock_chance += 0.3
		"corrode":
			corrode_chance += 0.5
		"capacitor":
			capacitor = true
		# --- verze 0.9: tajné předměty ---
		"core":
			backup = true
		"twin":
			twin_emp = true
		"buddy":
			var b := BUDDY.new()
			b.player = self
			add_child(b)
		"overclock":
			damage *= 1.25
			fire_delay = maxf(fire_delay * 0.8, 0.08)
			speed = minf(speed * 1.1, 150.0)
		"golden":
			golden = true
		"prism":
			prism = true
	stats_changed.emit()
