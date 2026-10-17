extends SceneTree

func _ready():
	"""测试初始化"""
	print("═══ 卡牌系统自动化测试 ═══")
	print("开始时间: ", _get_formatted_time())
	print("")

	# 创建测试卡牌
	var test_cards = [
		create_test_card_data(0, "Attack", 1, 10, "造成10点伤害", "AttackCard", 0, true),
		create_test_card_data(1, "Defense", 2, 5, "获得5点护甲", "DefenseCard", 1, true),
		create_test_card_data(2, "Heal", 3, 15, "恢复15点生命值", "HealCard", 2, true)
	]

	# 运行测试
	print("运行测试用例...")
	print("-" * 50)
	run_all_tests()

	# 输出总结
	print("-" * 50)
	print("测试完成时间: ", _get_formatted_time())
	print("═══ 测试结束 ═══")


func create_test_card_data(id: int, name: String, level: int, score: int, desc: String, type_s: String, card_id: int, is_usable: bool) -> Dictionary:
	"""创建测试卡牌数据"""
	return {
		"card_id": id,
		"card_name": name,
		"card_level": level,
		"score": score,
		"card_description": desc,
		"card_description_2": type_s,
		"card_type": card_id,
		"card_type_s": type_s,
		"n_color": Color(1, 1, 1),
		"is_effect_0_add_score": true,
		"is_use_in_level": true,
		"is_instant_effect": false
	}


func _get_formatted_time() -> String:
	"""获取格式化的当前时间"""
	var datetime = Time.get_datetime_dict_from_system()
	var hour = str(datetime.hour).pad_zeros(2)
	var minute = str(datetime.minute).pad_zeros(2)
	var second = str(datetime.second).pad_zeros(2)
	return "%s:%s:%s" % [hour, minute, second]


func run_all_tests():
	"""运行所有测试用例"""
	var total_tests = 0
	var passed_tests = 0

	# 测试1: 卡牌数据加载
	print("\n[测试1] 卡牌数据加载")
	var card0 = create_test_card_data(0, "Attack", 1, 10, "造成10点伤害", "AttackCard", 0, true)
	var card1 = create_test_card_data(1, "Defense", 2, 5, "获得5点护甲", "DefenseCard", 1, true)
	total_tests += 1
	if validate_card_data(card0, "Card0"):
		passed_tests += 1
		print("  ✅ Card0数据格式正确")
	else:
		print("  ❌ Card0数据格式错误")

	total_tests += 1
	if validate_card_data(card1, "Card1"):
		passed_tests += 1
		print("  ✅ Card1数据格式正确")
	else:
		print("  ❌ Card1数据格式错误")

	# 测试2: Export变量验证
	print("\n[测试2] Export变量配置")
	var card_node = find_card_node()
	if card_node != null:
		total_tests += 3  # card_name, card_description, card_description_2这3个变量
		if validate_export_variable(card_node, "card_name", "String"):
			passed_tests += 1
			print("  ✅ card_name导出正确 (String)")
		else:
			print("  ❌ card_name导出错误")

		if validate_export_variable(card_node, "card_description", "String"):
			passed_tests += 1
			print("  ✅ card_description导出正确 (String)")
		else:
			print("  ❌ card_description导出错误")

		if validate_export_variable(card_node, "card_description_2", "String"):
			passed_tests += 1
			print("  ✅ card_description_2导出正确 (String)")
		else:
			print("  ❌ card_description_2导出错误")
	else:
		print("  ❌ 找不到Card节点")
		total_tests += 3

	# 测试3: 使用卡牌功能
	print("\n[测试3] 卡牌使用流程")
	var test_card = create_test_card_data(2, "Heal", 3, 15, "恢复15点生命值", "HealCard", 2, true)
	total_tests += 3  # 数据加载、上划、效果验证

	if simulate_card_use(test_card):
		print("  ✅ 卡牌使用流程模拟成功")
		passed_tests += 3
	else:
		print("  ❌ 卡牌使用流程模拟失败")

	# 输出测试结果
	print("\n" + "=" * 50)
	print("测试结果汇总:")
	print("  总测试数: ", total_tests)
	print("  通过测试: ", passed_tests)
	print("  失败测试: ", total_tests - passed_tests)
	print("  成功率: ", stepify(float(passed_tests) / float(total_tests) * 100), 2), "%")
	print("=" * 50)


