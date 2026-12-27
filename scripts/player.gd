extends CharacterBody2D

const SPEED := 300.0
const JUMP_VELOCITY := -560.0
const GRAVITY := 1450.0
const PencilScript = preload("res://scripts/pencil.gd")

var health := 3
var touch_axis := 0.0
var touch_climb_axis := 0.0
var on_ladder := false
const CLIMB_SPEED := 220.0
const DASH_SPEED := 900.0
const DASH_DURATION := 0.18
const DASH_COOLDOWN := 0.9
var dash_timer := 0.0
var dash_cooldown := 0.0
var _shift_was_down := false
var is_attacking := false
var attack_timer := 0.0
var throw_cooldown := 0.0
var invulnerable := 0.0
var facing := 1.0
var walk_phase := 0.0
var gender := "boy"
var _q_was_down := false
var throwable_index := 0
var throwable_names := ["Карандаш", "Ластик", "Линейка"]

func _ready() -> void:
    var collision := CollisionShape2D.new()
    var shape := CapsuleShape2D.new()
    shape.radius = 19
    shape.height = 58
    collision.shape = shape
    collision.position = Vector2(0,-29)
    add_child(collision)
    var ladder_detector := Area2D.new()
    ladder_detector.name = "LadderDetector"
    ladder_detector.position = Vector2(0, -29)
    var detector_shape := CollisionShape2D.new()
    var detector_rect := RectangleShape2D.new()
    detector_rect.size = Vector2(48, 68)
    detector_shape.shape = detector_rect
    ladder_detector.add_child(detector_shape)
    add_child(ladder_detector)

func set_gender(value: String) -> void:
    gender = value
    queue_redraw()

func _physics_process(delta: float) -> void:
    var detector := get_node_or_null("LadderDetector") as Area2D
    var touching_ladder := false
    if detector:
        for area in detector.get_overlapping_areas():
            if area.is_in_group("ladders"):
                touching_ladder = true
                break
    on_ladder = touching_ladder

    var climb_axis := Input.get_axis("ui_up", "ui_down")
    if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
        climb_axis = -1
    elif Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
        climb_axis = 1
    if touch_climb_axis != 0:
        climb_axis = touch_climb_axis

    if on_ladder and climb_axis != 0:
        velocity.y = climb_axis * CLIMB_SPEED
    elif on_ladder:
        velocity.y = 0
    elif not is_on_floor():
        velocity.y += GRAVITY*delta
    var axis := Input.get_axis("ui_left","ui_right")
    if touch_axis != 0:
        axis = touch_axis
    if Input.is_key_pressed(KEY_A):
        axis = -1
    elif Input.is_key_pressed(KEY_D):
        axis = 1
    if axis != 0:
        facing = sign(axis)
    var shift_down := Input.is_key_pressed(KEY_SHIFT)
    if shift_down and not _shift_was_down:
        request_dash()
    _shift_was_down = shift_down
    if dash_timer > 0:
        dash_timer = maxf(0.0, dash_timer - delta)
        velocity.x = facing * DASH_SPEED
    else:
        velocity.x = axis*SPEED
    if dash_cooldown > 0:
        dash_cooldown = maxf(0.0, dash_cooldown - delta)
    if (Input.is_key_pressed(KEY_SPACE) or Input.is_action_just_pressed("ui_accept")) and is_on_floor() and not on_ladder:
        velocity.y = JUMP_VELOCITY
    if Input.is_action_just_pressed("ui_page_up") or Input.is_key_pressed(KEY_Q):
        if not Input.is_key_pressed(KEY_Q) or not _q_was_down:
            throwable_index = (throwable_index + 1) % throwable_names.size()
    _q_was_down = Input.is_key_pressed(KEY_Q)
    if Input.is_key_pressed(KEY_F) and throw_cooldown <= 0:
        throw_pencil()
    if Input.is_key_pressed(KEY_E):
        request_attack()
    if attack_timer > 0:
        attack_timer -= delta
        is_attacking = attack_timer > 0
    if throw_cooldown > 0:
        throw_cooldown -= delta
    if invulnerable > 0:
        invulnerable -= delta
    move_and_slide()
    if abs(velocity.x) > 10 or (on_ladder and abs(velocity.y) > 10):
        walk_phase += delta * 12.0
    queue_redraw()

func set_touch_axis(value: float) -> void:
    touch_axis = value

func set_touch_climb_axis(value: float) -> void:
    touch_climb_axis = value

func request_jump() -> void:
    if on_ladder:
        velocity.y = -CLIMB_SPEED
    elif is_on_floor():
        velocity.y = JUMP_VELOCITY

