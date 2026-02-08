extends Sprite2D
class_name CardMove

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
var can_drag: int = 1  # 测试阶段：默认允许拖拽
var leave_place: int = 0
var n_scale: Vector2 = Vector2(1, 1)
var _initialized: bool = false  # 标记是否已初始化位置

# ===== 初始化 =====

func _ready() -> void:
	# 获取视口矩形
	viewrect = get_viewport().get_visible_rect()

	# 计算上下边界（屏幕坐标）
	upper_y = viewrect.position.y + viewrect.size.y * upper_y_bound
	lower_y = viewrect.position.y + viewrect.size.y * lower_y_bound

	# 不设置初始位置，等待CardWheel通过move_cards()移动到椭圆位置
	# _initial_position = position

	# 创建纯色矩形（用于测试）
	var texture = ImageTexture.new()
	var image = Image.create(200, 300, false, Image.FORMAT_RGB8)  # 增大到200×300
	image.fill(Color(0.5, 0.7, 1.0))  # 蓝色
	texture.set_image(image)
	self.texture = texture

	# 输出调试信息
	print("Card ", card_id, " initialized")

# ===== 每帧更新 =====

func _process(delta: float) -> void:
	check_dragging()
	check_state()
	do_state()
	check_sprite()

# ===== 检测拖拽状态 =====

func check_dragging() -> void:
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
				# 第一次拖拽时设置初始位置
				if not _initialized:
					_initial_position = position
					_initialized = true

				drag_original_y = _initial_position.y
				leave_place = 0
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
	# 使用更快的插值速度，让缩放更丝滑
	scale += (n_scale - scale) * 0.2

# ===== 使用卡牌（虚方法，由Card子类实现） =====

## 虚方法：卡牌被使用时触发
## 由Card子类重写，实现具体游戏逻辑（得分、效果等）
func use_card() -> void:
	pass

# ===== 工具函数 =====

func _is_mouse_on_node() -> bool:
	var mouse_pos = get_viewport().get_mouse_position()
	var texture_size = get_texture().get_size() * scale
	# Sprite2D的position是中心点，需要转换为左上角
	var texture_rect = Rect2(global_position - texture_size / 2, texture_size)
	return texture_rect.has_point(mouse_pos)

# 设置初始位置（由CardWheel调用）
func set_initial_position(pos: Vector2) -> void:
	_initial_position = pos
	_initialized = true
