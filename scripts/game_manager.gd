class_name GameManager
extends Node

signal game_won(moves: int, elapsed_time: float)

@export var board: PuzzleBoard
@export var hud: HUD
@export var win_screen: WinScreen # 【新增】匯出 WinScreen 變數

var moves: int = 0
var elapsed: float = 0.0
var is_playing: bool = false

func _ready() -> void:
	# 【新增】監聽 WinScreen 的再玩一次信號
	if win_screen:
		win_screen.play_again_pressed.connect(_on_play_again)
		win_screen.title_pressed.connect(_on_title)
		
	if board and hud:
		# 【新增】綁定 HUD 的放棄按鈕信號
		hud.give_up_pressed.connect(_on_give_up)
	
		call_deferred("start_game")

func start_game() -> void:
	moves = 0
	elapsed = 0.0
	is_playing = true
	
	hud.update_moves(moves)
	hud.update_time(elapsed)
	board.shuffle_board()

func _process(delta: float) -> void:
	if is_playing:
		elapsed += delta
		hud.update_time(elapsed)

func _on_puzzle_board_moved() -> void:
	if not is_playing: return
		
	moves += 1
	hud.update_moves(moves)
	
	if board.is_solved():
		is_playing = false
		game_won.emit(moves, elapsed)
		
		# 【新增】呼叫 WinScreen 顯示，並傳入板子上的原圖
		if win_screen:
			win_screen.show_result(moves, elapsed, board.puzzle_image)

# 【新增】當按下重新開始時觸發
func _on_play_again() -> void:
	win_screen.hide_screen()
	start_game()
	
func _on_title() -> void:
	# 切換場景
	get_tree().change_scene_to_file("res://TitleScreen.tscn")


# 【新增】處理放棄按鈕的邏輯
func _on_give_up() -> void:
	get_tree().change_scene_to_file("res://TitleScreen.tscn")
	
