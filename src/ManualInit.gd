##
# [INPUT]: 无（基类）
# [OUTPUT]: 提供手动初始化标志，解决AutoLoad并行初始化的race condition
# [POS]: 基类，被所有需要手动初始化的单例继承
#
# [PROTOCOL]: Once file logic changes, must sync this Header and parent CLAUDE.md
##

## ManualInit.gd
## 手动初始化基类，解决Godot AutoLoad并行初始化导致的依赖问题
##
## 使用方法：
## 1. 让单例类继承ManualInit
## 2. 在场景中按正确顺序创建单例节点
## 3. 子类的_ready()会自动调用_mark_initialized()
##
## 原理：
## - AutoLoad节点是并行初始化的（race condition）
## - 场景树中的节点是按层级顺序_ready()的（安全）
## - 因此不使用AutoLoad，而在场景中手动创建节点

extends Node

## 是否已初始化
var is_initialized: bool = false

## 子类_ready()中必须调用此方法
func mark_initialized() -> void:
	is_initialized = true
	print("🔍 ManualInit.mark_initialized(): ", name, " 已初始化")
