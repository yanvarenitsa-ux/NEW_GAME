extends Node2D

const PlayerScript = preload("res://scripts/player.gd")
const CompanionScript = preload("res://scripts/companion.gd")
const TeacherScript = preload("res://scripts/teacher.gd")
const BadGradeScript = preload("res://scripts/bad_grade.gd")
const RivalScript = preload("res://scripts/rival.gd")
const WORLD_WIDTH := 8500.0
const FLOOR_Y := 610.0

var player: CharacterBody2D
var teachers: Array[CharacterBody2D] = []
var boss: CharacterBody2D
var bosses: Array[CharacterBody2D] = []
var classmates: Array[Node2D] = []
var summon_cooldown := 0.0
var grades := 0
var game_started := false
var menu_layer: CanvasLayer
var hud_layer: CanvasLayer
var mobile_layer: CanvasLayer
var grade_positions := [Vector2(470, 520), Vector2(760, 420), Vector2(1120, 520), Vector2(1510, 420), Vector2(1900, 520), Vector2(2240, 420)]
var collected: Array[bool] = []
var selected_gender := "boy"

func _ready() -> void:
    for i in grade_positions.size():
        collected.append(false)
    _build_world()
    _build_menu()

func _build_world() -> void:
    var sky := Polygon2D.new()
    sky.polygon = PackedVector2Array([Vector2(-1000,-100),Vector2(WORLD_WIDTH+1000,-100),Vector2(WORLD_WIDTH+1000,720),Vector2(-1000,720)])
    sky.color = Color("#a9cfe0")
    sky.z_index = -10
    add_child(sky)
    _make_cloud(Vector2(220,145),1.0)
    _make_cloud(Vector2(850,115),0.75)
    _make_cloud(Vector2(1660,155),1.1)
    var sun := Polygon2D.new()
    var sun_points := PackedVector2Array()
    for i in range(32):
        var angle := TAU * float(i) / 32.0
        sun_points.append(Vector2(cos(angle), sin(angle)) * 42)
    sun.polygon = sun_points
    sun.position = Vector2(1120,105)
    sun.color = Color("#ffe5a1")
    sun.z_index = -8
    add_child(sun)
    for i in range(15):
        var building := Polygon2D.new()
        var x := float(i) * 190.0 - 50
        building.polygon = PackedVector2Array([Vector2(x,470),Vector2(x+25,390),Vector2(x+155,390),Vector2(x+180,470)])
        building.color = Color("#738f91") if i % 2 == 0 else Color("#849fa0")
        building.z_index = -5
        add_child(building)
        for row in range(2):
            for col in range(3):
                var window := ColorRect.new()
                window.position = Vector2(x + 43 + col * 39, 408 + row * 28)
                window.size = Vector2(23, 16)
                window.color = Color("#d9e8df")
                window.z_index = -4
                add_child(window)
                var window_glint := ColorRect.new()
                window_glint.position = window.position + Vector2(3, 2)
                window_glint.size = Vector2(5, 11)
                window_glint.color = Color("#ffffff")
                window_glint.z_index = -3
                add_child(window_glint)
    _make_platform(Vector2(WORLD_WIDTH/2.0,FLOOR_Y+45),Vector2(WORLD_WIDTH,90),Color("#e8a65d"))
    var boss_zone := ColorRect.new()
    boss_zone.position = Vector2(2700, 170)
    boss_zone.size = Vector2(1080, 390)
    boss_zone.color = Color("#59465f")
    boss_zone.z_index = -6
    add_child(boss_zone)
    var boss_title := Label.new()
    boss_title.text = "ФИНАЛЬНЫЙ УРОВЕНЬ — БИТВА С ДИРЕКТОРОМ!"
    boss_title.position = Vector2(2820, 210)
    boss_title.size = Vector2(900, 55)
    boss_title.add_theme_font_size_override("font_size", 30)
    boss_title.add_theme_color_override("font_color", Color("#ffe28a"))
    boss_title.z_index = -4
    add_child(boss_title)
    # Новые тематические миры после школьного уровня.
    var world_regions := [
        [3800.0, 170.0, 1500.0, 390.0, Color("#527b54"), "МИР 2 — ЗАЧАРОВАННЫЙ ЛЕС"],
        [5300.0, 170.0, 1500.0, 390.0, Color("#5b83a8"), "МИР 3 — ЛЕДЯНОЙ ЗАМОК"],
        [6800.0, 170.0, 1700.0, 390.0, Color("#9b5942"), "МИР 4 — ВУЛКАН ДРАКОНОВ"]
    ]
    for region in world_regions:
        var region_bg := ColorRect.new()
        region_bg.position = Vector2(region[0], region[1])
        region_bg.size = Vector2(region[2], region[3])
        region_bg.color = region[4]
        region_bg.z_index = -6
        add_child(region_bg)
        var region_title := Label.new()
        region_title.text = region[5]
        region_title.position = Vector2(region[0] + 90.0, region[1] + 30.0)
        region_title.size = Vector2(region[2] - 100.0, 55)
        region_title.add_theme_font_size_override("font_size", 30)
        region_title.add_theme_color_override("font_color", Color("#fff0b0"))
        region_title.z_index = -4
        add_child(region_title)
    for data in [[650,485,230],[1030,390,250],[1450,485,250],[1850,390,260],[2250,485,240],[2860,485,260],[3300,450,360],[4100,485,260],[4700,450,360],[5300,485,260],[6000,450,360],[6600,485,260],[7350,450,360],[8100,450,420]]:
        _make_platform(Vector2(data[0],data[1]),Vector2(data[2],24),Color("#f4c56b"))
    for data in [[650,545],[1030,450],[1450,545],[1850,450],[2860,545],[3300,510],[4100,545],[4700,510],[5300,545],[6000,510],[6600,545],[7350,510],[8100,510]]:
        _make_ladder(Vector2(data[0],data[1]),120)
    player = CharacterBody2D.new()
    player.name = "Player"
    player.set_script(PlayerScript)
    player.position = Vector2(120,520)
    add_child(player)
    _make_teacher("physics", Vector2(900,545))
    _make_teacher("math", Vector2(1580,545))
    _make_teacher("craft", Vector2(2240,545))
    _make_teacher("boss", Vector2(3300,390))
    _make_teacher("boss_forest", Vector2(4700,390))
    _make_teacher("boss_ice", Vector2(6000,390))
    _make_teacher("boss_volcano", Vector2(8100,390))
    _make_rival("Спорткласс", Vector2(1250,545), Color("#e66b55"))
    _make_rival("Ботаники", Vector2(2050,545), Color("#5b9b70"))
    _make_rival("Лесной отряд", Vector2(4300,545), Color("#7d9d4c"))
    _make_rival("Ледяной класс", Vector2(5600,545), Color("#6caed8"))
    _make_rival("Огненный класс", Vector2(7600,545), Color("#d96b3d"))
    _make_bad_grade(Vector2(590,530))
    _make_bad_grade(Vector2(1320,530))
    _make_bad_grade(Vector2(2020,530))
    var camera := Camera2D.new()
    camera.position_smoothing_enabled = true
    camera.position_smoothing_speed = 5.0
    camera.limit_left = 0
    camera.limit_right = int(WORLD_WIDTH)
    camera.limit_top = 0
    camera.limit_bottom = 720
    player.add_child(camera)
    camera.enabled = true

