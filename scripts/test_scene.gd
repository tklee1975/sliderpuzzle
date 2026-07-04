extends Node2D

@export var tile_scene: PackedScene
@export var puzzle_image: Texture2D


@onready var test_tile: Tile = $TestTile
@onready var test_texture_rect : TextureRect = $TestTextureRect

func _ready() -> void:
	test_tile_scene()
	test_change_texture()

func test_change_texture() -> void:
	#var new_pic = load("res://images/puzzle-game-01.png")
	#test_texture_rect.texture = new_pic
	
	# Changing Image: Ok 
	#test_texture_rect.texture = puzzle_image
	
	# Changing with 
	var region = Rect2(0, 0, 100, 100)

func test_tile_scene():
	test_tile.value = 1
	
	# 【新增】圖片切片邏輯
	test_tile.use_image = true
		
	# 擷取原圖中對應的矩形區域
	print("Using Image for Tile")
	#var region = Rect2(img_col * img_piece_size, img_row * img_piece_size, img_piece_size, img_piece_size)
	var region = Rect2(0, 0, 100, 100)
	#test_tile.set_piece_texture(puzzle_image, region)
	test_tile.set_image(puzzle_image)
		
	
