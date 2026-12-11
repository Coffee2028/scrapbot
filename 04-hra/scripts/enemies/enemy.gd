class_name Enemy
extends CharacterBody2D
## Společný základ všech nepřátel: životy, zásah, bliknutí, smrt.
## Konkrétní nepřítel (dron, vozík, věžička, boss) si jen dopíše svoje chování do think().

signal died(enemy: Enemy)

var hp := 3.0
var max_hp := 3.0
var texture: Texture2D
var room: Node2D          # místnost, ve které nepřítel je (do ní přidává střely)
var player: Node2D
var sprite: Sprite2D
var radius := 6.0          # velikost těla
var spawn_time := 0.6      # chvíli po příchodu hráče jen bliká a nic nedělá (je to fér)
var knockback := Vector2.ZERO
var level := 1             # číslo patra: čím hlouběji, tím víc životů a rychlejší
var level_speed := 1.0     # násobek rychlosti pohybu a střel podle patra
var frames := 1            # kolik snímků animace má obrázek (vedle sebe)
var anim_fps := 0.0        # snímků za sekundu (0 = snímek si nepřítel volí sám)
var elite := false         # elitní nepřítel: dvakrát víc životů, větší a se zlatým nádechem
var count_kill := true     # false = zničil se sám (Sprejovka), nepočítá se hráči do statistik
var flying := false        # létající nepřítel přeletí jámy (zdi a bedny ne)
var harmless := false      # dotyk nebolí (třeba rozpadlý Endoskelet)
var kind := ""             # druh nepřítele („drone“, „cart“ …) – nastaví room.add_enemy
# šampion (verze 0.9): vzácný zbarvený nepřítel, 1,5× životů, vždy nechá baterii nebo EMP
#   split – po zničení se rozdělí na dva menší   acid  – nechává za sebou kyselou stopu
#   regen – pomalu se opravuje                   fast  – o 40 % rychlejší
var champion := ""
var small_copy := false    # menší kopie po rozdělení šampiona (40 % životů)
const CHAMPIONS := ["split", "acid", "regen", "fast"]
const CHAMPION_COLORS := {"split": Color(1.3, 0.8, 1.7), "acid": Color(0.75, 1.5, 0.55),
	"regen": Color(1.7, 0.75, 0.85), "fast": Color(1.6, 1.5, 0.45)}
const HAZARD := preload("res://scripts/hazard.gd")
var _acid_t := 0.0
# stavy z předmětů robota (verze 0.8)
var burn := 0.0            # hoří: kolik sekund ještě (každou půl sekundu ubere životy)
var burn_power := 0.0      # kolik ubere jedno zahoření
var freeze := 0.0          # zpomalený mrazem: kolik sekund ještě
var freeze_stacks := 0     # kolikrát za sebou ho mráz trefil (každý zásah zpomalí o 15 %)
var frozen := 0.0          # zamrzlý úplně: nehýbe se, nestřílí
var corrode := 0.0         # rozežraný kyselinou: bere o 25 % víc poškození
var _burn_tick := 0.0
var _nav_dir := Vector2.ZERO   # směr cesty k robotovi (počítá se jen pár krát za sekundu)
var _nav_t := 0.0
var _anim := 0.0
var _flash := 0.0
var _dead := false


func setup(the_room: Node2D, the_player: Node2D) -> void:
	room = the_room
	player = the_player


