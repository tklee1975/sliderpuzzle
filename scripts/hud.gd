class_name HUD
extends CanvasLayer

@onready var moves_label: Label = $TopUI/HBoxContainer/MovesPanel/MarginContainer/MovesLabel
@onready var time_label: Label = $TopUI/HBoxContainer/TimePanel/MarginContainer/TimeLabel

# 更新步數顯示
func update_moves(count: int) -> void:
	moves_label.text = "MOVES: %d" % count

# 更新時間顯示 (格式 mm:ss)
func update_time(seconds: float) -> void:
	var minutes: int = int(seconds) / 60
	var remaining_seconds: int = int(seconds) % 60
	# %02d 表示補零至兩位數
	time_label.text = "TIME: %d:%02d" % [minutes, remaining_seconds]
