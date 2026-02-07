extends Node2D

## CardWheel.gd - 卡牌轮式展示系统
##
## 复刻自 CardWheel.cs (Godot 4.1 + C#)
## 核心功能：椭圆布局、左右旋转、ZIndex排序
##
## 注意：此脚本暂不实现，等CardMove完成后再开始

# ===== 导出参数（可编辑） =====

@export var eta: float = 120000.0
@export var tau: float = 0.25
@export var circle_a: float = 900.0  # 椭圆长轴
@export var circle_b: float = 200.0  # 椭圆短轴
@export var sa: float = -0.0025
@export var a_angle: float = 0.05
@export var center: Vector2 = Vector2(0, 0)

# ===== 内部变量 =====

var cards: Array = []  # 卡牌数组
var angle: float = 0.0
var press_angle: float
var now_pressed: int = 0
var press_mouse_pos: Vector2
var is_fixed: bool = false
var fixed_angle_index: int = 0

# ===== 单例模式 =====

static var instance: CardWheel

func _init():
	instance = self

static func get_wheel() -> CardWheel:
	return instance

# ===== 初始化 =====

func _ready() -> void:
	# TODO: 加载卡牌
	pass

# ===== 每帧更新 =====

func _process(delta: float) -> void:
	# TODO: 处理添加/删除卡牌
	# TODO: 移动卡牌（椭圆布局）
	# TODO: 调整角度（旋转对齐）
	pass

# ===== TODO: 待实现功能 =====

# func add_card(card_id: int, pos: int) -> int:
# 	# 添加卡牌到轮式
# 	pass

# func delete_card(card_id: int) -> int:
# 	# 从轮式删除卡牌
# 	pass

# func move_cards():
# 	# 移动卡牌到椭圆位置
# 	pass

# func adjust_angle():
# 	# 调整旋转角度
# 	pass

# func front_card() -> CardMove:
# 	# 返回最前面的卡牌
# 	pass
