class_name TitleScreen
extends Control

# 【新增】建立一個可以從編輯器拖曳圖片進來的陣列
@export var available_images: Array[Texture2D] = []

@onready var preview_image: TextureRect = $CenterContainer/VBox/ImageSelection/ImageContainer/PreviewImage
@onready var prev_button: Button = $CenterContainer/VBox/ImageSelection/PrevButton
@onready var next_button: Button = $CenterContainer/VBox/ImageSelection/NextButton
@onready var difficulty_option: OptionButton = $CenterContainer/VBox/DifficultyBox/DifficultyOption
@onready var moves_value: Label = $CenterContainer/VBox/StatsBox/HBox/MovesVBox/MovesValue
@onready var time_value: Label = $CenterContainer/VBox/StatsBox/HBox/TimeVBox/TimeValue
@onready var start_button: Button = $CenterContainer/VBox/StartButton

const SAVE_PATH = "user://puzzle_records.cfg"

var image_paths: Array[String] = []
var current_image_idx: int = 0

func _ready() -> void:
	_init_difficulty_options()
	
	# 嘗試找回玩家上次選的圖片
	_find_last_selected_image()
	
	# _scan_for_images()
	_update_preview()
	_load_and_display_records()
	
	# 綁定按鈕信號
	prev_button.pressed.connect(_on_prev_pressed)
	next_button.pressed.connect(_on_next_pressed)
	start_button.pressed.connect(_on_start_pressed)

# 【新增】尋找玩家上次選的圖片 Index
func _find_last_selected_image() -> void:
	current_image_idx = 0
	for i in range(available_images.size()):
		# 透過 resource_path 比對字串路徑
		if available_images[i] != null and available_images[i].resource_path == GameConfig.selected_image_path:
			current_image_idx = i
			break
			
# 1. 初始化難度下拉選單
func _init_difficulty_options() -> void:
	difficulty_option.clear()
	# add_item(顯示名稱, ID)。我們把 ID 設為對應的 grid_size
	difficulty_option.add_item("3 x 3", 3)
	difficulty_option.add_item("4 x 4", 4)
	difficulty_option.add_item("5 x 5", 5)
	
	# 預設選中 Autoload 裡的設定 (如果是 3，對應 index 0)
	var default_index = difficulty_option.get_item_index(GameConfig.grid_size)
	if default_index != -1:
		difficulty_option.select(default_index)

# 2. 用 DirAccess 掃描圖片
func _scan_for_images() -> void:
	var dir_path = "res://images/"
	var dir = DirAccess.open(dir_path)
	
	if dir:
		var files = dir.get_files()
		for f in files:
			# 過濾出符合命名規則且為 png 的檔案 (排除 Godot 自動產生的 .import 檔)
			if f.begins_with("puzzle-game-") and f.ends_with(".png"):
				image_paths.append(dir_path + f)
		
		# 依檔名排序
		image_paths.sort()
		
	# 如果資料夾沒東西，給一個防呆預設值
	if image_paths.is_empty():
		image_paths.append("res://images/puzzle-game-00.png")
		
	# 嘗試找回玩家上次選的圖片
	current_image_idx = image_paths.find(GameConfig.selected_image_path)
	if current_image_idx == -1:
		current_image_idx = 0

# 3. 更新畫面預覽圖
func _update_preview() -> void:
	# 直接從陣列中讀取 Texture2D，不需要再用 load()
	if available_images.size() > 0 and available_images[current_image_idx] != null:
		preview_image.texture = available_images[current_image_idx]


func _on_prev_pressed() -> void:
	if available_images.is_empty(): return
	
	current_image_idx -= 1
	if current_image_idx < 0:
		current_image_idx = available_images.size() - 1 
	_update_preview()

func _on_next_pressed() -> void:
	if available_images.is_empty(): return
	
	current_image_idx += 1
	if current_image_idx >= available_images.size():
		current_image_idx = 0 
	_update_preview()

# ==========================================
# 存檔與場景切換邏輯
# ==========================================

func _load_and_display_records() -> void:
	var config = ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		var best_m = config.get_value("Records", "best_moves", 999999)
		var best_t = config.get_value("Records", "best_time", 999999.0)
		moves_value.text = str(best_m) if best_m < 999999 else "--"
		time_value.text = _format_time(best_t) if best_t < 999999.0 else "--"
	else:
		moves_value.text = "--"
		time_value.text = "--"

func _format_time(seconds: float) -> String:
	return "%02d:%02d" % [int(seconds) / 60, int(seconds) % 60]

func _on_start_pressed() -> void:
	# 儲存玩家選擇到 GameConfig
	if available_images.size() > 0:
		# 將 Texture2D 的檔案路徑存入 GameConfig
		GameConfig.selected_image_path = available_images[current_image_idx].resource_path
	
	#GameConfig.selected_image_path = image_paths[current_image_idx]
	GameConfig.grid_size = difficulty_option.get_item_id(difficulty_option.selected)
	
	# 切換場景
	get_tree().change_scene_to_file("res://Main.tscn")