func _ready() -> void:
	hp *= 1.0 + 0.3 * (level - 1)                       # každé patro +30 % životů
	if elite:
		hp *= 2.0
		scale = Vector2.ONE * 1.2
		modulate = Color(1.25, 1.05, 0.6)
	if champion != "":
		hp *= 1.5
		scale = Vector2.ONE * 1.15
		modulate = CHAMPION_COLORS[champion]
	if small_copy:
		hp *= 0.4
		scale = Vector2.ONE * 0.75
	max_hp = hp
	level_speed = minf(1.0 + 0.08 * (level - 1), 1.6)   # a +8 % rychlosti (nejvýš +60 %)
	if champion == "fast":
		level_speed *= 1.4
	sprite = Sprite2D.new()
	sprite.texture = texture
	sprite.hframes = frames
	add_child(sprite)
	var shape := CollisionShape2D.new()
	shape.shape = make_shape()
	add_child(shape)
	collision_layer = 4      # vrstva 3: nepřátelé
	collision_mask = 1 if flying else 1 | 64    # zdi a bedny; pozemní i jámy (vrstva 7)
	add_to_group("enemies")


func make_shape() -> Shape2D:
	var c := CircleShape2D.new()
	c.radius = radius
	return c


func _physics_process(delta: float) -> void:
	if _dead:
		return
	if _flash > 0.0:
		_flash -= delta
	sprite.modulate = Color(3, 3, 3) if _flash > 0.0 else _status_color()
	if spawn_time > 0.0:
		spawn_time -= delta
		sprite.visible = int(spawn_time * 20) % 2 == 0 or spawn_time <= 0.0
		return
	if _statuses(delta):              # zamrzlý (nebo právě shořel): tenhle snímek nic nedělá
		return
	_pick_target()
	think(delta)
	velocity *= level_speed * (1.0 - 0.15 * freeze_stacks)
	if anim_fps > 0.0:
		_anim += delta * anim_fps
		sprite.frame = int(_anim) % frames
	velocity += knockback
	knockback = knockback.lerp(Vector2.ZERO, clampf(12.0 * delta, 0.0, 1.0))
	move_and_slide()


## Hra ve dvou: nepřítel jde vždy po bližším živém robotovi.
func _pick_target() -> void:
	var best: Node2D = null
	for r in get_tree().get_nodes_in_group("player"):
		if not r.is_dead() and (best == null or r.position.distance_to(position) < best.position.distance_to(position)):
			best = r
	if best:
		player = best


## Chování nepřítele – přepisuje ho každý typ nepřítele.
func think(_delta: float) -> void:
	pass


func is_active() -> bool:
	return spawn_time <= 0.0 and not _dead


## Směr, kterým jít k robotovi: obchází zdi, jámy a bedny (room.gd → step_dir).
## Přepočítá se jen asi 7× za sekundu, aby hledání cesty nezdržovalo hru.
func path_to_player(delta: float) -> Vector2:
	if player == null:
		return Vector2.ZERO
	_nav_t -= delta
	if _nav_t <= 0.0 or _nav_dir == Vector2.ZERO:
		_nav_t = 0.15
		# position = souřadnice v místnosti (global_position by byl posunutý o kameru)
		_nav_dir = room.step_dir(position, player.position, flying) if room and room.has_method("step_dir") \
			else direction_to_player()
	return _nav_dir


func direction_to_player() -> Vector2:
	if player == null:
		return Vector2.ZERO
	return global_position.direction_to(player.global_position)


## Stavy: hoření ubírá životy, mráz zpomaluje (4 mrazy za sebou = zamrzne), kyselina zvyšuje
## poškození. Vrátí true, když nepřítel tenhle snímek nic nedělá (je zamrzlý nebo zničený).
func _statuses(delta: float) -> bool:
	if burn > 0.0:
		burn -= delta
		_burn_tick -= delta
		if _burn_tick <= 0.0:
			_burn_tick = 0.5
			Fx.float_text(get_parent(), position + Vector2(randf_range(-4, 4), -4),
				("%.1f" % burn_power).trim_suffix(".0"), Color(1.0, 0.55, 0.2), 6)
			Fx.sparks(get_parent(), position, "orange", 3, 30.0)
			hit(burn_power, Vector2.ZERO, true, true)
			if _dead:
				return true
	if freeze > 0.0:
		freeze -= delta
		if freeze <= 0.0:
			freeze_stacks = 0
	corrode = maxf(corrode - delta, 0.0)
	match champion:
		"regen":
			hp = minf(hp + max_hp * 0.06 * delta, max_hp)       # za sekundu 6 % životů
		"acid":
			_acid_t -= delta
			if _acid_t <= 0.0 and room:
				_acid_t = 0.9
				room.add_child.call_deferred(HAZARD.new().setup({"kind": "acid", "pos": position, "life": 2.5}))
	if frozen > 0.0:
		frozen -= delta
		return true
	return false


