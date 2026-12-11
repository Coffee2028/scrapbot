extends Boss
## Boss prvního patra: vysokozdvižný vozík „Kladivo“.
## Střídá tři útoky:
##   1. pomalu se blíží k robotovi,
##   2. zabliká, zaburácí a rozjede se proti němu – při nárazu do zdi rozhodí střely do kruhu,
##   3. vystřelí několik vějířů střel.
## Pod polovinou životů zrychlí a střílí víc. Jako MK.II a dál při nárazu rozhodí víc střel.

const TEX := preload("res://assets/sprites/boss_forklift_anim.png")   # 2 snímky: kola a vidle

enum Mode { WALK, WARN, CHARGE, STUNNED, SPRAY }

var mode := Mode.WALK
var timer := 1.5
var charge_dir := Vector2.ZERO
var volleys := 0


func _init() -> void:
	super._init()
	boss_name = "KLADIVO"
	hp = 45.0
	texture = TEX
	frames = 2


func think(delta: float) -> void:
	timer -= delta
	anim_fps = velocity.length() / 6.0     # kola se točí podle rychlosti
	var speed_mul := pace()
	match mode:
		Mode.WALK:
			velocity = direction_to_player() * 22.0 * speed_mul
			if timer <= 0.0:
				if randf() < 0.55:
					_start_warn()
				else:
					mode = Mode.SPRAY
					volleys = 4 if angry() else 3
					timer = 0.2
		Mode.WARN:
			velocity = Vector2.ZERO
			sprite.position = Vector2(randf_range(-1, 1), randf_range(-1, 1))   # třese se
			sprite.modulate = Color(2.0, 1.2, 1.0) if int(timer * 16) % 2 == 0 else Color.WHITE
			if timer <= 0.0:
				sprite.position = Vector2.ZERO
				sprite.modulate = Color.WHITE
				charge_dir = direction_to_player()
				mode = Mode.CHARGE
				timer = 1.6
		Mode.CHARGE:
			# nájezd je rychlý, ale ne nefér: v hlubších patrech zrychlí jen trochu
			velocity = charge_dir * 140.0 * minf(speed_mul, 1.25) * minf(level_speed, 1.2) / level_speed
			if get_slide_collision_count() > 0 or timer <= 0.0:
				_crash()
		Mode.STUNNED:
			velocity = Vector2.ZERO
			if timer <= 0.0:
				mode = Mode.WALK
				timer = randf_range(1.0, 1.8) / speed_mul
		Mode.SPRAY:
			velocity = Vector2.ZERO
			if timer <= 0.0:
				fan((7 if angry() else 5) + extra(), 78.0)
				volleys -= 1
				timer = 0.45 / speed_mul
				if volleys <= 0:
					mode = Mode.WALK
					timer = randf_range(1.2, 2.0) / speed_mul


func _start_warn() -> void:
	mode = Mode.WARN
	timer = 0.9
	Sfx.play("boss_charge")


## Náraz do zdi: otřes obrazovky a kruh střel.
func _crash() -> void:
	mode = Mode.STUNNED
	timer = 0.9
	velocity = Vector2.ZERO
	if room and room.has_method("shake"):
		room.shake(4.0)
	Sfx.play("explode", 2.0)
	Fx.sparks(get_parent(), position + charge_dir * 14.0, "yellow", 16, 110.0)
	ring((12 if angry() else 8) + extra(), 60.0)
