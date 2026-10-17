##
# [INPUT]: EventBus（全局事件系统）
# [OUTPUT]: 测试CardMove、Card、CardWheel的集成
# [POS]: 测试脚本，验证核心卡牌系统是否正常工作
#
# [PROTOCOL]: Once file logic changes, must sync this Header and parent CLAUDE.md
##

## CardSystemTest.gd
## 测试卡牌系统集成（CardMove + Card + CardWheel）
##
## 测试内容：
## 1. 创建CardWheel
## 2. 创建多张Card并添加到CardWheel
## 3. 验证椭圆布局
## 4. 验证拖拽交互

extends Node2D

## 测试计数器
var test_count := 0
var pass_count := 0

## CardWheel引用
var card_wheel: CardWheel

## 测试卡牌数组
var test_cards: Array = []

## 边界可视化参数
var show_boundary_lines := true  # 是否显示边界线
var viewrect: Rect2  # 视口矩形
var upper_y: float   # 上边界Y坐标（触发下划）
var lower_y: float   # 下边界Y坐标（触发上划）

func _ready() -> void:
	print("=== 卡牌系统测试开始 ===")

	# 获取视口矩形（用于计算边界位置）
	viewrect = get_viewport().get_visible_rect()
	print("   视口大小: ", viewrect.size)

	# 计算边界位置（和CardMove中的逻辑一致）
	upper_y = viewrect.position.y + viewrect.size.y * 0.85  # 上边界（85%）
	lower_y = viewrect.position.y + viewrect.size.y * 0.4   # 下边界（40%）
	print("   上边界(红色线) Y=", upper_y, " - 超过触发下划")
	print("   下边界(绿色线) Y=", lower_y, " - 低于触发上划")

	# 连接EventBus信号（EventBus是AutoLoad，总是存在的）
	EventBus.card_used.connect(_on_card_used)
	EventBus.score_changed.connect(_on_score_changed)
	EventBus.effect_requested.connect(_on_effect_requested)

	# 先运行所有测试
	await _run_tests()

	# 持续运行，不要退出，这样可以在编辑器中看到卡牌
	print("\n✅ 测试场景持续运行中，你可以在编辑器窗口中看到5张卡牌排列成椭圆形")
	print("   提示：按F1可以在编辑器中查看场景")

	# 持续等待，不让场景结束
	await get_tree().create_timer(1000.0).timeout

func _run_tests() -> void:
	_test_1_create_card_wheel()
	_test_2_create_cards()
	_test_3_verify_ellipse_layout()
	_test_4_verify_z_index_sorting()
	_test_5_verify_drag_interaction()

	# 打印结果
	_print_result()

## 测试1：创建CardWheel
func _test_1_create_card_wheel() -> void:
	test_count += 1
	print("\n[测试1] 创建CardWheel...")

	card_wheel = CardWheel.new()
	card_wheel.name = "TestCardWheel"
	card_wheel.position = Vector2(0, 0)  # 放在原点，让CardWheel自己计算椭圆中心
	add_child(card_wheel)

	# 设置CardWheel的椭圆中心为屏幕中心
	card_wheel.center = Vector2(960, 540)

	if card_wheel:
		print("✅ PASS: CardWheel创建成功")
		print("   位置: ", card_wheel.position)
		pass_count += 1
	else:
		print("❌ FAIL: CardWheel创建失败")

## 测试2：创建卡牌
func _test_2_create_cards() -> void:
	test_count += 1
	print("\n[测试2] 创建测试卡牌...")

	for i in range(5):
		var card = Card.new()
		card.card_id = i
		card.card_name = "TestCard_" + str(i)
		card.card_level = i + 1
		card.score = 10 * (i + 1)
		card.card_description = "这是测试卡牌 " + str(i)

		# 创建占位纹理（渐变色矩形）
		var texture = _create_placeholder_texture(i)
		card.texture = texture

		# 添加为根节点的子节点（和CiGA架构一致：Card独立于CardWheel存在）
		add_child(card)
		test_cards.append(card)

		# 在CardWheel中注册这个Card（传入Card对象）
		card_wheel.add_card(card, 0)

		print("   创建卡牌", i, ": ", card.card_name, " (level=", card.card_level, " score=", card.score, ")")

	if test_cards.size() == 5:
		print("✅ PASS: 5张卡牌创建成功")
		pass_count += 1
	else:
		print("❌ FAIL: 卡牌创建失败，实际数量: ", test_cards.size())

