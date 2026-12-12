extends Node2D

const PLAYER_SCENE := preload("res://scenes/player/player.tscn")
const PEDESTRIAN_SCENE := preload("res://scenes/npcs/pedestrian.tscn")

var player: CharacterBody2D
var clock_label: Label
var dialogue_label: Label
var phone_panel: PanelContainer
var world_minutes: float = 8.0 * 60.0
var dialogue_timer: Timer

func _ready() -> void:
    randomize()
    _build_world()
    _add_building_collisions()
    _spawn_player()
    _spawn_pedestrians()
    _build_hud()
    _update_clock()

func _process(delta: float) -> void:
    world_minutes = fmod(world_minutes + delta * 6.0, 24.0 * 60.0)
    _update_clock()

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("phone"):
        phone_panel.visible = not phone_panel.visible
        get_viewport().set_input_as_handled()

func _update_clock() -> void:
    if not is_instance_valid(clock_label):
        return
    var total := int(world_minutes)
    clock_label.text = "%02d:%02d" % [int(total / 60), total % 60]

func _draw() -> void:
    draw_rect(Rect2(0, 0, 1560, 900), Color("#567b55"))
    # Park
    draw_rect(Rect2(55, 55, 360, 215), Color("#6f9861"))
    draw_rect(Rect2(75, 75, 320, 175), Color("#83a96e"))
    # Main road and cross street
    draw_rect(Rect2(0, 350, 1560, 150), Color("#45494b"))
    draw_rect(Rect2(620, 0, 150, 900), Color("#45494b"))
    # Sidewalks
    draw_rect(Rect2(0, 330, 1560, 20), Color("#b7ad91"))
    draw_rect(Rect2(0, 500, 1560, 20), Color("#b7ad91"))
    draw_rect(Rect2(600, 0, 20, 900), Color("#b7ad91"))
    draw_rect(Rect2(770, 0, 20, 900), Color("#b7ad91"))
    # Road markings
    for x in range(20, 1560, 90):
        draw_rect(Rect2(x, 422, 42, 4), Color("#e6d9a8"))
    for y in range(20, 900, 90):
        draw_rect(Rect2(692, y, 4, 42), Color("#e6d9a8"))
    # Park paths
    draw_rect(Rect2(205, 55, 22, 215), Color("#c4b995"))
    draw_rect(Rect2(75, 155, 320, 18), Color("#c4b995"))
    draw_rect(Rect2(135, 115, 34, 8), Color("#604a36"))
    draw_rect(Rect2(300, 205, 34, 8), Color("#604a36"))
    # Building blocks
    _draw_building(Rect2(95, 575, 230, 190), Color("#a96e58"), "REED APARTMENTS")
    _draw_building(Rect2(865, 85, 250, 190), Color("#8e8d80"), "CORNER STORE")
    _draw_building(Rect2(1180, 565, 260, 205), Color("#8c6655"), "COMMUNITY HALL")
    _draw_building(Rect2(900, 600, 190, 145), Color("#9b9b87"), "LAUNDROMAT")
    # Trees
    var tree_positions := [
        Vector2(90, 90), Vector2(360, 95), Vector2(110, 230),
        Vector2(365, 230), Vector2(500, 610), Vector2(520, 690),
        Vector2(1480, 160), Vector2(1480, 820)
    ]
    for p in tree_positions:
        draw_rect(Rect2(p + Vector2(-9, 3), Vector2(20, 5)), Color("#354c37"))
        draw_rect(Rect2(p + Vector2(-10, -10), Vector2(20, 20)), Color("#315c3c"))
        draw_rect(Rect2(p + Vector2(-5, -9), Vector2(10, 10)), Color("#4c8050"))

func _draw_building(rect: Rect2, wall_color: Color, sign_text: String) -> void:
    draw_rect(rect.grow(7), Color("#3d403b"))
    draw_rect(rect, wall_color)
    draw_rect(Rect2(rect.position.x + 12, rect.position.y + 12, rect.size.x - 24, 24), Color("#514b43"))
    draw_rect(Rect2(rect.position.x + 20, rect.position.y + 54, 36, 42), Color("#8fc0c2"))
    draw_rect(Rect2(rect.position.x + rect.size.x - 56, rect.position.y + 54, 36, 42), Color("#8fc0c2"))
    draw_rect(Rect2(rect.position.x + rect.size.x / 2 - 18, rect.end.y - 48, 36, 48), Color("#493b32"))
    draw_string(ThemeDB.fallback_font, Vector2(rect.position.x + 17, rect.position.y + 29), sign_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color.WHITE)