func _make_cloud(pos: Vector2, scale_factor: float) -> void:
    var cloud := Node2D.new()
    cloud.position = pos
    cloud.scale = Vector2.ONE * scale_factor
    cloud.z_index = -7
    for part in [[Vector2(-28, 4), 22.0], [Vector2(0, -8), 29.0], [Vector2(29, 5), 21.0]]:
        var puff := Polygon2D.new()
        var points := PackedVector2Array()
        for i in range(20):
            var angle := TAU * float(i) / 20.0
            points.append(Vector2(cos(angle), sin(angle)) * part[1])
        puff.polygon = points
        puff.position = part[0]
        puff.color = Color("#edf4f0")
        cloud.add_child(puff)
    add_child(cloud)

func _make_teacher(kind: String, pos: Vector2) -> void:
    var enemy := CharacterBody2D.new()
    enemy.name = kind.capitalize() + "Teacher"
    enemy.set_script(TeacherScript)
    enemy.teacher_type = kind
    enemy.target = player
    enemy.position = pos
    add_child(enemy)
    teachers.append(enemy)
    if kind.begins_with("boss"):
        bosses.append(enemy)
        boss = enemy

func _make_rival(rival_class: String, pos: Vector2, tint: Color) -> void:
    var rival := CharacterBody2D.new()
    rival.set_script(RivalScript)
    rival.set("rival_name", rival_class)
    rival.set("shirt_color", tint)
    rival.set("target", player)
    rival.position = pos
    add_child(rival)

func _make_bad_grade(pos: Vector2) -> void:
    var hazard := Area2D.new()
    hazard.set_script(BadGradeScript)
    hazard.position = pos
    add_child(hazard)