func request_dash() -> void:
    if dash_cooldown > 0:
        return
    dash_timer = DASH_DURATION
    dash_cooldown = DASH_COOLDOWN
    if touch_axis != 0:
        facing = sign(touch_axis)
    elif Input.is_key_pressed(KEY_A):
        facing = -1.0
    elif Input.is_key_pressed(KEY_D):
        facing = 1.0

func request_attack() -> void:
    if attack_timer > 0.0:
        return
    attack_timer = 0.32
    is_attacking = true
    for rival in get_tree().get_nodes_in_group("rivals"):
        if not is_instance_valid(rival):
            continue
        var distance: float = global_position.distance_to(rival.global_position)
        var direction: float = sign(rival.global_position.x - global_position.x)
        if distance <= 105.0 and (direction == facing or absf(rival.global_position.y - global_position.y) > 35.0):
            if rival.has_method("take_hit"):
                rival.take_hit(1)

func throw_pencil() -> void:
    if throw_cooldown > 0:
        return
    throw_cooldown = 0.55
    var pencil := Area2D.new()
    pencil.set_script(PencilScript)
    get_tree().current_scene.add_child(pencil)
    pencil.global_position = global_position + Vector2(30*facing,-34)
    pencil.set_kind(throwable_index)
    pencil.launch(facing)

func throwable_name() -> String:
    return throwable_names[throwable_index]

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
    var shirt := Color("#3978bd") if gender == "boy" else Color("#c45b9b")
    var shirt_shadow := Color("#24517f") if gender == "boy" else Color("#8e3f70")
    var hair := Color("#593b2d") if gender == "boy" else Color("#493044")
    # Мягкая тень под ногами добавляет объём.
    draw_circle(Vector2(0, 3), 15, Color(0.12, 0.17, 0.2, 0.22))
    var moving: bool = absf(velocity.x) > 10.0 or (on_ladder and absf(velocity.y) > 10.0)
    if dash_timer > 0:
        draw_arc(Vector2(-12*facing,-25),25,-0.8,0.8,12,Color("#fff0a6"),5)
    var stride := sin(walk_phase) * 11.0 if moving else 0.0
    var bob: float = absf(sin(walk_phase * 2.0)) * 2.0 if moving else 0.0
    draw_rect(Rect2(-15,-42-bob,30,29),shirt)
    draw_rect(Rect2(-15,-42-bob,5,29),shirt_shadow)
    draw_line(Vector2(-12,-37-bob),Vector2(12,-37-bob),Color("#ffffff",0.55),2)
    draw_circle(Vector2(0,-55-bob),17,Color("#ffd2a6"))
    draw_arc(Vector2(0,-58-bob),17,PI,TAU,16,hair,8)
    draw_arc(Vector2(0,-57-bob),15,PI + 0.25,PI + 2.6,12,hair,5)
    draw_circle(Vector2(-6,-56-bob),2.5,Color("#26364a"))
    draw_circle(Vector2(6,-56-bob),2.5,Color("#26364a"))
    draw_line(Vector2(-9,-46-bob),Vector2(9,-46-bob),Color("#a64d45"),2)
    draw_rect(Rect2(-22,-39-bob,9,24),Color("#d85d48"))
    draw_rect(Rect2(-18,-39-bob,4,19),Color("#8d3e35"))
    draw_line(Vector2(9,-39-bob),Vector2(4,-17-bob),Color("#d7c7a0"),3)
    # Руки двигаются в противофазе с ногами.
    draw_line(Vector2(-13,-36-bob),Vector2(-20-stride*0.55,-20),Color("#ffd2a6"),6)
    draw_line(Vector2(13,-36-bob),Vector2(20+stride*0.55,-20),Color("#ffd2a6"),6)
    # Ноги поочерёдно выносятся вперёд при ходьбе.
    draw_line(Vector2(-7,-14-bob),Vector2(-8-stride,-1),Color("#283c59"),7)
    draw_line(Vector2(7,-14-bob),Vector2(8+stride,-1),Color("#283c59"),7)
    draw_line(Vector2(-8-stride,-1),Vector2(-11-stride,1),Color("#202c3b"),5)
    draw_line(Vector2(8+stride,-1),Vector2(11+stride,1),Color("#202c3b"),5)
    if gender == "girl":
        draw_circle(Vector2(-15,-54),7,hair)
        draw_circle(Vector2(15,-54),7,hair)
    if is_attacking:
        draw_arc(Vector2(31*facing,-27),25,-1.2,1.2,12,Color("#f4c56b"),7)
