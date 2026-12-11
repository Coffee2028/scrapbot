extends CharacterBody2D
## SCRAPBOT – robot, za kterého hráč hraje.
## Pohyb do 8 směrů, střelba do 4 směrů nezávisle na pohybu (jako v The Binding of Isaac),
## životy jsou články baterie, peníze jsou šrouby a bomby jsou EMP nálože.

signal stats_changed      # něco se změnilo na HUD (baterie, šrouby, nálože…)
signal died

const TEX := preload("res://assets/sprites/player_anim.png")   # 4 snímky: stání, mrknutí, 2× chůze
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
const BOOST_TIME := 1.2
const BOOST_RECHARGE := 5.0
const PIT_LAYER := 64

# --- zdroje ---
var max_cells := 3
var cells := 3
var screws := 0
var emp_charge := 1.0        # nabíjecí EMP nálož: 0 = právě použitá, 1 = připravená
var emps := 0                # nálože navíc (ze země a z obchodu), nenabíjejí se
var items: Array[String] = []

var room: Node2D             # aktuální místnost (do ní přidáváme střely)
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
	sprite.texture = TEX
	sprite.hframes = 4
	add_child(sprite)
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
		if not controls_locked and flight <= 0.0 and boost_charge >= 1.0 and Input.is_action_just_pressed("boost"):
			_take_off()
	if flight > 0.0:
		_fly(delta)
	if _invulnerable > 0.0:
		_invulnerable -= delta
		sprite.visible = int(_invulnerable * 15) % 2 == 0 or _invulnerable <= 0.0

	var move := Vector2.ZERO
	var aim := Vector2.ZERO
	if not controls_locked:
		move = Input.get_vector("move_left", "move_right", "move_up", "move_down")
		aim = _aim_direction()
	slow -= delta
	haste -= delta
	var pace := (0.55 if slow > 0.0 else 1.0) * (1.5 if haste > 0.0 else 1.0)
	velocity = velocity.move_toward(move * speed * pace, (1400.0 if haste > 0.0 else 900.0) * delta)
	if haste > 0.0 and move != Vector2.ZERO and int(_t * 20.0) % 3 == 0:
		Fx.sparks(get_parent(), position + Vector2(0, 6), "turquoise", 1, 15.0)   # stopa za robotem
	_door_assist(move)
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

	if aim != Vector2.ZERO and _cooldown <= 0.0:
		_shoot(aim)
	if not controls_locked and Input.is_action_just_pressed("emp"):
		_drop_emp()

	# dotyk s nepřítelem bolí
	for body in $Hurtbox.get_overlapping_bodies():
		if body.is_in_group("enemies") and body.is_active():
			take_damage(1)
			break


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
	var v := Input.get_vector("shoot_left", "shoot_right", "shoot_up", "shoot_down")
	if v == Vector2.ZERO:
		return Vector2.ZERO
	if Settings.free_aim and Controls.using_pad:
		return v.normalized()
	# šipky / tlačítka: 8 směrů – dvě šipky naráz (třeba nahoru + doprava) střílí šikmo
	var d := Vector2(signf(v.x) if absf(v.x) > 0.3 else 0.0, signf(v.y) if absf(v.y) > 0.3 else 0.0)
	return d.normalized()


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
	died.emit()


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
	stats_changed.emit()
