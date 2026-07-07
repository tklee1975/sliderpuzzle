class_name HUD
extends CanvasLayer

signal give_up_pressed # 【新增】發送給 GameManager 的信號

@onready var moves_label: Label = $TopUI/HBoxContainer/MovesPanel/MarginContainer/MovesLabel
@onready var time_label: Label = $TopUI/HBoxContainer/TimePanel/MarginContainer/TimeLabel
@onready var give_up_button: Button = $BottomUI/GiveUpButton # 【新增】取得按鈕參考

func _ready() -> void:
	# 【新增】當按鈕被按下時，向外發出信號
	give_up_button.pressed.connect(func(): give_up_pressed.emit())

# 更新步數顯示
func update_moves(count: int) -> void:
	moves_label.text = "MOVES: %d" % count

# 更新時間顯示 (格式 mm:ss)
func update_time(seconds: float) -> void:
	var minutes: int = int(seconds) / 60
	var remaining_seconds: int = int(seconds) % 60
	# %02d 表示補零至兩位數
	time_label.text = "TIME: %d:%02d" % [minutes, remaining_seconds]
