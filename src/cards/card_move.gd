##
# [INPUT]: 用户输入（鼠标拖拽）、CardWheel（卡牌轮盘）
# [OUTPUT]: 拖拽状态、触发卡牌使用、卡牌位置管理
# [POS]: 继承自Sprite2D，处理卡牌的交互逻辑和拖拽动画
#
# [PROTOCOL]: Once file logic changes, must sync this Header and parent CLAUDE.md
##

## CardMove.gd - 卡牌移动和拖拽系统
##
## 复刻自 CardMove.cs (Godot 4.1 + C#)
## 核心功能：鼠标拖拽、状态机、位置管理
##
## 简化版改动：
## - 去掉MouseInput单例依赖，使用内置_input()处理鼠标事件
## - 去掉InfoBoard单例依赖，暂时不显示提示
## - 保留CardWheel依赖（TODO: 后续需要配合CardWheel一起测试）

extends Sprite2D
class_name CardMove

# ===== 导出参数 =====

## 卡牌ID（唯一标识）
@export var card_id: int = 0

## 卡牌在轮盘中的位置
@export var card_pos: int = 0

## 返回速度（卡牌归位的速度）
@export var return_speed: float = 5.0

## 上划边界（屏幕高度百分比，0.85=85%位置）
@export var upper_y_bound: float = 0.85

## 下划边界（屏幕高度百分比，0.4=40%位置）
@export var lower_y_bound: float = 0.4

## 判定半径（距离小于此值认为已归位）
@export var limit_r: float = 5.0

## 抖动半径（接近边界时的抖动幅度）
@export var shake_r: float = 4.0

# ===== 内部变量 =====

## 初始位置（拖拽开始时的卡牌位置）
var _initial_position: Vector2

## 是否正在拖拽
var _dragging: bool = false

## 返回计时器
var _return_timer: Timer

## 视口矩形
var viewrect: Rect2

## 拖拽开始时的Y坐标
var drag_original_y: float

## 离开的位置（用于归位）
var leave_place: int = 0

## 目标缩放
var n_scale: Vector2 = Vector2(1, 1)

## 上边界绝对坐标
var upper_y: float

## 下边界绝对坐标
var lower_y: float

# ===== 状态枚举 =====

enum State {
	INITIAL,      # 0 - 初始状态
	DRAGGING,     # 1 - 拖拽中
	DRAGGED_OUT,  # 2 - 拖拽完成（等待使用/删除）
	RETURNING     # 3 - 返回中（归位到初始位置）
}

## 当前状态
var state: State = State.INITIAL

## 使用方向（0=上划，1=下划）
var is_use: int = 0

## 是否可以拖拽（0=不可，1=可）
var can_drag: int = 0

# ===== 子节点引用 =====

## 卡牌标签（显示分数等信息）
var card_label: Label

## 动画精灵（卡牌动画）
var animated: AnimatedSprite2D

# ===== 初始化 =====

func _ready() -> void:
	# print("🔍 CardMove._ready() - card_id=", card_id)

	# 创建返回计时器
	_return_timer = Timer.new()
	_return_timer.wait_time = 0.01
	_return_timer.one_shot = false
	_return_timer.timeout.connect(_on_return_timer_timeout)
	add_child(_return_timer)

	# 获取视口矩形
	viewrect = get_viewport().get_visible_rect()

	# 创建动画精灵（简化版：先创建空的，子类会设置）
	animated = AnimatedSprite2D.new()
	add_child(animated)
	animated.z_index = -1

	# print("   CardMove初始化完成: pos=", position, " state=", state)

# ===== 每帧更新 =====

func _process(delta: float) -> void:
	_check_dragging()
	_check_state()
	_do_state()
	_check_sprite()

# ===== 鼠标输入处理 =====

func _input(event: InputEvent) -> void:
	# 只处理鼠标按钮事件
	if not event is InputEventMouseButton:
		return

	var mouse_event = event as InputEventMouseButton

	# 按下鼠标左键
	if mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT:
		# CiGA架构：只设置_dragging标志，状态转换在check_state()中处理
		if is_mouse_on_card(get_global_mouse_position()) and can_drag == 1:
			_dragging = true
			# print("   🖱️ 鼠标按下，设置_dragging=true")

	# 释放鼠标左键
	elif not mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = false
		# print("   🖱️ 鼠标释放，设置_dragging=false")

## 检查鼠标是否在卡牌上（Public方法，供CardWheel调用）
func is_mouse_on_card(mouse_pos: Vector2) -> bool:
	# 获取卡牌的全局变换
	var global_transform = self.global_transform

	# 获取卡牌的矩形（使用texture的大小）
	var card_rect = Rect2()
	if texture:
		card_rect = Rect2(Vector2.ZERO, texture.get_size())

	# 应用缩放
	card_rect.size *= scale

	# 转换为全局坐标
	var global_rect = global_transform * card_rect

	# 扩大矩形边界，容差2像素（解决浮点数精度问题）
	var tolerance = 2.0
	var expanded_rect = Rect2(
		global_rect.position - Vector2(tolerance, tolerance),
		global_rect.size + Vector2(tolerance * 2, tolerance * 2)
	)

	# 检查鼠标是否在矩形内（使用扩大后的矩形）
	return expanded_rect.has_point(mouse_pos)