## Barva podle stavu (zamrzlý > mráz > kyselina > oheň).
func _status_color() -> Color:
	if frozen > 0.0:
		return Color(0.7, 1.0, 2.2)
	if freeze > 0.0:
		return Color(0.75, 0.95, 1.5)
	if corrode > 0.0:
		return Color(0.75, 1.35, 0.55)
	if burn > 0.0:
		return Color(1.5, 0.95, 0.6) if int(burn * 10.0) % 2 == 0 else Color(1.3, 0.7, 0.45)
	return Color.WHITE


## Stav od robota: "burn" (power = poškození robota), "freeze", "corrode".
func add_status(kind: String, power := 1.0) -> void:
	if _dead:
		return
	match kind:
		"burn":
			burn_power = power * 0.3 if burn <= 0.0 else maxf(burn_power, power * 0.3)
			burn = 3.0
		"freeze":
			freeze = 2.0
			freeze_stacks += 1
			if self is Boss:
				freeze_stacks = mini(freeze_stacks, 2)      # bosse mráz jen zpomalí (nejvýš o 30 %)
			elif freeze_stacks >= 4:
				freeze_stacks = 0
				freeze = 0.0
				frozen = 1.2
				Sfx.play("shield", -2.0, 0.3)
				Fx.sparks(get_parent(), position, "white", 12, 60.0)
		"corrode":
			corrode = 3.0


## Zásah střelou nebo EMP náloží. pierce = projde i štítem (EMP).
## quiet = bez čísla, zvuku a odhození (plamínky a hoření – jinak by jich bylo moc).
func hit(damage: float, from_dir := Vector2.ZERO, _pierce := false, quiet := false) -> void:
	if _dead:
		return
	if corrode > 0.0:
		damage *= 1.25
	Stats.add_damage(minf(damage, hp))     # do statistik jen to, co nepřítel opravdu ztratil
	hp -= damage
	if not quiet:
		# číslo poškození, které vyletí nad nepřítele („1.6“ s čipem, „1“ bez něj)
		Fx.float_text(get_parent(), position + Vector2(randf_range(-4, 4), -4),
			("%.1f" % damage).trim_suffix(".0"), Color(1.0, 0.85, 0.5), 6)
		_flash = 0.08
		knockback += from_dir * 60.0
		Sfx.play("hit", -4.0)
	if hp <= 0.0:
		die()


func die() -> void:
	if _dead:
		return
	_dead = true
	remove_from_group("enemies")
	if champion == "split" and room and kind != "":      # rozdělí se na dva menší
		for side in [-1.0, 1.0]:
			room.add_enemy(kind, position + Vector2(6.0 * side, 0), {"small_copy": true})
	if count_kill:
		Stats.add_kill()
	Sfx.play("explode")
	Fx.explosion(get_parent(), position)
	died.emit(self)
	queue_free()


## Vystřelí nepřátelskou střelu daným směrem (tex = jiný vzhled, třeba kapka barvy).
func shoot(dir: Vector2, speed := 70.0, life := 3.0, tex: Texture2D = null) -> Bullet:
	if room == null:
		return null
	var b := Bullet.new().setup(position + dir * radius, dir * speed * level_speed, 1.0, life, false)
	b.texture = tex
	room.add_child(b)
	return b


## Nepřátelé v místnosti, které vyvolal boss (aby jich nebylo moc najednou).
func minions() -> int:
	return get_tree().get_nodes_in_group("minions").size()
