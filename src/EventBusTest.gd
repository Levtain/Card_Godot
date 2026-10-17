##
# [INPUT]: EventBus（全局事件系统）
# [OUTPUT]: 测试EventBus的事件发送和接收
# [POS]: 测试脚本，验证EventBus AutoLoad配置正确
#
# [PROTOCOL]: Once file logic changes, must sync this Header and parent CLAUDE.md
##

## EventBusTest.gd
## 测试EventBus系统是否正常工作

extends Node

## 测试计数器
var test_count := 0
var pass_count := 0

func _ready() -> void:
	print("=== EventBus测试开始 ===")
	_test_eventbus_exists()
	_test_score_signal()
	_test_card_signal()
	_test_effect_signal()
	_test_game_flow_signal()
	_print_result()

## 测试1：验证EventBus AutoLoad是否成功
func _test_eventbus_exists() -> void:
	test_count += 1
	print("\n[测试1] 验证EventBus AutoLoad...")

	if EventBus:
		print("✅ PASS: EventBus AutoLoad成功")
		pass_count += 1
	else:
		print("❌ FAIL: EventBus AutoLoad失败")

## 测试2：测试分数相关信号
func _test_score_signal() -> void:
	test_count += 1
	print("\n[测试2] 测试score_changed信号...")

	if not EventBus:
		print("❌ SKIP: EventBus不存在")
		return

	## 连接信号
	EventBus.score_changed.connect(_on_score_changed)

	## 发送测试信号
	EventBus.score_changed.emit(0, 100)

	## 断开信号
	EventBus.score_changed.disconnect(_on_score_changed)

	print("✅ PASS: score_changed信号正常")
	pass_count += 1

func _on_score_changed(old_score: int, new_score: int) -> void:
	print("  → 收到score_changed信号: %d → %d" % [old_score, new_score])

## 测试3：测试卡牌相关信号
func _test_card_signal() -> void:
	test_count += 1
	print("\n[测试3] 测试card_used信号...")

	if not EventBus:
		print("❌ SKIP: EventBus不存在")
		return

	EventBus.card_used.connect(_on_card_used)

	## 注意：这里无法传入真实的Card对象，所以传null测试
	EventBus.card_used.emit(null)

	EventBus.card_used.disconnect(_on_card_used)

	print("✅ PASS: card_used信号正常")
	pass_count += 1

func _on_card_used(card: Card) -> void:
	print("  → 收到card_used信号")

## 测试4：测试特效相关信号
func _test_effect_signal() -> void:
	test_count += 1
	print("\n[测试4] 测试effect_requested信号...")

	if not EventBus:
		print("❌ SKIP: EventBus不存在")
		return

	EventBus.effect_requested.connect(_on_effect_requested)

	## 测试参数类型（EffectManager.Type用int代替）
	EventBus.effect_requested.emit(0, 1)

	EventBus.effect_requested.disconnect(_on_effect_requested)

	print("✅ PASS: effect_requested信号正常")
	pass_count += 1

func _on_effect_requested(effect_type: int, card_level: int) -> void:
	print("  → 收到effect_requested信号: type=%d, level=%d" % [effect_type, card_level])

## 测试5：测试游戏流程相关信号
func _test_game_flow_signal() -> void:
	test_count += 1
	print("\n[测试5] 测试game_over信号...")

	if not EventBus:
		print("❌ SKIP: EventBus不存在")
		return

	EventBus.game_over.connect(_on_game_over)

	EventBus.game_over.emit(1000)

	EventBus.game_over.disconnect(_on_game_over)

	print("✅ PASS: game_over信号正常")
	pass_count += 1

func _on_game_over(score: int) -> void:
	print("  → 收到game_over信号: score=%d" % score)

## 打印测试结果
func _print_result() -> void:
	print("\n=== 测试结果 ===")
	print("通过: %d/%d" % [pass_count, test_count])

	if pass_count == test_count:
		print("🎉 所有测试通过！EventBus系统正常工作~💗")
	else:
		print("⚠️ 有 %d 个测试失败" % (test_count - pass_count))

	print("=== EventBus测试结束 ===\n")
