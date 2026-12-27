extends CharacterBody2D

const SPEED := 300.0
const JUMP_VELOCITY := -560.0
const GRAVITY := 1450.0
var health := 3
var touch_axis := 0.0
var is_attacking := false
var attack_timer := 0.0
var invulnerable := 0.0
var facing := 1.0

func _ready() -> void:
    var collision := CollisionShape2D.new()
    var shape := CapsuleShape2D.new()
    shape.radius = 19
    shape.height = 58
    collision.shape = shape
    collision.position = Vector2(0,-29)
    add_child(collision)

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y += GRAVITY*delta
    var axis := Input.get_axis("ui_left","ui_right")
    if touch_axis != 0:
        axis = touch_axis
    if Input.is_key_pressed(KEY_A):
        axis = -1
    elif Input.is_key_pressed(KEY_D):
        axis = 1
    velocity.x = axis*SPEED
    if axis != 0:
        facing = sign(axis)
    if (Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_W) or Input.is_action_just_pressed("ui_accept")) and is_on_floor():
        velocity.y = JUMP_VELOCITY
    if Input.is_key_pressed(KEY_E):
        request_attack()
    if attack_timer > 0:
        attack_timer -= delta
        is_attacking = attack_timer > 0
    if invulnerable > 0:
        invulnerable -= delta
    move_and_slide()
    queue_redraw()

func set_touch_axis(value: float) -> void:
    touch_axis = value

func request_jump() -> void:
    if is_on_floor():
        velocity.y = JUMP_VELOCITY

func request_attack() -> void:
    if attack_timer <= 0:
        attack_timer = 0.28
        is_attacking = true

func take_damage() -> void:
    if invulnerable > 0:
        return
    health -= 1
    invulnerable = 1.2
    velocity.x = -facing*260
    velocity.y = -220
    if health <= 0:
        global_position = Vector2(120,520)
        health = 3
    queue_redraw()

func _draw() -> void:
    if invulnerable > 0 and int(Time.get_ticks_msec()/100)%2 == 0:
        return
    draw_rect(Rect2(-15,-42,30,29),Color("#3978bd"))
    draw_circle(Vector2(0,-55),17,Color("#ffd2a6"))
    draw_arc(Vector2(0,-58),17,PI,TAU,16,Color("#593b2d"),8)
    draw_circle(Vector2(-6,-56),2.5,Color("#26364a"))
    draw_circle(Vector2(6,-56),2.5,Color("#26364a"))
    draw_line(Vector2(-9,-46),Vector2(9,-46),Color("#a64d45"),2)
    draw_rect(Rect2(-22,-39,9,24),Color("#d85d48"))
    draw_line(Vector2(-8,-13),Vector2(-12,0),Color("#283c59"),7)
    draw_line(Vector2(8,-13),Vector2(12,0),Color("#283c59"),7)
    if is_attacking:
        draw_arc(Vector2(31*facing,-27),25,-1.2,1.2,12,Color("#f4c56b"),7)
