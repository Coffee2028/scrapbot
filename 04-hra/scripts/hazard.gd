extends Area2D
## Nástraha na podlaze (dlaždice 16 × 16). Letící robot (raketové boty) je přeletí.
##   spikes – hroty: chvíli jsou schované, pak bliknou a vyskočí; bolí robota i pozemní nepřátele
##   oil    – olej: robot v něm jde pomaleji
##   acid   – kyselina: rozežírá robota (článek baterie za chvilku stání)
##   speed  – zrychlovací plošina: robot je na chvíli rychlejší
##   fire   – hořící podlaha po Svářeči: pálí jako kyselina a za 3 s zhasne

const TEXTURES := {
	"spikes": preload("res://assets/sprites/spikes.png"),
	"oil": preload("res://assets/sprites/oil.png"),
	"acid": preload("res://assets/sprites/acid.png"),
	"speed": preload("res://assets/sprites/speed_pad.png"),
	"fire": preload("res://assets/sprites/fire_floor.png"),
}
const FRAMES := {"spikes": 3, "oil": 1, "acid": 2, "speed": 2, "fire": 2}
const FIRE_LIFE := 3.0         # hořící podlaha po Svářeči za chvíli zhasne
const SPIKE_CYCLE := 2.6       # hroty: 1,4 s dole, 0,6 s blikají, 0,6 s nahoře

var kind := "spikes"
var sprite: Sprite2D
var _t := 0.0
var _in_acid := 0.0
var _hurt := []                # koho už tyhle hroty v jednom vysunutí zranily
var life := 0.0                # > 0: za tolik sekund nástraha zmizí (hořící podlaha, kyselá stopa šampiona)


func setup(data: Dictionary) -> Node2D:
	kind = data["kind"]
	position = data["pos"]
	life = data.get("life", FIRE_LIFE if kind == "fire" else 0.0)
	_t = randf() * SPIKE_CYCLE if kind == "spikes" else 0.0   # ať hroty nevyskakují všechny naráz
	return self


func _ready() -> void:
	z_index = -8
	collision_layer = 0
	collision_mask = 2 | 4               # robot a nepřátelé
	sprite = Sprite2D.new()
	sprite.texture = TEXTURES[kind]
	sprite.hframes = FRAMES[kind]
	add_child(sprite)
	var shape := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(12, 12)
	shape.shape = r
	add_child(shape)


func _physics_process(delta: float) -> void:
	_t += delta
	if life > 0.0:                       # dočasná nástraha: na konci zbledne a zmizí
		modulate.a = clampf((life - _t) * 2.0, 0.0, 1.0)
		if _t >= life:
			queue_free()
			return
	var player: Node2D = null
	for body in get_overlapping_bodies():
		if body.is_in_group("player") and body.flight <= 0.0:
			player = body
	match kind:
		"spikes":
			var phase := fmod(_t, SPIKE_CYCLE)
			var up := phase >= 2.0
			sprite.frame = 2 if up else (1 if phase >= 1.4 and int(phase * 10.0) % 2 == 0 else 0)
			if not up:
				_hurt.clear()
				return
			if _hurt.is_empty():
				Sfx.play("crate", -12.0, 0.5)
				_hurt.append(null)
			if player:
				player.take_damage(1)
			for body in get_overlapping_bodies():
				if body.is_in_group("enemies") and not body.flying and body not in _hurt:
					_hurt.append(body)
					body.hit(2.0, Vector2.UP, true)
		"oil":
			if player:
				player.slow = 0.15
		"acid", "fire":
			sprite.frame = int(_t * (8.0 if kind == "fire" else 3.0)) % 2
			if player:
				_in_acid += delta
				if _in_acid >= 0.35:              # chvilku to vydrží, pak to žere
					player.take_damage(1)
			else:
				_in_acid = 0.0
		"speed":
			sprite.frame = int(_t * 4.0) % 2
			if player:
				if player.haste <= 0.0:
					Sfx.play("jet", -8.0, 0.2)
					Fx.sparks(get_parent(), position, "turquoise", 8, 60.0)
				player.haste = 1.2