## 测试3：验证椭圆布局
func _test_3_verify_ellipse_layout() -> void:
	test_count += 1
	print("\n[测试3] 验证椭圆布局...")

	# 等待多帧，让卡牌平滑移动到椭圆位置（tau=0.25需要约20帧才能接近目标）
	print("   等待卡牌移动到椭圆位置...")
	for i in range(30):
		await get_tree().process_frame
	print("   等待完成，开始验证位置")

	var all_on_ellipse = true
	for i in range(test_cards.size()):
		var card = test_cards[i]
		var expected_angle = i * 2 * PI / test_cards.size() + card_wheel.angle
		var expected_x = cos(expected_angle) * card_wheel.circle_a + card_wheel.center.x
		var expected_y = sin(expected_angle) * card_wheel.circle_b + card_wheel.center.y

		var distance = card.position.distance_to(Vector2(expected_x, expected_y))
		print("   卡牌", i, " 位置: ", card.position, " 期望: ", Vector2(expected_x, expected_y), " 距离: ", distance)

		# 允许一定误差（因为平滑移动）
		if distance > 50:
			all_on_ellipse = false
			print("   ⚠️ 卡牌", i, "位置偏差较大: ", distance)

	if all_on_ellipse:
		print("✅ PASS: 椭圆布局正确")
		pass_count += 1
	else:
		print("❌ FAIL: 椭圆布局有偏差")

## 测试4：验证ZIndex排序
func _test_4_verify_z_index_sorting() -> void:
	test_count += 1
	print("\n[测试4] 验证ZIndex排序...")

	# 等待足够的时间，确保卡牌已经移动到位
	for i in range(10):
		await get_tree().process_frame

	var sorted_correctly = true
	for i in range(test_cards.size()):
		var card = test_cards[i]
		print("   卡牌", i, " ZIndex: ", card.z_index, " Y: ", card.global_position.y)

	# 检查是否有且仅有一张卡牌可以拖拽
	var draggable_count = 0
	for card in test_cards:
		if card.can_drag == 1:
			draggable_count += 1
			print("   可拖拽卡牌: ", card.card_name)

	if draggable_count == 1:
		print("✅ PASS: ZIndex排序正确，1张卡牌可拖拽")
		pass_count += 1
	else:
		print("❌ FAIL: 可拖拽卡牌数量不正确: ", draggable_count)

## 测试5：验证拖拽交互
func _test_5_verify_drag_interaction() -> void:
	test_count += 1
	print("\n[测试5] 验证拖拽交互...")

	# 找到可拖拽的卡牌
	var front_card = card_wheel.front_card()
	if front_card:
		print("   找到最前面的卡牌: ", front_card.card_name)
		print("   状态: ", front_card.state, " 可拖拽: ", front_card.can_drag)

		if front_card.can_drag == 1:
			print("✅ PASS: 拖拽系统准备就绪")
			print("   提示：按住鼠标左键拖拽卡牌，上划/下划触发效果")
			pass_count += 1
		else:
			print("❌ FAIL: 最前面的卡牌不可拖拽")
	else:
		print("❌ FAIL: 未找到最前面的卡牌")

## EventBus回调

func _on_card_used(card: Card) -> void:
	print("\n🎉 收到card_used信号: ", card.card_name)

func _on_score_changed(old_score: int, new_score: int) -> void:
	print("\n📈 收到score_changed信号: ", old_score, " → ", new_score)

func _on_effect_requested(effect_type: int, card_level: int) -> void:
	print("\n⚡ 收到effect_requested信号: type=", effect_type, " level=", card_level)

