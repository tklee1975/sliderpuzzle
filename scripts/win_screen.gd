class_name WinScreen
extends CanvasLayer

signal play_again_pressed
signal title_pressed

# 綁定 UI 節點
@onready var completed_image: TextureRect = $CenterContainer/VBox/ImageContainer/CompletedImage
@onready var moves_value: Label = $CenterContainer/VBox/StatsBox/HBox/MovesVBox/MovesValue
@onready var moves_best: Label = $CenterContainer/VBox/StatsBox/HBox/MovesVBox/MovesBest
@onready var time_value: Label = $CenterContainer/VBox/StatsBox/HBox/TimeVBox/TimeValue
@onready var time_best: Label = $CenterContainer/VBox/StatsBox/HBox/TimeVBox/TimeBest
@onready var restart_button: Button = $CenterContainer/VBox/RestartButton
@onready var title_button: Button = $CenterContainer/VBox/TitleButton

const SAVE_PATH = "user://puzzle_records.cfg"

func _ready() -> void:
	# 預設隱藏
	hide_screen()
	# 綁定按鈕信號
	restart_button.pressed.connect(func(): play_again_pressed.emit())
	title_button.pressed.connect(func(): title_pressed.emit())

# 顯示結果並傳入當前使用的圖片
func show_result(moves: int, elapsed: float, image: Texture2D = null) -> void:
	if image:
		completed_image.texture = image
		
	moves_value.text = str(moves)
	time_value.text = _format_time(elapsed)
	
	_update_and_show_best_records(moves, elapsed)
	show()

func hide_screen() -> void:
	hide()

# 時間格式化函式 (mm:ss)
func _format_time(seconds: float) -> String:
	var m = int(seconds) / 60
	var s = int(seconds) % 60
	return "%02d:%02d" % [m, s]

# 處理最佳紀錄的存取與更新
func _update_and_show_best_records(current_moves: int, current_time: float) -> void:
	var config = ConfigFile.new()
	# 預設一個極大的值，代表還沒有紀錄
	var best_m = 999999
	var best_t = 999999.0
	
	# 讀取舊紀錄
	if config.load(SAVE_PATH) == OK:
		best_m = config.get_value("Records", "best_moves", 999999)
		best_t = config.get_value("Records", "best_time", 999999.0)
	
	# 比較並更新最佳步數
	if current_moves < best_m:
		best_m = current_moves
		
	# 比較並更新最佳時間
	if current_time < best_t:
		best_t = current_time
		
	# 存檔
	config.set_value("Records", "best_moves", best_m)
	config.set_value("Records", "best_time", best_t)
	config.save(SAVE_PATH)
	
	# 顯示到畫面上
	moves_best.text = "BEST: " + str(best_m)
	time_best.text = "BEST: " + _format_time(best_t)