func _make_platform(pos: Vector2, dimensions: Vector2, tint: Color) -> void:
    var body := StaticBody2D.new()
    body.position = pos
    var visual := Polygon2D.new()
    visual.polygon = PackedVector2Array([Vector2(-dimensions.x/2,-dimensions.y/2),Vector2(dimensions.x/2,-dimensions.y/2),Vector2(dimensions.x/2,dimensions.y/2),Vector2(-dimensions.x/2,dimensions.y/2)])
    visual.color = tint
    body.add_child(visual)
    var top_edge := ColorRect.new()
    top_edge.position = Vector2(-dimensions.x / 2.0, -dimensions.y / 2.0)
    top_edge.size = Vector2(dimensions.x, 5)
    top_edge.color = Color("#ffe0a0")
    body.add_child(top_edge)
    var front_edge := ColorRect.new()
    front_edge.position = Vector2(-dimensions.x / 2.0, dimensions.y / 2.0 - 5)
    front_edge.size = Vector2(dimensions.x, 5)
    front_edge.color = Color("#a66d45")
    body.add_child(front_edge)
    var collision := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = dimensions
    collision.shape = shape
    body.add_child(collision)
    add_child(body)

func _make_ladder(pos: Vector2, height: float) -> void:
    var ladder := Node2D.new()
    ladder.position = pos
    var rails := Line2D.new()
    rails.points = PackedVector2Array([Vector2(-17,height/2),Vector2(-17,-height/2),Vector2(17,-height/2),Vector2(17,height/2)])
    rails.width = 7
    rails.default_color = Color("#9b6542")
    ladder.add_child(rails)
    for y in range(-int(height/2),int(height/2),22):
        var rung := Line2D.new()
        rung.points = PackedVector2Array([Vector2(-17,y),Vector2(17,y)])
        rung.width = 5
        rung.default_color = Color("#c58b58")
        ladder.add_child(rung)
    var ladder_area := Area2D.new()
    ladder_area.name = "LadderArea"
    ladder_area.add_to_group("ladders")
    var ladder_collision := CollisionShape2D.new()
    var ladder_shape := RectangleShape2D.new()
    ladder_shape.size = Vector2(48, height)
    ladder_collision.shape = ladder_shape
    ladder_area.add_child(ladder_collision)
    ladder.add_child(ladder_area)
    add_child(ladder)

func _build_menu() -> void:
    menu_layer = CanvasLayer.new()
    add_child(menu_layer)
    var panel := ColorRect.new()
    panel.color = Color(0.08,0.15,0.24,0.88)
    panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    menu_layer.add_child(panel)
    var title := Label.new()
    title.text = "ШКОЛЬНЫЙ ПОБЕГ"
    title.add_theme_font_size_override("font_size",64)
    title.add_theme_color_override("font_color",Color("#ffe28a"))
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.position = Vector2(0,145)
    title.size = Vector2(1280,90)
    panel.add_child(title)
    var subtitle := Label.new()
    subtitle.text = "Собери хорошие оценки и не попадись учителям!"
    subtitle.add_theme_font_size_override("font_size",25)
    subtitle.add_theme_color_override("font_color",Color.WHITE)
    subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    subtitle.position = Vector2(0,245)
    subtitle.size = Vector2(1280,45)
    panel.add_child(subtitle)
    var choose_label := Label.new()
    choose_label.text = "ВЫБЕРИ ПЕРСОНАЖА"
    choose_label.add_theme_font_size_override("font_size",22)
    choose_label.add_theme_color_override("font_color",Color.WHITE)
    choose_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    choose_label.position = Vector2(0,320)
    choose_label.size = Vector2(1280,35)
    panel.add_child(choose_label)
    var boy := Button.new()
    boy.text = "МАЛЬЧИК"
    boy.position = Vector2(410,370)
    boy.size = Vector2(210,62)
    boy.add_theme_font_size_override("font_size",24)
    panel.add_child(boy)
    var girl := Button.new()
    girl.text = "ДЕВОЧКА"
    girl.position = Vector2(660,370)
    girl.size = Vector2(210,62)
    girl.add_theme_font_size_override("font_size",24)
    panel.add_child(girl)
    boy.pressed.connect(func(): _select_gender("boy", boy, girl))
    girl.pressed.connect(func(): _select_gender("girl", boy, girl))
    _select_gender("boy", boy, girl)
    var play := Button.new()
    play.text = "ИГРАТЬ"
    play.position = Vector2(490,455)
    play.size = Vector2(300,70)
    play.add_theme_font_size_override("font_size",32)
    play.pressed.connect(_start_game)
    panel.add_child(play)
    var hint := Label.new()
    hint.text = "A / D — движение     ПРОБЕЛ — прыжок     F — бросить предмет     Q — сменить предмет     R — призвать друзей"
    hint.add_theme_font_size_override("font_size",18)
    hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    hint.position = Vector2(0,555)
    hint.size = Vector2(1280,40)
    panel.add_child(hint)

func _select_gender(gender: String, boy: Button, girl: Button) -> void:
    selected_gender = gender
    boy.modulate = Color("#ffe28a") if gender == "boy" else Color.WHITE
    girl.modulate = Color("#ffe28a") if gender == "girl" else Color.WHITE

