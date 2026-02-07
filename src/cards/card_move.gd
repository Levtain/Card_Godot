extends Sprite2D

## CardMove.gd - 卡牌拖拽系统
##
## 复刻自 CardMove.cs (Godot 4.1 + C#)
## 核心功能：鼠标拖拽、上划得分、下划发挥功能
##
## 状态机：
## - state=0: Initial (初始状态)
## - state=1: Dragging (拖拽中)
## - state=2: Dragged Out (已打出，缩小消失)

# ===== 导出参数（可编辑） =====

@export var card_id: int = 0
@export var card_pos: int = 0
@export var _return_speed: float = 5.0
@export var upper_y_bound: float = 0.85  # 上边界（85%屏幕高度）
@export var lower_y_bound: float = 0.4   # 下边界（40%屏幕高度）
@export var limit_r: float = 5.0
@export var shake_r: float = 4.0

# ===== 内部变量 =====

var _initial_position: Vector2
var _dragging: bool = false
var upper_y: float
var lower_y: float
var state: int = 0
var viewrect: Rect2
var drag_original_y: float
var is_use: int = 0
var can_drag: int = 0
var leave_place: int = 0
var n_scale: Vector2 = Vector2(1, 1)

# ===== 初始化 =====

func _ready() -> void:
	# 获取视口矩形
	viewrect = get_viewport().get_visible_rect()

	# 计算上下边界（屏幕坐标）
	upper_y = viewrect.position.y + viewrect.size.y * upper_y_bound
	lower_y = viewrect.position.y + viewrect.size.y * lower_y_bound

	# 设置初始位置
	_initial_position = position

	# TODO: 加载卡牌纹理（当前用纯色矩形测试）
	# texture = load("res://path/to/card_texture.png")

	# 创建纯色矩形（用于测试）
	var texture = ImageTexture.new()
	var image = Image.create(100, 150, false, Image.FORMAT_RGB8)
	image.fill(Color(0.5, 0.7, 1.0))  # 蓝色
	texture.set_image(image)
	self.texture = texture

	print("Card ", card_id, " initialized at position ", position)

# ===== 每帧更新 =====

func _process(delta: float) -> void:
	check_dragging()
	check_state()
	do_state()
	check_sprite()

# ===== 检测拖拽状态 =====

func check_draging() -> void:
	# 检查鼠标是否在当前节点上
	if _is_mouse_on_node():
		if can_drag == 1:
			_dragging = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	else:
		_dragging = false

# ===== 检测状态切换 =====

func check_state() -> void:
	match state:
		0:  # Initial
			if _dragging:
				_initial_position = position
				drag_original_y = _initial_position.y
				# TODO: 通知CardWheel删除此卡
				leave_place = 0  # CardWheel.get_wheel().delete_card(card_id)
				z_index = 300
				state = 1

		1:  # Dragging
			if not _dragging:
				if position.y > upper_y:
					is_use = 1
					state = 2
				elif position.y < lower_y:
					is_use = 0
					state = 2
				else:
					# 未达到边界，返回原位
					position = _initial_position
					# TODO: 通知CardWheel添加此卡
					# CardWheel.get_wheel().add_card(card_id, leave_place)
					state = 0

		2:  # Dragged Out
			# 缩小消失
			n_scale -= Vector2(0.05, 0.05)
			if n_scale.x < 0.1:
				use_card()
				queue_free()  # 删除节点
			return

# ===== 执行状态逻辑 =====

func do_state() -> void:
	if state == 1:  # Dragging
		can_drag = 1
		var mouse_pos = get_viewport().get_mouse_position()
		position = mouse_pos

		# 计算边界
		upper_y = viewrect.position.y + viewrect.size.y * upper_y_bound
		lower_y = viewrect.position.y + viewrect.size.y * lower_y_bound

		# 接近边界时震动（TODO: 视觉反馈，暂不实现）
		if position.y > upper_y - shake_r or position.y < lower_y + shake_r:
			# TODO: 震动效果
			n_scale = Vector2(1.2, 1.2)
			# TODO: InfoBoard提示
		else:
			n_scale = Vector2(1.0, 1.0)

		modulate = Color(1, 1, 1, 1)

	elif state == 2:  # Dragged Out
		pass  # 已在check_state中处理

# ===== 平滑缩放 =====

func check_sprite() -> void:
	scale += (0.5 * n_scale - scale) * 0.1

# ===== 使用卡牌 =====

func use_card():
	# TODO: 触发卡牌效果
	if is_use == 1:
		print("Card ", card_id, " swiped UP - Gain score")
		# TODO: 上划得分逻辑
	else:
		print("Card ", card_id, " swiped DOWN - Use effect")
		# TODO: 下划发挥功能逻辑

# ===== 工具函数 =====

func _is_mouse_on_node() -> bool:
	var mouse_pos = get_viewport().get_mouse_position()
	var texture_rect = Rect2(global_position, get_texture().get_size() * scale)
	return texture_rect.has_point(mouse_pos)

# ===== 输入事件处理 =====

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				if _is_mouse_on_node() and can_drag == 1:
					_dragging = true
			else:
				_dragging = false
