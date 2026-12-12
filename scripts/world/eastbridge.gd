extends Node2D

const PLAYER_SCENE := preload("res://scenes/player/player.tscn")
const PEDESTRIAN_SCENE := preload("res://scenes/npcs/pedestrian.tscn")

var player: CharacterBody2D
var status_label: Label
var clock_label: Label
var world_minutes := 8 * 60

func _ready() -> void:
    randomize()
    _build_world()
    _spawn_player()
    _spawn_pedestrians()
    _build_hud()

func _process(delta: float) -> void:
    world_minutes = (world_minutes + int(delta * 3.0)) % (24 * 60)
    var hour := int(world_minutes / 60)
    var minute := world_minutes % 60
    clock_label.text = "%02d:%02d" % [hour, minute]

func _draw() -> void:
    # Grass base
    draw_rect(Rect2(0, 0, 1560, 900), Color("#567b55"))
    # Neighborhood park
    draw_rect(Rect2(55, 55, 360, 215), Color("#6f9861"))
    draw_rect(Rect2(75, 75, 320, 175), Color("#83a96e"))
    # Main road and side streets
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
    # Buildings and yards
    _draw_building(Rect2(95, 575, 230, 190), Color("#a96e58"), "REED APARTMENTS")
    _draw_building(Rect2(865, 85, 250, 190), Color("#8e8d80"), "CORNER STORE")
    _draw_building(Rect2(1180, 565, 260, 205), Color("#8c6655"), "COMMUNITY HALL")
    _draw_building(Rect2(900, 600, 190, 145), Color("#9b9b87"), "LAUNDROMAT")
    # Park paths and benches
    draw_rect(Rect2(205, 55, 22, 215), Color("#c4b995"))
    draw_rect(Rect2(75, 155, 320, 18), Color("#c4b995"))
    draw_rect(Rect2(135, 115, 34, 8), Color("#604a36"))
    draw_rect(Rect2(300, 205, 34, 8), Color("#604a36"))
    # Trees
    for p in [Vector2(90, 90), Vector2(360, 95), Vector2(110, 230), Vector2(365, 230), Vector2(500, 610), Vector2(520, 690), Vector2(1480, 160), Vector2(1480, 820)]:
        draw_circle(p + Vector2(2, 4), 13, Color("#354c37"))
        draw_circle(p, 13, Color("#315c3c"))
        draw_circle(p + Vector2(-3, -3), 8, Color("#4c8050"))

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

func _spawn_player() -> void:
    player = PLAYER_SCENE.instantiate()
    player.position = Vector2(470, 430)
    add_child(player)

func _spawn_pedestrians() -> void:
    var positions := [
        Vector2(170, 300), Vector2(300, 285), Vector2(470, 560),
        Vector2(850, 300), Vector2(1030, 320), Vector2(1240, 470),
        Vector2(1370, 535), Vector2(450, 740), Vector2(830, 710)
    ]
    for p in positions:
        var npc = PEDESTRIAN_SCENE.instantiate()
        npc.position = p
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
    clock_label.text = "08:00"
    box.add_child(clock_label)

    status_label = Label.new()
    status_label.text = "WASD / ARROWS: MOVE     E: INTERACT"
    box.add_child(status_label)

    var money := Label.new()
    money.text = "CASH  $100"
    box.add_child(money)