func _start_game() -> void:
    game_started = true
    player.set_gender(selected_gender)
    menu_layer.queue_free()
    _build_hud()
    _build_mobile_controls()

func _build_hud() -> void:
    hud_layer = CanvasLayer.new()
    add_child(hud_layer)
    var label := Label.new()
    label.name = "Score"
    label.text = "⭐ Оценки: 0     ❤️ Жизни: 3"
    label.position = Vector2(24,18)
    label.add_theme_font_size_override("font_size",27)
    label.add_theme_color_override("font_color",Color("#26364a"))
    hud_layer.add_child(label)

func _build_mobile_controls() -> void:
    mobile_layer = CanvasLayer.new()
    mobile_layer.layer = 2
    add_child(mobile_layer)
    _mobile_button("◀",Vector2(35,575),"left")
    _mobile_button("▶",Vector2(125,575),"right")
    _mobile_button("▲",Vector2(1030,575),"jump")
    _mobile_button("▼",Vector2(1030,495),"down")
    _mobile_button("⚡",Vector2(1120,495),"dash")
    _mobile_button("✏",Vector2(1120,575),"throw")
    _mobile_button("🎒",Vector2(1210,575),"attack")
    _mobile_button("👥",Vector2(1210,495),"summon")

func _mobile_button(caption: String,pos: Vector2,action: String) -> void:
    var button := Button.new()
    button.text = caption
    button.position = pos
    button.size = Vector2(72,72)
    button.add_theme_font_size_override("font_size",28)
    mobile_layer.add_child(button)
    if action == "left":
        button.button_down.connect(func(): player.set_touch_axis(-1))
        button.button_up.connect(func(): player.set_touch_axis(0))
    elif action == "right":
        button.button_down.connect(func(): player.set_touch_axis(1))
        button.button_up.connect(func(): player.set_touch_axis(0))
    elif action == "jump":
        button.pressed.connect(func(): player.request_jump())
    elif action == "down":
        button.button_down.connect(func(): player.set_touch_climb_axis(1))
        button.button_up.connect(func(): player.set_touch_climb_axis(0))
    elif action == "dash":
        button.pressed.connect(func(): player.request_dash())
    elif action == "throw":
        button.pressed.connect(func(): player.throw_pencil())
    elif action == "summon":
        button.pressed.connect(_summon_classmates)
    else:
        button.pressed.connect(func(): player.request_attack())

func _process(delta: float) -> void:
    if not game_started:
        return
    summon_cooldown = maxf(0.0, summon_cooldown - delta)
    if Input.is_key_pressed(KEY_R) and summon_cooldown <= 0.0:
        _summon_classmates()
    for i in grade_positions.size():
        if not collected[i] and player.global_position.distance_to(grade_positions[i]) < 48:
            collected[i] = true
            grades += 1
            _update_hud()
    _update_hud()
    if player.global_position.x > WORLD_WIDTH-60 and _all_bosses_defeated():
        _show_finish()

func _update_hud() -> void:
    var label := hud_layer.get_node_or_null("Score") as Label
    if label:
        var remaining_bosses := 0
        for enemy in bosses:
            if is_instance_valid(enemy):
                remaining_bosses += 1
        label.text = "⭐ Оценки: %d     ❤️ Жизни: %d     Предмет: %s (Q)     👑 Боссы: %d/%d     👥 R — призыв" % [grades,player.health,player.throwable_name(),remaining_bosses,bosses.size()]

func _all_bosses_defeated() -> bool:
    for enemy in bosses:
        if is_instance_valid(enemy):
            return false
    return true

func _summon_classmates() -> void:
    if summon_cooldown > 0.0 or not game_started:
        return
    summon_cooldown = 12.0
    var active_count := 0
    for friend in classmates:
        if is_instance_valid(friend):
            active_count += 1
    if active_count >= 3:
        return
    var offsets := [Vector2(-55, 0), Vector2(55, 0), Vector2(0, -35)]
    for i in range(3 - active_count):
        var friend := Node2D.new()
        friend.set_script(CompanionScript)
        friend.set("target", player)
        friend.set("follow_offset", offsets[(active_count + i) % offsets.size()])
        friend.position = player.global_position + offsets[(active_count + i) % offsets.size()]
        add_child(friend)
        classmates.append(friend)

func _show_finish() -> void:
    game_started = false
    var panel := ColorRect.new()
    panel.color = Color(0.08,0.15,0.24,0.9)
    panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    hud_layer.add_child(panel)
    var message := Label.new()
    message.text = "УРА! ТЫ ДОБРАЛСЯ ДО СВОБОДЫ!\nСобрано хороших оценок: %d" % grades
    message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    message.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    message.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    message.add_theme_font_size_override("font_size",38)
    panel.add_child(message)
