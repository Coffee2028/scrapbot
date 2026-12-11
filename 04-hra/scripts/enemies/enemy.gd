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
	max_hp = hp
	level_speed = minf(1.0 + 0.08 * (level - 1), 1.6)   # a +8 % rychlosti (nejvýš +60 %)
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
		sprite.modulate = Color(3, 3, 3) if _flash > 0.0 else Color.WHITE
	if spawn_time > 0.0:
		spawn_time -= delta
		sprite.visible = int(spawn_time * 20) % 2 == 0 or spawn_time <= 0.0
		return
	think(delta)
	velocity *= level_speed
	if anim_fps > 0.0:
		_anim += delta * anim_fps
		sprite.frame = int(_anim) % frames
	velocity += knockback
	knockback = knockback.lerp(Vector2.ZERO, clampf(12.0 * delta, 0.0, 1.0))
	move_and_slide()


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


## Zásah střelou nebo EMP náloží. pierce = projde i štítem (EMP).
func hit(damage: float, from_dir := Vector2.ZERO, _pierce := false) -> void:
	if _dead:
		return
	Stats.add_damage(minf(damage, hp))     # do statistik jen to, co nepřítel opravdu ztratil
	hp -= damage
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
