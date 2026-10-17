extends CardMove
class_name Card

## Card.gd - 卡牌游戏逻辑层
##
## 继承自CardMove，实现卡牌的具体游戏逻辑
## 核心功能：存储卡牌数据、触发游戏效果、发送CardEvent
##
## 架构：
## - CardMove (基类) → 管理移动和拖拽
## - Card (子类) → 管理游戏逻辑和数据

# ===== 卡牌数据 =====

## 卡牌等级（1,2,3...）
@export var card_level: int = 1

## 卡牌分数值（上划时获得的分数）
@export var score: int = 10

## 卡牌类型ID
@export var card_type: int = 0

## 卡牌类型字符串（如"Attack", "Skill"等）
@export var card_type_s: String = ""

## 卡牌主描述（显示在UI上）
@export var card_description: String = ""

## 卡牌副描述（第二行描述）
@export var card_description_2: String = ""

## 卡牌名称
@export var card_name: String = ""

## 卡牌颜色（用于边框或特殊效果）
@export var n_color: Color = Color(1, 1, 1, 1)

## 第一个效果是否为加分值（true=加分值，false=发挥功能）
var is_effect_0_add_score: bool = true

## 是否在关卡中使用（true=正常卡牌，false=只在特定场景使用）
@export var is_use_in_level: bool = true

## 是否为瞬间效果（true=使用后立即生效，false=等待处理）
@export var is_instant_effect: bool = false

# ===== 效果类型（暂时简化，后续实现EffectManager） =====

## 第一个效果类型（上划时的效果）
var effect_0: int = 0  # 对应 EffectManager.Type，暂时用int代替

## 第二个效果类型（下划时的效果）
var effect_1: int = 0  # 对应 EffectManager.Type，暂时用int代替

# ===== 初始化 =====

func _ready() -> void:
	# 调用父类的_ready()
	super._ready()

	# 如果没有设置卡牌名称，使用默认值
	if card_name == "":
		card_name = "Card_" + str(card_id)

	print("Card ", card_id, " (", card_name, ") initialized with score:", score)

# ===== 使用卡牌（重写父类虚方法） =====

## 重写CardMove的use_card()方法
## 根据is_use区分上下划操作，触发不同的游戏效果
func use_card() -> void:
	# TODO: 后续实现CardEvent系统
	# 现在先输出调试信息

	if is_use == 1:
		# 上划得分
		print("📈 Card [", card_name, "] swiped UP - Gain score: ", score)
		# TODO: 创建AddScore类型的CardEvent并发送到MonoControl
		# MonoControl.get_control().add_card_event(create_score_event())
	else:
		# 下划发挥功能
		print("⚡ Card [", card_name, "] swiped DOWN - Use effect: ", effect_1)
		# TODO: 创建Effect类型的CardEvent并发送到MonoControl
		# MonoControl.get_control().add_card_event(create_effect_event())

		# 调用父类use_card()，触发卡牌删除（CiGA源码逻辑）
		super.use_card()

# ===== 卡牌事件创建（TODO: 后续实现） =====

## 创建得分事件
func create_score_event():
	# TODO: 实现CardEvent.AddScore
	pass

## 创建效果事件
func create_effect_event():
	# TODO: 实现CardEvent.Effect
	pass

# ===== 视觉反馈 =====

## 获取卡牌显示的描述文本（支持动态变量替换）
func get_display_description() -> String:
	var desc = card_description
	# TODO: 实现 %N% 等变量的替换（参考源代码Card.cs:115）
	# var n_card_description = desc.replace("%N%", str(8 - MonoControl.get_control().get_duplicate_times()))
	return desc

## 获取卡牌副描述文本
func get_display_description_2() -> String:
	return card_description_2
