##
# [INPUT]: 无（全局事件系统）
# [OUTPUT]: 提供全局事件signal，用于模块间解耦通信
# [POS]: AutoLoad单例，事件驱动架构的核心
#
# [PROTOCOL]: Once file logic changes, must sync this Header and parent CLAUDE.md
##

## EventBus.gd
## 全局事件总线系统，用于模块间解耦通信
## 必须配置为AutoLoad才能全局访问

extends Node

## ========== 卡牌相关 ==========

## 卡牌创建完成
signal card_created(card: Card)

## 卡牌被使用
signal card_used(card: Card)

## 卡牌被销毁
signal card_destroyed(card: Card)

## ========== 分数相关 ==========

## 分数变化
## old_score: 变化前的分数
## new_score: 变化后的分数
signal score_changed(old_score: int, new_score: int)

## 连击数变化
## old_combo: 变化前的连击数
## new_combo: 变化后的连击数
signal combo_changed(old_combo: int, new_combo: int)

## ========== 特效相关 ==========

## 特效请求
## effect_type: 特效类型（EffectManager.Type枚举）
## card_level: 卡牌等级（影响特效强度）
signal effect_requested(effect_type: int, card_level: int)

## 特效开始播放
## effect_node: 特效节点
signal effect_started(effect_node: Node)

## 特效播放完成
## effect_node: 特效节点
signal effect_finished(effect_node: Node)

## ========== 游戏流程相关 ==========

## 关卡开始
## level_id: 关卡ID
signal level_started(level_id: int)

## 关卡完成
## level_id: 关卡ID
signal level_completed(level_id: int)

## 游戏结束
## score: 最终分数
signal game_over(score: int)

## ========== 存档相关 ==========

## 局内存档触发（每关完成）
signal save_level_requested()

## 局外存档触发（每局结束）
signal save_meta_requested()

## ========== 工具函数 ==========

## 辅助函数：连接信号并自动断开（可选）
## 使用示例：
## EventBus.connect_once(EventBus.score_changed, self._on_score_changed)
func connect_once(sig: Signal, callable: Callable) -> void:
	sig.connect(callable)
	# TODO: 可以添加自动断开逻辑
