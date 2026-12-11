class_name Bullet
extends Area2D
## Střela robota i nepřátel. Letí rovně (nebo se stáčí k nepříteli s magnetickou cívkou)
## a zmizí, když do něčeho narazí nebo doletí.

const TEX_PLAYER := preload("res://assets/sprites/bullet_player.png")
const TEX_ENEMY := preload("res://assets/sprites/bullet_enemy.png")
const PUDDLE := preload("res://scripts/paint_puddle.gd")
const TEX_FLAME := preload("res://assets/sprites/flame.png")

var velocity := Vector2.ZERO
var damage := 1.0
var life := 0.7
var from_player := true
var homing := 0.0        # jak silně se stáčí k nepříteli (0 = vůbec)
var texture: Texture2D   # jiný vzhled nepřátelské střely (barva, oheň); null = obyčejná
var puddle := false      # kapka barvy od Stříkače: po zániku nechá na zemi kaluž
# schopnosti z předmětů (jen střely robota)
var pierce := 0          # vrtací hrot: kolika nepřáteli ještě proletí
var ricochet := 0        # skákající jiskra: kolikrát ještě skočí k dalšímu nepříteli
var bounce := 0          # gumové pouzdro: kolikrát se ještě odrazí od zdi
var blast := 0           # výbušné jádro: síla výbuchu při zásahu (počet kusů)
var crit := 0.0          # zaměřovací brýle: šance na dvojnásobné poškození
var shooter: Node2D       # robot, který střílel (kvůli stavům z předmětů: oheň, mráz…)
var flame := false       # plamínek plamenometu: zpomaluje, roste, bledne, prochází nepřáteli a zapaluje
var _life0 := 0.0
var _hit_list := []      # nepřátelé, které už tahle střela trefila (průraz je netrefí znovu)

var _done := false


func setup(pos: Vector2, vel: Vector2, dmg: float, lifetime: float, by_player: bool,
		homing_strength := 0.0, size := 1.0) -> Bullet:
	position = pos
	velocity = vel
	damage = dmg
	life = lifetime
	from_player = by_player
	homing = homing_strength
	scale = Vector2.ONE * size
	return self


func _ready() -> void:
	var sprite := Sprite2D.new()
	sprite.texture = TEX_FLAME if flame else (texture if texture else (TEX_PLAYER if from_player else TEX_ENEMY))
	_life0 = life
	add_child(sprite)
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 2.5
	shape.shape = circle
	add_child(shape)
	# vrstvy: robot střílí na zdi (1) a nepřátele (3), nepřátelé na zdi (1) a robota (2)
	collision_layer = 8 if from_player else 16
	collision_mask = (1 | 4) if from_player else (1 | 2)
	body_entered.connect(_on_body_entered)
	add_to_group("bullets")
	if from_player and not flame:
		Stats.shots += 1          # přesnost = zásahy / výstřely (plamínky se nepočítají)


func _physics_process(delta: float) -> void:
	if homing > 0.0:
		var target := _nearest_enemy(110.0)
		if target:
			# střela se jen OTÁČÍ, rychlost zůstává stejná (dřív se „lerpem“ mohla zabrzdit až na nulu)
			var turn := homing * 0.6 * delta
			velocity = velocity.rotated(clampf(velocity.angle_to(target.global_position - global_position), -turn, turn))
	if bounce > 0 and get_parent().has_method("blocks_bullets"):   # gumové pouzdro: odraz od zdi
		var room: Node = get_parent()
		var ahead := position + velocity * delta + velocity.normalized() * 3.0
		if room.blocks_bullets(ahead):
			var flip_x: bool = room.blocks_bullets(Vector2(ahead.x, position.y))
			var flip_y: bool = room.blocks_bullets(Vector2(position.x, ahead.y))
			if flip_x or not flip_y:
				velocity.x = -velocity.x
			if flip_y or not flip_x:
				velocity.y = -velocity.y
			bounce -= 1
			damage *= 0.75                    # odražená střela je slabší (aby to nebylo moc silné)
			life = maxf(life, 0.3)
	if flame:                                 # plamínek: zpomaluje, roste a mění barvu do červena
		velocity *= exp(-3.0 * delta)
		var k := 1.0 - life / _life0
		scale = Vector2.ONE * (0.6 + 1.3 * k)
		modulate = Color(1.0, 1.0 - 0.6 * k, 0.8 - 0.6 * k, 1.0 - 0.7 * k)
	position += velocity * delta
	life -= delta
	if life <= 0.0:
		pop()


