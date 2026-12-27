extends Area2D

var direction := 1.0
var speed := 720.0
var lifetime := 2.4
var item_kind := 0
var damage := 1
var exploding := false
var explosion_timer := 0.0
const EXPLOSION_RADIUS := 118.0

func _ready() -> void:
    collision_layer = 0
    collision_mask = 1
    var collision := CollisionShape2D.new()
    var shape := CircleShape2D.new()
    shape.radius = 9
    collision.shape = shape
    add_child(collision)
    body_entered.connect(_on_body_entered)
    queue_redraw()

func set_kind(value: int) -> void:
    item_kind = clampi(value, 0, 2)
    if item_kind == 1:
        speed = 570.0
        damage = 1
    elif item_kind == 2:
        speed = 850.0
        damage = 2
    else:
        speed = 720.0
        damage = 1
    queue_redraw()

func launch(value: float) -> void:
    direction = value

func _physics_process(delta: float) -> void:
    if exploding:
        explosion_timer -= delta
        if explosion_timer <= 0.0:
            queue_free()
        queue_redraw()
        return
    global_position.x += direction*speed*delta
    lifetime -= delta
    if lifetime <= 0:
        if item_kind == 0:
            _explode()
        else:
            queue_free()
    queue_redraw()

func _on_body_entered(body: Node2D) -> void:
    if exploding:
        return
    if item_kind == 0:
        _explode()
    else:
        if body.has_method("take_hit"):
            body.take_hit(damage)
        queue_free()

func _explode() -> void:
    if exploding:
        return
    exploding = true
    speed = 0.0
    explosion_timer = 0.22
    set_deferred("monitoring", false)
    var collision := get_node_or_null("CollisionShape2D") as CollisionShape2D
    if collision:
        collision.set_deferred("disabled", true)
    for enemy in get_tree().get_nodes_in_group("enemies"):
        if is_instance_valid(enemy) and enemy is Node2D:
            if global_position.distance_to(enemy.global_position) <= EXPLOSION_RADIUS and enemy.has_method("take_hit"):
                enemy.take_hit(3)
    queue_redraw()

func _draw() -> void:
    if exploding:
        var progress := 1.0 - explosion_timer / 0.22
        var radius := lerpf(12.0, EXPLOSION_RADIUS, progress)
        draw_circle(Vector2.ZERO, radius, Color(1.0, 0.55, 0.12, 0.25))
        draw_arc(Vector2.ZERO, radius, 0, TAU, 40, Color("#ffdf70"), 8)
        draw_arc(Vector2.ZERO, radius * 0.65, 0, TAU, 32, Color("#ff7138"), 5)
        for i in range(8):
            var angle := TAU * float(i) / 8.0
            var ray := Vector2(cos(angle), sin(angle))
            draw_line(ray * radius * 0.45, ray * (radius + 12), Color("#fff1a8"), 4)
        return
    if item_kind == 0:
        draw_line(Vector2(-15,0),Vector2(12,0),Color("#f4c542"),7)
        draw_line(Vector2(12,0),Vector2(19,0),Color("#e97870"),7)
        draw_colored_polygon(PackedVector2Array([Vector2(-19,0),Vector2(-11,-5),Vector2(-11,5)]),Color("#d7c3a2"))
    elif item_kind == 1:
        draw_rect(Rect2(-13,-7,26,14),Color("#f18d9b"))
        draw_rect(Rect2(-8,-4,16,3),Color("#ffd6dc"))
    else:
        draw_rect(Rect2(-19,-4,38,8),Color("#f4d45c"))
        for mark in range(5):
            draw_line(Vector2(-13+mark*6,-4),Vector2(-13+mark*6,-1),Color("#725b30"),1)
