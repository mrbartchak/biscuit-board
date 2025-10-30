extends Node

enum LevelState {
	INIT,
	PLAYER_TURN,
	SCORING,
	WIN,
	LOSE
}

var state : LevelState = LevelState.INIT
var score: int = 0
var target_score: int = 100
var exp_level: int = 1
@onready var board_manager: Board = $Board
@onready var block_queue: BlockQueue = $BlockQueue
@onready var score_bar: ProgressBar = $ScoreBar
@onready var target_label: Label = $TargetLabel

func _ready() -> void:
	board_manager.drop_succeeded.connect(_on_drop_succeeded)
	var tween = create_tween().set_loops()
	var float_height: float = 2.0
	var float_speed: float = 1.75
	var base_y = board_manager.global_position.y
	tween.tween_property(board_manager, "global_position:y", base_y - float_height, float_speed).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(board_manager, "global_position:y", base_y, float_speed).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	set_state(LevelState.INIT)

func set_state(new_state : LevelState) -> void:
	state = new_state
	match state:
		LevelState.INIT:
			_on_enter_init()
		LevelState.PLAYER_TURN:
			_on_enter_player_turn()
		LevelState.SCORING:
			_on_enter_scoring()
		LevelState.WIN:
			_on_enter_win()
		LevelState.LOSE:
			_on_enter_lose()

func _on_enter_init() -> void:
	$TestDataLabel.text = "lvl: " + str(exp_level)
	score = 0
	$ScoreLabel.text = str(score)
	target_score = 120
	target_label.text = "/" + str(target_score)
	score_bar.max_value = target_score
	set_state(LevelState.PLAYER_TURN)

func _on_enter_player_turn() -> void:
	pass

func _on_enter_scoring() -> void:
	if score >= target_score:
		set_state(LevelState.WIN)
	set_state(LevelState.PLAYER_TURN)

func _on_enter_win() -> void:
	exp_level += 1
	$ScoreSound.play()
	var tween := create_tween()

	board_manager.pivot_offset = board_manager.size * 0.5
	# grow to 1.2x
	tween.tween_property(board_manager, "scale", Vector2(1.1, 1.1), 0.15)\
		.set_trans(Tween.TRANS_BACK)\
		.set_ease(Tween.EASE_OUT)

	# shrink back to 1.0x
	tween.tween_property(board_manager, "scale", Vector2.ONE, 0.1)\
		.set_trans(Tween.TRANS_BACK)\
		.set_ease(Tween.EASE_IN)
	set_state(LevelState.INIT)

func _on_enter_lose() -> void:
	set_state(LevelState.INIT)






func _on_drop_succeeded(drop_score: int) -> void:
	score += drop_score
	$ScoreLabel.text = str(score)
	score_bar.value = score
	$ScoreSound.pitch_scale = randf_range(0.5, 1.5)
	$ScoreSound.play()
	block_queue.change_block()
	
	set_state(LevelState.SCORING)