## Nejbližší nepřítel, kterého jde trefit (ne teleportující se jiskra, ne už trefený).
func _nearest_enemy(max_dist: float) -> Node2D:
	var best: Node2D = null
	var best_d := max_dist
	for e in get_tree().get_nodes_in_group("enemies"):
		if not e.is_active() or e in _hit_list:
			continue
		var d := global_position.distance_to(e.global_position)
		if d < best_d:
			best = e
			best_d = d
	return best


func _on_body_entered(body: Node) -> void:
	if _done:
		return
	if flame and body.is_in_group("enemies"):    # plamínek: každého jen jednou, prochází dál
		if body not in _hit_list:
			_hit_list.append(body)
			body.hit(damage, velocity.normalized() * 0.2, false, true)
			if shooter:
				shooter.inflict(body, damage, 0.3)
			body.add_status("burn", shooter.damage if shooter else damage)
		return
	if from_player and body.is_in_group("enemies"):
		if body in _hit_list:                 # průraz: tohohle už jsme trefili, letíme dál
			return
		Stats.hits += 1
		_hit_list.append(body)
		var dmg := damage
		if randf() < crit:                    # kritický zásah
			dmg *= 2.0
			Fx.float_text(get_parent(), position + Vector2(0, -10), tr("KRIT!"), Color(1.0, 0.9, 0.2), 6)
			Fx.sparks(get_parent(), position, "yellow", 8, 80.0)
		body.hit(dmg, velocity.normalized())
		if shooter:
			shooter.inflict(body, dmg)
		if blast > 0:
			_explode(dmg)
		if ricochet > 0:                      # skok k dalšímu nepříteli
			var next := _nearest_enemy(120.0)
			if next:
				ricochet -= 1
				velocity = (next.global_position - global_position).normalized() * velocity.length()
				life = maxf(life, 0.5)
				return
		if pierce > 0:
			pierce -= 1
			damage *= 0.7                     # každým průrazem střela zeslábne
			return
	elif from_player and body.has_method("hit"):
		body.hit(damage, velocity.normalized())
	elif not from_player and body.has_method("take_damage"):
		body.take_damage(1)
	elif not from_player and body.is_in_group("barrels"):    # sud odpálí i nepřítel
		body.hit(damage, velocity.normalized())
	pop()


## Výbušné jádro: malý výbuch, který zraní ostatní nepřátele okolo (polovinou poškození).
## Projde i štítem, stejně jako EMP.
func _explode(dmg: float) -> void:
	var r := 14.0 + 4.0 * blast
	Fx.sparks(get_parent(), position, "orange", 6 + 2 * blast, 60.0 + 10.0 * blast)
	Sfx.play("explode", -14.0)
	for e in get_tree().get_nodes_in_group("enemies"):
		if e not in _hit_list and e.global_position.distance_to(global_position) <= r:
			e.hit(dmg * 0.5, global_position.direction_to(e.global_position), true)


## Zánik střely s malým zábleskem.
func pop() -> void:
	if _done:
		return
	_done = true
	if not flame:
		Fx.sparks(get_parent(), position, "turquoise" if from_player else "orange", 4, 40.0)
	if puddle:
		get_parent().add_child.call_deferred(PUDDLE.new().setup(position))   # odloženě: jsme uprostřed fyziky
	queue_free()