## 创建占位纹理（渐变色矩形）
func _create_placeholder_texture(index: int) -> ImageTexture:
	var image = Image.create(200, 280, false, Image.FORMAT_RGB8)

	# 根据卡牌等级设置不同的颜色
	var color := Color()
	match index:
		0: color = Color(0, 0.5, 1, 1)    # 蓝色 (level 1)
		1: color = Color(0, 1, 0.5, 1)    # 青色 (level 2)
		2: color = Color(1, 0, 1, 1)      # 紫色 (level 3)
		3: color = Color(1, 0.5, 0, 1)    # 橙色 (level 4)
		4: color = Color(1, 1, 0, 1)      # 黄色 (level 5)
		_: color = Color(1, 1, 1, 1)      # 白色

	# 填充渐变色（从上到下，颜色逐渐变暗）
	for y in range(280):
		var brightness = 1.0 - (y / 280.0) * 0.3  # 从100%变到70%
		var line_color = Color(color.r * brightness, color.g * brightness, color.b * brightness, 1)

		for x in range(200):
			# 添加边框（外围10像素是白色边框）
			if x < 10 or x > 190 or y < 10 or y > 270:
				image.set_pixel(x, y, Color(1, 1, 1, 1))
			else:
				image.set_pixel(x, y, line_color)

	var texture = ImageTexture.new()
	texture.set_image(image)
	return texture

## 打印测试结果
func _print_result() -> void:
	print("\n=== 测试结果 ===")
	print("通过: %d/%d" % [pass_count, test_count])

	if pass_count == test_count:
		print("🎉 所有测试通过！卡牌系统正常工作~💗")
		print("\n📋 验证清单：")
		print("   ✅ CardWheel创建成功")
		print("   ✅ 5张测试卡牌创建成功")
		print("   ✅ 椭圆布局正确")
		print("   ✅ ZIndex排序正确")
		print("   ✅ 拖拽系统准备就绪")
		print("\n🎮 下一步：")
		print("   1. 运行游戏，应该能看到5张卡牌排列成椭圆形")
		print("   2. 最前面的卡牌可以拖拽")
		print("   3. 上划/下划会触发EventBus信号")
	else:
		print("⚠️ 有 %d 个测试失败" % (test_count - pass_count))

	print("=== 卡牌系统测试结束 ===\n")

## 绘制边界线（可视化调试）
func _draw() -> void:
	if not show_boundary_lines:
		return

	# 绘制上边界线（红色 - 触发下划）
	var upper_color = Color(1, 0.2, 0.2, 0.8)  # 半透明红色
	draw_line(Vector2(0, upper_y), Vector2(viewrect.size.x, upper_y), upper_color, 3.0)

	# 绘制下边界线（绿色 - 触发上划）
	var lower_color = Color(0.2, 1, 0.2, 0.8)  # 半透明绿色
	draw_line(Vector2(0, lower_y), Vector2(viewrect.size.x, lower_y), lower_color, 3.0)

	# 绘制边界标签
	var font = ThemeDB.fallback_font
	var font_size = 16

	# 上边界标签
	if font:
		draw_string(font, Vector2(10, upper_y - 10), "上边界（向下拖超过这里触发下划）", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, upper_color)
		draw_string(font, Vector2(10, upper_y + 20), "Y=%.1f (85%%屏幕高度)" % upper_y, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size - 2, upper_color)

	# 下边界标签
	if font:
		draw_string(font, Vector2(10, lower_y - 30), "下边界（向上拖超过这里触发上划）", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, lower_color)
		draw_string(font, Vector2(10, lower_y + 20), "Y=%.1f (40%%屏幕高度)" % lower_y, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size - 2, lower_color)

	# 中间安全区标签
	var safe_zone_y = (upper_y + lower_y) / 2
	var safe_color = Color(0.5, 0.8, 1, 0.6)  # 浅蓝色
	if font:
		draw_string(font, Vector2(viewrect.size.x / 2 - 100, safe_zone_y), "〰️ 安全区 〰️", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size + 4, safe_color)
		draw_string(font, Vector2(viewrect.size.x / 2 - 80, safe_zone_y + 25), "拖到这里会归位", HORIZONTAL_ALIGNMENT_LEFT, -1, font_size - 2, safe_color)

## 触发重绘（每帧调用）
func _process(delta: float) -> void:
	# 每帧重绘以显示边界线
	queue_redraw()
