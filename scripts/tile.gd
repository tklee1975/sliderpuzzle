class_name Tile
extends Control

signal tile_pressed(value: int)

@export var use_image: bool = false # 控制是否顯示圖片模式

var value: int = 0 :
	set(v):
		value = v
		_update_ui()

@onready var bg: Panel = $Background
@onready var piece_image: TextureRect = $PieceImage
@onready var number_label: Label = $NumberLabel

func _ready() -> void:
	gui_input.connect(_on_gui_input)

func set_number_label() -> void:
	number_label.text = str(value)
	bg.show()
	number_label.show()
	piece_image.hide()
	

# 設定圖片切片
func set_piece_texture(source: Texture2D, region: Rect2) -> void:
	var atlas = AtlasTexture.new()
	atlas.atlas = source
	atlas.region = region
	#print("region=", region, " source=", source)
	use_image = true
	piece_image.texture = atlas
	piece_image.show()
	

func set_image(source: Texture2D) -> void: 
	piece_image.texture = source
	piece_image.visible = true

# 根據數值與模式更新畫面
func _update_ui() -> void:
	if not is_node_ready(): return
		
	if value == 0:
		hide()
	else:
		show()
		number_label.text = str(value)
		
		if use_image:
			bg.hide()
			number_label.hide();
			piece_image.show()			
		else:
			bg.show()
			number_label.show()
			piece_image.hide()
			# 數字模式下，數字置中且清晰顯示
			number_label.remove_theme_color_override("font_color")
			number_label.remove_theme_font_size_override("font_size")
			number_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			number_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		tile_pressed.emit(value)
