extends Enemy
## Kladecí krab (Lakovna): cupitá bokem sem a tam, pomalu se posouvá k řadě robota
## a pokládá miny (mine.gd). Najednou má nejvýš 3 miny.

const TEX := preload("res://assets/sprites/crab.png")
const MINE := preload("res://scripts/mine.gd")
const SPEED := 42.0

var cooldown := 1.5
var _side := 1.0
var _mines: Array = []


func _init() -> void:
	hp = 3.0
	texture = TEX
	frames = 2
	anim_fps = 8.0
	radius = 6.0


func _ready() -> void:
	super._ready()
	_side = [-1.0, 1.0].pick_random()
	cooldown = randf_range(1.0, 2.0)


func think(delta: float) -> void:
	if player == null:
		return
	var d := player.position - position
	velocity = Vector2(_side, clampf(d.y / 40.0, -1.0, 1.0) * 0.35) * SPEED
	if get_slide_collision_count() > 0 or (absf(d.x) > 80.0 and signf(d.x) != _side):
		_side = -_side                        # narazil, nebo už je moc daleko od robota
	cooldown -= delta
	if cooldown <= 0.0:
		cooldown = 2.2 / level_speed
		_mines = _mines.filter(func(m): return is_instance_valid(m))
		if _mines.size() < 3 and room:
			var m := MINE.new()
			m.position = position
			room.add_child.call_deferred(m)
			_mines.append(m)
			Sfx.play("blip", -8.0)