## 处理拖拽释放
func _handle_drag_release() -> void:
	# print("   🖱️ 释放卡牌", card_id, " 位置: ", position.y, " 上边界: ", upper_y, " 下边界: ", lower_y)

	if position.y > upper_y:
		# 下划（向下拖出屏幕下方）
		is_use = 1
		state = State.DRAGGED_OUT
		# print("   ✅ 下划触发！is_use=1")
	elif position.y < lower_y:
		# 上划（向上拖出屏幕上方）
		is_use = 0
		state = State.DRAGGED_OUT
		# print("   ✅ 上划触发！is_use=0")
	else:
		# 未到达边界，启动归位动画
		# 重要：立即把卡牌加回CardWheel数组（和CiGA一致）
		CardWheel.get_wheel().add_card(self, leave_place)
		state = State.RETURNING
		n_scale = Vector2(1, 1)  # 重置缩放目标为正常大小
		_return_timer.start()
		# print("   ⏪ 开始归位动画")

# ===== 检查拖拽状态（已移至_input()） =====

func _check_dragging() -> void:
	# 简化版：使用_input()处理，这里留空
	pass

# ===== 状态机检查 =====

func _check_state() -> void:
	if state == State.INITIAL:
		# CiGA的state==0逻辑：检查_dragging，执行拖拽开始
		if _dragging:
			_initial_position = global_position
			drag_original_y = _initial_position.y
			leave_place = CardWheel.get_wheel().delete_card(card_id)
			z_index = 300
			state = State.DRAGGING
			# print("   🔍 [check_state] state=0 → state=1（开始拖拽）")

	elif state == State.DRAGGING:
		# CiGA的state==1逻辑：检查!_dragging，处理释放和边界检测
		if not _dragging:
			if position.y > upper_y:
				# 下划（向下拖出屏幕下方）
				is_use = 1
				state = State.DRAGGED_OUT
				# print("   🔍 [check_state] state=1 → state=2（下划触发）")
			elif position.y < lower_y:
				# 上划（向上拖出屏幕上方）
				is_use = 0
				state = State.DRAGGED_OUT
				# print("   🔍 [check_state] state=1 → state=2（上划触发）")
			else:
				# 未达边界，直接归位（和CiGA一致，无归位动画）
				CardWheel.get_wheel().add_card(self, leave_place)
				state = State.INITIAL
				# print("   🔍 [check_state] state=1 → state=0（未达边界，直接归位）")

	elif state == State.DRAGGED_OUT:
		# CiGA的缩小动画逻辑（完全复刻）
		# n_scale每帧减0.05，缩小到0.1时调用use_card()并删除
		n_scale -= Vector2(0.05, 0.05)
		if n_scale.x < 0.1:
			use_card()
			queue_free()  # 删除节点（CiGA源码逻辑）
		return  # 提前返回，防止重复执行

# ===== 执行状态行为 =====

func _do_state() -> void:
	if state == State.DRAGGING:
		can_drag = 1

		# 跟随鼠标（使用全局坐标，和CiGA一致）
		position = get_global_mouse_position()

		# 计算边界
		upper_y = viewrect.position.y + viewrect.size.y * upper_y_bound
		lower_y = viewrect.position.y + viewrect.size.y * lower_y_bound

		# 接近边界时抖动
		if position.y > upper_y - shake_r or position.y < lower_y + shake_r:
			# 添加随机抖动（和CiGA源码一致）
			var random_shake = Vector2(
				randf() * shake_r * 2 - shake_r,
				randf() * shake_r * 2 - shake_r
			)
			position += random_shake
			n_scale = Vector2(1.2, 1.2)  # 放大效果（CiGA源码是1.2）
			# print("   🔍 [拖拽-接近边界] n_scale=1.2")

			# 根据上下划显示不同颜色
			if position.y > upper_y - shake_r:
				# 下划（向下）- 显示红色提示
				modulate = Color(1, 0.5, 0.5, 1)
			else:
				# 上划（向上）- 显示绿色提示
				modulate = Color(0.5, 1, 0.5, 1)
		else:
			n_scale = Vector2(1, 1)
			modulate = Color(1, 1, 1, 1)
			# print("   🔍 [拖拽-远离边界] n_scale=1.0")

	elif state == State.DRAGGED_OUT:
		# TODO: 配合InfoBoard显示提示
		# InfoBoard.Instance.set_center()
		pass

# ===== 检查和更新精灵 =====

func _check_sprite() -> void:
	# 平滑调整缩放（CiGA源码公式）
	# Bug修复：正确的插值应该让scale向n_scale靠近
	# 公式：scale += (n_scale - scale) * 0.1
	# 原因：之前的0.5系数导致scale被推离n_scale而不是靠近
	var old_scale = scale
	scale += (n_scale - scale) * 0.1

	# 调试输出：检查缩放变化
	# if abs(scale.x - old_scale.x) > 0.01 or abs(scale.y - old_scale.y) > 0.01:
	# 	print("   🔍 [缩放调试] card_id=", card_id, " n_scale=", n_scale, " scale=", scale, " diff=", scale - old_scale)

# ===== 使用卡牌（虚方法，子类重写） =====

## 使用卡牌，子类需要重写此方法
func use_card() -> void:
	# print("📄 CardMove._use_card() - 基类方法，子类应重写")
	# TODO: 子类会重写此方法，通过EventBus发送信号
	pass
# ===== 返回计时器超时 =====

func _on_return_timer_timeout() -> void:
	if state == State.RETURNING:
		var direction = _initial_position - position
		var distance = direction.length()

		# 向目标位置移动
		position = (_initial_position - position) * return_speed * _return_timer.wait_time + position

		# 如果距离足够近，直接归位
		if distance < limit_r:
			position = _initial_position
			n_scale = Vector2(1, 1)  # 归位完成后，确保缩放目标为正常大小
			_return_timer.stop()
			state = State.INITIAL
			# print("   ✅ 卡牌归位完成")