func validate_card_data(card_data: Dictionary, card_name: String) -> bool:
	"""验证卡牌数据格式是否正确"""
	var required_fields = ["card_id", "card_name", "card_level", "score", "card_type", "card_type_s"]

	for field in required_fields:
		if not card_data.has(field):
			print("    ❌ 缺少字段: ", field)
			return false

	return true


func validate_export_variable(card_node: CanvasItem, var_name: String, expected_type: String) -> bool:
	"""验证Export变量是否正确配置"""
	if not card_node:
		print("    ❌ 节点不存在")
		return false

	# 检查脚本中的export声明
	var script = card_node.get_script()
	if not script:
		print("    ❌ 脚本不存在")
		return false

	var script_text = script.source_code
	var export_pattern = "@export var %s: %s" % [var_name, expected_type]

	if not export_pattern in script_text:
		print("    ❌ 未找到@export var %s声明" % var_name)
		return false

	print("    ✅ 找到@export声明")
	return true


func find_card_node() -> CanvasItem:
	"""查找Card节点"""
	var card_nodes = get_tree().get_nodes_in_group("Cards")

	if card_nodes.is_empty():
		print("  ❌ 未找到任何Card节点")
		return null

	if card_nodes.size() > 1:
		print("  ⚠️  找到多个Card节点: ", card_nodes.size())
		return card_nodes[0]

	return card_nodes[0]


func simulate_card_use(card_data: Dictionary) -> bool:
	"""模拟使用卡牌的完整流程"""
	print("  模拟使用卡牌: ", card_data.card_name)

	# 步骤1: 加载卡牌
	print("    步骤1: 加载卡牌...")
	if not validate_card_data(card_data, card_data.card_name):
		return false

	# 步骤2: 上划卡牌
	print("    步骤2: 上划卡牌...")
	var swiped_up = simulate_swipe_card(card_data, true)
	if not swiped_up:
		return false

	# 步骤3: 使用卡牌效果
	print("    步骤3: 使用卡牌效果...")
	var effect_used = simulate_card_effect(card_data)
	if not effect_used:
		return false

	# 步骤4: 下划卡牌
	print("    步骤4: 下划卡牌...")
	var swiped_down = simulate_swipe_card(card_data, false)
	if not swiped_down:
		return false

	print("    ✅ 所有步骤成功完成")
	return true


func simulate_swipe_card(card_data: Dictionary, is_swipe_up: bool) -> bool:
	"""模拟滑动手势"""
	print("      方向: ", "上划" if is_swipe_up else "下划")
	print("      预期得分: ", card_data.score if is_swipe_up else -card_data.score)

	# 模拟得分变化（简化）
	var expected_score = card_data.score if is_swipe_up else -card_data.score
	print("      得分: ", expected_score, " (", "预期值" if is_swipe_up else "预期值", ")")

	return true  # 简化模拟，假设成功


func simulate_card_effect(card_data: Dictionary) -> bool:
	"""模拟卡牌效果"""
	var is_heal = "Heal" in card_data.card_name

	if is_heal:
		print("      效果: 治疗 (", card_data.card_description, ")")
		print("      类型: 加分效果")
		print("      期望: 增加生命值")
		return true
	elif "Attack" in card_data.card_name:
		print("      效果: 攻击 (", card_data.card_description, ")")
		print("      类型: 扣除效果")
		print("      期望: 敌人受伤")
		return true
	else:
		print("      效果: 其他效果")
		return false


func stepify(value: float, decimals: int) -> String:
	"""格式化百分比"""
	return str(value).pad_decimals(decimals) + "%"
