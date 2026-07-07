class_name PuzzleBoard
extends Control

signal moved() 
signal solved() 

@export var grid_size: int = 3
@export var tile_scene: PackedScene
@export var board_pixel_size: float = 500.0
@export var gap: float = 10.0

# 【新增】圖片模式設定
@export var use_image: bool = false
@export var puzzle_image: Texture2D

var board: Array[int] = []
var tile_nodes: Dictionary = {}
var is_animating: bool = false

func _ready() -> void:
	randomize()
	
	# ==========================================
	# 【新增】從 GameConfig 讀取全域設定
	# ==========================================
	grid_size = GameConfig.grid_size
	
	var user_tex = load(GameConfig.selected_image_path) as Texture2D
	if user_tex:
		puzzle_image = user_tex
		use_image = true # 強制開啟圖片模式
	# ==========================================
	
	#randomize() # moved to GameManager
	_init_default_board()
	_generate_board_ui()
	shuffle_board()

func _init_default_board() -> void:
	board.clear()
	var total_tiles = grid_size * grid_size
	for i in range(1, total_tiles):
		board.append(i)
	board.append(0) 

func is_solved() -> bool:
	var total_tiles = grid_size * grid_size
	for i in range(total_tiles - 1):
		if board[i] != i + 1:
			return false
	return board[total_tiles - 1] == 0

# ==========================================
# 畫面生成與圖片切割 (View)
# ==========================================

func _generate_board_ui() -> void:
	for child in get_children():
		child.queue_free()
	tile_nodes.clear()
	
	var total_gap = gap * (grid_size - 1)
	var tile_size = (board_pixel_size - total_gap) / float(grid_size)
	var tile_size_vec = Vector2(tile_size, tile_size)
	
	var offset_x = 0 # (600.0 - board_pixel_size) / 2.0
	var offset_y = 0 # (800.0 - board_pixel_size) / 2.0
	
	# 如果使用圖片，計算原圖每一塊的像素大小
	var img_piece_size = 0.0
	if use_image and puzzle_image != null:
		# 假設圖片是正方形，取寬度來除以網格數
		img_piece_size = puzzle_image.get_width() / float(grid_size)
	
	for index in range(board.size()):
		var val = board[index]
		if val == 0: continue 
			
		var tile = tile_scene.instantiate() as Tile
		add_child(tile)
		
		tile.value = val
		tile.custom_minimum_size = tile_size_vec
		tile.size = tile_size_vec
		
		# 【新增】圖片切片邏輯
		tile.use_image = use_image
		if use_image and puzzle_image != null:
			# val 是從 1 開始的（對應完成時的位置），所以 index 應該是 val - 1
			var correct_idx = val - 1
			var img_col = correct_idx % grid_size
			var img_row = correct_idx / grid_size
			
			# 擷取原圖中對應的矩形區域
			print("Using Image for Tile")
			var region = Rect2(img_col * img_piece_size, img_row * img_piece_size, img_piece_size, img_piece_size)
			#var region = Rect2(0, 0, 100, 100)
			tile.set_piece_texture(puzzle_image, region)
		else: 
			tile.set_number_label()
		
		
		
		var coord = index_to_coord(index)
		tile.position = _calculate_tile_position(coord.x, coord.y, tile_size, offset_x, offset_y)
		tile.tile_pressed.connect(_on_tile_pressed)
		tile_nodes[val] = tile

# (以下為完全沿用的移動與洗牌邏輯，未做任何修改)

func shuffle_board() -> void:
	var total_tiles = grid_size * grid_size
	var shuffle_steps = total_tiles * 30 
	var valid_shuffle = false
	while not valid_shuffle:
		_init_default_board()
		var empty_idx = total_tiles - 1
		for i in range(shuffle_steps):
			var neighbors = _get_valid_neighbors(empty_idx)
			var pick = neighbors[randi() % neighbors.size()]
			board[empty_idx] = board[pick]
			board[pick] = 0
			empty_idx = pick
		empty_idx = _move_empty_to_bottom_right(empty_idx)
		if not is_solved():
			valid_shuffle = true
	_update_all_tile_positions_instant()

func _get_valid_neighbors(idx: int) -> Array[int]:
	var neighbors: Array[int] = []
	var coord = index_to_coord(idx)
	var dirs = [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]
	for d in dirs:
		var n_col = coord.x + d.x
		var n_row = coord.y + d.y
		if n_col >= 0 and n_col < grid_size and n_row >= 0 and n_row < grid_size:
			neighbors.append(coord_to_index(n_col, n_row))
	return neighbors

func _move_empty_to_bottom_right(empty_idx: int) -> int:
	var coord = index_to_coord(empty_idx)
	while coord.x < grid_size - 1:
		var right_idx = coord_to_index(coord.x + 1, coord.y)
		board[empty_idx] = board[right_idx]
		board[right_idx] = 0
		empty_idx = right_idx
		coord.x += 1
	while coord.y < grid_size - 1:
		var down_idx = coord_to_index(coord.x, coord.y + 1)
		board[empty_idx] = board[down_idx]
		board[down_idx] = 0
		empty_idx = down_idx
		coord.y += 1
	return empty_idx

func _update_all_tile_positions_instant() -> void:
	var total_gap = gap * (grid_size - 1)
	var tile_size = (board_pixel_size - total_gap) / float(grid_size)
	var offset_x = 0 #(600.0 - board_pixel_size) / 2.0
	var offset_y = 0 #(800.0 - board_pixel_size) / 2.0
	for index in range(board.size()):
		var val = board[index]
		if val == 0: continue
		var tile = tile_nodes[val]
		var coord = index_to_coord(index)
		tile.position = _calculate_tile_position(coord.x, coord.y, tile_size, offset_x, offset_y)

func _calculate_tile_position(col: int, row: int, t_size: float, off_x: float, off_y: float) -> Vector2:
	return Vector2(off_x + col * (t_size + gap), off_y + row * (t_size + gap))

func _on_tile_pressed(val: int) -> void:
	if is_animating: return 
	var tile_index = board.find(val)
	var empty_index = get_empty_index()
	var tile_coord = index_to_coord(tile_index)
	var empty_coord = index_to_coord(empty_index)
	if abs(tile_coord.x - empty_coord.x) + abs(tile_coord.y - empty_coord.y) == 1:
		_move_tile(tile_index, empty_index, val)

func _move_tile(from_index: int, to_index: int, val: int) -> void:
	board[from_index] = 0
	board[to_index] = val
	var tile = tile_nodes[val]
	var to_coord = index_to_coord(to_index)
	var total_gap = gap * (grid_size - 1)
	var tile_size = (board_pixel_size - total_gap) / float(grid_size)
	var offset_x = 0 #(600.0 - board_pixel_size) / 2.0
	var offset_y = 0 #(800.0 - board_pixel_size) / 2.0
	var target_pos = _calculate_tile_position(to_coord.x, to_coord.y, tile_size, offset_x, offset_y)
	
	is_animating = true
	var tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(tile, "position", target_pos, 0.15)
	tween.finished.connect(func():
		is_animating = false
		moved.emit()
		if is_solved():
			solved.emit()
			print("恭喜完成拼圖！")
	)

func index_to_coord(index: int) -> Vector2i:
	return Vector2i(index % grid_size, index / grid_size)

func coord_to_index(col: int, row: int) -> int:
	return row * grid_size + col

func get_empty_index() -> int:
	return board.find(0)