func _build_world() -> void:
    queue_redraw()

func _add_building_collisions() -> void:
    _add_solid_rect(Rect2(95, 575, 230, 190))
    _add_solid_rect(Rect2(865, 85, 250, 190))
    _add_solid_rect(Rect2(1180, 565, 260, 205))
    _add_solid_rect(Rect2(900, 600, 190, 145))
    # Tree trunks
    for p in [Vector2(90, 90), Vector2(360, 95), Vector2(110, 230), Vector2(365, 230)]:
        _add_solid_rect(Rect2(p + Vector2(-5, -5), Vector2(10, 10)))

func _add_solid_rect(rect: Rect2) -> void:
    var body := StaticBody2D.new()
    body.collision_layer = 1
    body.collision_mask = 0
    body.position = rect.position + rect.size / 2.0
    var shape_node := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = rect.size
    shape_node.shape = shape
    body.add_child(shape_node)
    add_child(body)

func _spawn_player() -> void:
    player = PLAYER_SCENE.instantiate()
    player.position = Vector2(470, 430)
    add_child(player)
    player.connect("interaction_text", _show_dialogue)

func _spawn_pedestrians() -> void:
    var names := [
        "Marcus Reed", "Tanya Brooks", "Eddie Cole", "Nina Price",
        "Darren Mills", "Keisha Ward", "Leon Hayes", "Maya Ellis", "Andre King"
    ]
    var positions := [
        Vector2(170, 300), Vector2(300, 285), Vector2(470, 560),
        Vector2(850, 300), Vector2(1030, 320), Vector2(1240, 470),
        Vector2(1370, 535), Vector2(450, 740), Vector2(830, 710)
    ]
    for i in range(positions.size()):
        var npc = PEDESTRIAN_SCENE.instantiate()
        npc.position = positions[i]
        npc.set("character_name", names[i])
        add_child(npc)

func _build_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)

    var panel := PanelContainer.new()
    panel.position = Vector2(14, 14)
    layer.add_child(panel)
    var box := VBoxContainer.new()
    panel.add_child(box)

    var title := Label.new()
    title.text = "WESTBRIDGE  /  EASTBRIDGE"
    title.add_theme_font_size_override("font_size", 16)
    box.add_child(title)

    clock_label = Label.new()
    box.add_child(clock_label)

    var help := Label.new()
    help.text = "WASD / ARROWS  MOVE     E  TALK     Q  PHONE"
    help.add_theme_font_size_override("font_size", 11)
    box.add_child(help)

    var money := Label.new()
    money.text = "CASH  $100     FACTION  NONE"
    box.add_child(money)

    dialogue_label = Label.new()
    dialogue_label.text = "Welcome to Eastbridge."
    dialogue_label.position = Vector2(14, 470)
    dialogue_label.custom_minimum_size = Vector2(620, 42)
    dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    layer.add_child(dialogue_label)

    phone_panel = PanelContainer.new()
    phone_panel.position = Vector2(700, 14)
    phone_panel.custom_minimum_size = Vector2(240, 190)
    phone_panel.visible = false
    layer.add_child(phone_panel)

    var phone_box := VBoxContainer.new()
    phone_panel.add_child(phone_box)
    var phone_title := Label.new()
    phone_title.text = "WESTBRIDGE PHONE"
    phone_title.add_theme_font_size_override("font_size", 15)
    phone_box.add_child(phone_title)
    var activity_title := Label.new()
    activity_title.text = "TODAY'S NOTICES"
    phone_box.add_child(activity_title)
    var activity_1 := Label.new()
    activity_1.text = "10:00  Meet a neighbor"
    phone_box.add_child(activity_1)
    var activity_2 := Label.new()
    activity_2.text = "14:30  Community court"
    phone_box.add_child(activity_2)
    var activity_3 := Label.new()
    activity_3.text = "18:00  Eastbridge gathering"
    phone_box.add_child(activity_3)
    var phone_hint := Label.new()
    phone_hint.text = "Press Q to close"
    phone_box.add_child(phone_hint)

    dialogue_timer = Timer.new()
    dialogue_timer.one_shot = true
    dialogue_timer.wait_time = 5.0
    dialogue_timer.timeout.connect(_clear_dialogue)
    add_child(dialogue_timer)

func _show_dialogue(message: String) -> void:
    dialogue_label.text = message
    dialogue_timer.start()

func _clear_dialogue() -> void:
    dialogue_label.text = ""
