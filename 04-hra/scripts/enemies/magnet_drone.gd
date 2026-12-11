extends Enemy
## Magnetický dron (Jádro): krouží kolem robota. Jeho magnetické pole se střídá:
## 2 s ZAPNUTÉ (kolem dronu je kruh) – přitahuje střely robota a chytá je, takže ho
## obyčejné střely netrefí; 2 s VYPNUTÉ – dá se trefit. Když pole vypne, vrátí chycené
## střely robotovi jako svoje (nejvýš 3). Paprsky, laser, pila a EMP magnet neovlivní.

const TEX := preload("res://assets/sprites/magnet_drone.png")   # 2 snímky: pole vypnuté / zapnuté
const SPEED := 30.0
const PULL := 55.0             # odkud přitahuje
const CATCH := 14.0            # odkud chytí (dřív, než střela dronu ublíží)
const CYCLE := 4.0             # pole: první polovinu zapnuté, druhou vypnuté

var _stored := 0
var _orbit := 1.0
var _cycle := 0.0


func _init() -> void:
	hp = 3.0
	texture = TEX
	frames = 2
	radius = 6.0
	flying = true


func _ready() -> void:
	super._ready()
	_orbit = [-1.0, 1.0].pick_random()
	_cycle = randf() * CYCLE


func field_on() -> bool:
	return fmod(_cycle, CYCLE) < CYCLE / 2.0


func think(delta: float) -> void:
	if player == null:
		return
	var was_on := field_on()
	_cycle += delta
	var to_player := direction_to_player()
	var dist := position.distance_to(player.position)
	velocity = (to_player.orthogonal() * _orbit + to_player * clampf((dist - 75.0) / 30.0, -1.0, 1.0)) * SPEED
	if get_slide_collision_count() > 0:
		_orbit = -_orbit
	sprite.frame = 1 if field_on() else 0
	if field_on():
		for b in get_tree().get_nodes_in_group("bullets"):
			if not b.from_player or b._done or b.get_parent() != get_parent():
				continue
			var d: Vector2 = position - b.position
			if d.length() < CATCH:
				b.pop()
				_stored = mini(_stored + 1, 3)
				Fx.sparks(get_parent(), position, "violet", 4, 40.0)
			elif d.length() < PULL:
				var turn := 4.0 * delta
				b.velocity = b.velocity.rotated(clampf(b.velocity.angle_to(d), -turn, turn))
	elif was_on and _stored > 0:              # pole právě vyplo: vrátí chycené střely
		for i in _stored:
			shoot(to_player.rotated((i - (_stored - 1) / 2.0) * 0.25), 85.0)
		_stored = 0
		Sfx.play("enemy_shoot", -6.0)
