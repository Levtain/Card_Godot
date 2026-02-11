extends Node2D
class_name CardWheel

## CardWheel.gd - 卡牌轮式展示系统
##
## 复刻自 CardWheel.cs (Godot 4.1 + C#)
## 核心功能：椭圆布局、左右旋转、ZIndex排序
##
## 重要：CardWheel不创建卡牌，而是管理已有的Card节点

# ===== 导出参数（可编辑） =====

@export var eta: float = 120000.0
@export var tau: float = 0.25
@export var circle_a: float = 900.0  # 椭圆长轴（源代码900px）
@export var circle_b: float = 200.0  # 椭圆短轴（源代码200px）
@export var sa: float = -0.0025
@export var a_angle: float = 0.05
@export var center: Vector2 = Vector2(0, 0)  # 在_ready()中设置为屏幕中心

# ===== 内部变量 =====

var cards: Array = []  # 卡牌数组
var angle: float = 0.0
var press_angle: float
var now_pressed: int = 0
var press_mouse_pos: Vector2
var is_fixed: bool = false
var fixed_angle_index: int = 0

# ⭐ P0-5: 延迟队列（避免在_process()遍历时修改数组）
var add_wait: Array = []         # 等待添加的卡牌
var add_pos_wait: Array = []     # 等待添加的位置
var delete_wait: Array = []      # 等待删除的card_id

# ===== 单例模式 =====

static var instance: CardWheel

func _init():
	instance = self

static func get_wheel() -> CardWheel:
	return instance

# ===== 初始化 =====

func _ready() -> void:
	# 使用场景文件中设置的position作为椭圆中心
	# 不要在代码中覆盖，场景中的position = Vector2(576, 324)就是椭圆中心
	center = position

	# 遍历父节点的所有子节点，找到所有Card节点
	var parent_node = get_parent()
	if parent_node:
		for child in parent_node.get_children():
			if child is Card:  # 识别Card类型（Card继承自CardMove）
				cards.append(child)
				# print("CardWheel found card: ", child.card_id, " (", child.card_name, ")")

	# print("CardWheel initialized with ", cards.size(), " cards")
	# print("  Center: ", center)
	# print("  Circle size: ", circle_a, " x ", circle_b)

# ===== 每帧更新 =====

func _process(delta: float) -> void:
	_handle_add_delete()  # ⭐ P0-5: 第一步处理队列
	move_cards()
	adjust_z_index()

# ===== 延迟队列批量处理（P0-5） =====

func _handle_add_delete() -> void:
	# 批量处理add操作
	for i in range(add_wait.size()):
		var card = add_wait[i]
		var pos = add_pos_wait[i]
		if pos >= 0 and pos < cards.size():
			cards.insert(pos, card)
		else:
			cards.append(card)

	# 批量处理delete操作
	for i in range(delete_wait.size()):
		var card_id = delete_wait[i]
		for j in range(cards.size()):
			if cards[j].card_id == card_id:
				cards.remove_at(j)
				break

	# 清空队列
	add_wait.clear()
	add_pos_wait.clear()
	delete_wait.clear()

# ===== 移动卡牌到椭圆位置 =====

func move_cards() -> void:
	var card_num = cards.size()

	# 如果正在拖拽卡牌，暂停移动
	for card in cards:
		if card.state == 1:  # Dragging
			return

	# ⭐ CiGA关键检查：如果鼠标在空白处按下，不移动卡牌（避免"长按时位移"）
	var mouse_pos = get_global_mouse_position()
	var is_mouse_on_empty_space = true
	for card in cards:
		if card.is_mouse_on_card(mouse_pos):
			is_mouse_on_empty_space = false
			break

	if is_mouse_on_empty_space and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		return

	# 计算每张卡牌在椭圆上的位置
	for i in range(card_num):
		var card_angle = i * 2 * PI / card_num + angle
		var target_pos = Vector2(
			cos(card_angle) * circle_a,
			sin(card_angle) * circle_b
		) + center

		# 平滑移动到目标位置（插值）
		var card = cards[i]
		card.position += (target_pos - card.position) * tau

# ===== 调整ZIndex排序 =====

func adjust_z_index() -> void:
	var card_num = cards.size()

	# 根据Y坐标排序
	var sorted_cards = cards.duplicate()
	sorted_cards.sort_custom(func(a, b): return a.global_position.y < b.global_position.y)

	# 设置ZIndex（前面的在上层）
	for i in range(card_num):
		var card = sorted_cards[i]

		# 最前面的卡牌可以拖拽
		if i == card_num - 1:
			card.can_drag = 1
			card.modulate = Color(1, 1, 1, 1)
			# ⭐ P0-2修复：只在INITIAL状态时设置scale，避免覆盖DRAGGING/RETURNING的插值
			if card.state == CardMove.State.INITIAL:
				card.scale = Vector2(1, 1)
		else:
			card.can_drag = 0
			# 后面的卡牌变暗
			var brightness = 0.35 + 0.125 * i / card_num
			card.modulate = Color(brightness, brightness, brightness, 1)
			# 后面的卡牌缩小
			card.scale = Vector2(0.75 + 0.125 * i / card_num, 0.75 + 0.125 * i / card_num)

		card.z_index = i * 2

# ===== 添加卡牌 =====

func add_card(card: Card, pos: int) -> int:
	# ⭐ P0-5: 只记录到队列，不立即修改cards数组
	# 接受Card对象而不是card_id，避免在handle_add_delete()中遍历父节点
	add_wait.append(card)
	add_pos_wait.append(pos)
	return pos

# ===== 删除卡牌 =====

func delete_card(card_id: int) -> int:
	# ⭐ P0-5: 只记录到队列，不立即从cards数组删除
	delete_wait.append(card_id)
	for j in range(cards.size()):
		if cards[j].card_id == card_id:
			# 返回索引，让调用者记录位置
			return j
	return 0

# ===== 获取最前面的卡牌 =====

func front_card() -> Card:
	for i in range(cards.size()):
		if cards[i].can_drag == 1:
			return cards[i]
	return null
