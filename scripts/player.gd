extends CharacterBody2D
class_name WuxiaPlayer

signal attack_requested(damage: int, reach: float)

const SPEED := 290.0
const JUMP_VELOCITY := -510.0
const GRAVITY := 1250.0

var facing := 1
var health := 100
var max_health := 100
var cooldown := 0.0
var blocking := false
var swing := 0.0

func _ready() -> void:
	var shape := CapsuleShape2D.new()
	shape.radius = 15
	shape.height = 74
	var collision := CollisionShape2D.new()
	collision.shape = shape
	collision.position.y = -37
	add_child(collision)

func _physics_process(delta: float) -> void:
	cooldown = maxf(0.0, cooldown - delta)
	swing = maxf(0.0, swing - delta)
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = JUMP_VELOCITY

	var axis := Input.get_axis("move_left", "move_right")
	blocking = Input.is_action_pressed("block")
	if axis != 0:
		facing = 1 if axis > 0 else -1
	velocity.x = axis * SPEED * (0.35 if blocking else 1.0)

	if Input.is_action_just_pressed("attack") and cooldown <= 0:
		cooldown = 0.34
		swing = 0.16
		attack_requested.emit(18, 95.0)
	elif Input.is_action_just_pressed("heavy_attack") and cooldown <= 0:
		cooldown = 0.72
		swing = 0.28
		attack_requested.emit(34, 120.0)

	move_and_slide()
	queue_redraw()

func take_damage(amount: int) -> void:
	health = maxi(0, health - (int(ceil(amount * 0.2)) if blocking else amount))

func _draw() -> void:
	draw_ellipse(Vector2(0, -2), Vector2(20, 7), Color(0,0,0,0.22))
	draw_polygon(PackedVector2Array([Vector2(-13,-62),Vector2(13,-62),Vector2(19,-18),Vector2(-19,-18)]), PackedColorArray([Color("#344f49")]))
	draw_circle(Vector2(0,-76), 12, Color("#d1a27d"))
	draw_rect(Rect2(-12,-87,24,6), Color("#242725"))
	draw_line(Vector2(-6,-19),Vector2(-9,0),Color("#242a28"),7)
	draw_line(Vector2(7,-19),Vector2(10,0),Color("#242a28"),7)
	if swing > 0:
		draw_line(Vector2(12*facing,-49),Vector2(78*facing,-58),Color("#e7e0c8"),5)
	if blocking:
		draw_arc(Vector2(18*facing,-42),34,-1.2,1.2,18,Color("#9db6a5"),3)
