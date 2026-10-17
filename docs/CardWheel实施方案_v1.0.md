# CardWheel 核心模块实施方案 v1.0

**创建日期**: 2026-02-09
**目标**: 修复GDScript实现，与C#源代码保持100%逻辑一致
**优先级**: P0（必须完成）

---

## 📋 问题清单

| 问题ID | 问题描述 | 影响范围 | 优先级 |
|-------|---------|---------|--------|
| #1 | 缺少`handle_add_delete()`异步机制 | 卡牌消失、队列不稳定 | P0 |
| #2 | 缺少`adjust_angle()`角度调整系统 | 无法手动旋转轮盘 | P0 |
| #3 | MouseInput依赖缺失 | 拖拽检测不准确 | P1 |
| #4 | 缺少`calc_mp()`灵敏度计算 | 旋转手感不佳 | P1 |
| #5 | 缺少`rotate_to()`固定角度方法 | 无法程序化控制旋转 | P2 |

---

## 🔧 详细实施方案

### 问题#1: 异步添加/删除机制 ⭐

#### 1.1 问题分析

**当前GDScript实现**:
```gdscript
# ❌ 直接操作，破坏队列稳定性
func add_card(card_id: int, pos: int) -> int:
    if pos >= 0 and pos < cards.size():
        cards.insert(pos, cards[card_id])  # 立即执行！
    return pos
```

**C#源代码设计**:
```csharp
// ✅ 延迟到下一帧处理，避免队列冲突
private int[] add_wait=new int[101];
private int add_wait_num=0;

public int add_card(int card_id,int pos){
    add_wait[add_wait_num++]=card_id;  // 只记录请求
    add_pos[add_wait_num-1]=pos;
    return pos;
}

private void handle_add_delete(){
    // 真正的添加/删除逻辑
}
```

**影响**:
- 卡牌可能从队列中"消失"
- 队列索引可能错乱
- 拖拽中的卡牌被错误删除

#### 1.2 修复步骤

**步骤1**: 添加等待队列变量

```gdscript
# 在card_wheel.gd顶部添加
var add_wait: Array = []          # 等待添加的卡牌ID
var add_pos: Array = []           # 添加位置
var delete_wait: Array = []       # 等待删除的卡牌ID
var add_wait_num: int = 0         # 等待添加数量
var delete_wait_num: int = 0      # 等待删除数量
```

**步骤2**: 修改`add_card()`方法

```gdscript
func add_card(card_id: int, pos: int) -> int:
    # 只记录请求，不立即执行
    add_wait.append(card_id)
    add_pos.append(pos)
    add_wait_num += 1
    return pos
```

**步骤3**: 修改`delete_card()`方法

```gdscript
func delete_card(card_id: int) -> int:
    # 只记录请求，不立即执行
    delete_wait.append(card_id)
    delete_wait_num += 1

    # 返回删除位置（用于后续恢复）
    for j in range(cards.size()):
        if cards[j].card_id == card_id:
            return j
    return 0
```

**步骤4**: 实现`handle_add_delete()`方法

```gdscript
func handle_add_delete() -> void:
    # 处理添加请求
    for i in range(add_wait_num):
        # 遍历父节点的所有子节点
        for child in get_parent().get_children():
            if child is Card:
                var card: Card = child
                if card.card_id == add_wait[i]:
                    cards.insert(add_pos[i], card)
                    break

    add_wait_num = 0
    add_wait.clear()
    add_pos.clear()

    # 处理删除请求
    for i in range(delete_wait_num):
        for j in range(cards.size()):
            if cards[j].card_id == delete_wait[i]:
                cards.remove_at(j)
                break

    delete_wait_num = 0
    delete_wait.clear()
```

**步骤5**: 在`_process()`中调用

```gdscript
func _process(delta: float) -> void:
    handle_add_delete()  # ⭐ 必须在move_cards()之前调用
    move_cards()
    adjust_z_index()
```

#### 1.3 测试验证

```gdscript
# 测试场景1: 添加卡牌
func test_add_card():
    var initial_count = cards.size()
    add_card(5, 2)  # 添加card_id=5到位置2
    # 下一帧检查：卡牌数量应该增加

# 测试场景2: 删除卡牌
func test_delete_card():
    var initial_count = cards.size()
    delete_card(0)  # 删除card_id=0
    # 下一帧检查：卡牌数量应该减少，队列稳定

# 测试场景3: 拖拽中添加
func test_add_while_dragging():
    # 模拟卡牌拖拽
    cards[0].state = 1  # Dragging
    add_card(5, 2)
    # 检查：拖拽不应该被中断
```

---

### 问题#2: 角度调整系统 ⭐

#### 2.1 问题分析

**C#源代码功能**:
```csharp
private void adjust_angle(){
    // 1. 鼠标拖拽背景时旋转轮盘
    // 2. 松开后自动吸附到最近卡牌
    // 3. 支持固定角度模式
}
```

**GDScript实现**: ❌ 完全缺失

**影响**:
- 无法手动旋转轮盘查看其他卡牌
- 缺少自动吸附，体验不丝滑

#### 2.2 修复步骤

**步骤1**: 添加鼠标检测变量

```gdscript
# 在card_wheel.gd顶部添加
var press_angle: float = 0.0
var now_pressed: int = 0
var press_mouse_pos: Vector2
var is_fixed: bool = false
var fixed_angle_index: int = 0
```

**步骤2**: 实现`adjust_angle()`方法

```gdscript
func adjust_angle() -> void:
    # 角度归一化到[0, 2PI]
    if angle > 2 * PI:
        angle -= 2 * PI
    if angle < 0:
        angle += 2 * PI

    # 检测鼠标是否在卡牌上（通过CardWheel的state判断）
    var mouse_on_card := false
    for card in cards:
        if card.state == 1:  # Dragging
            mouse_on_card = true
            break

    # 鼠标按下且不在卡牌上 → 旋转轮盘
    if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and not mouse_on_card:
        if now_pressed == 0:
            press_angle = angle
            press_mouse_pos = get_viewport().get_mouse_position()
        now_pressed = 1

        # 计算新角度：根据鼠标X轴移动
        var mouse_pos = get_viewport().get_mouse_position()
        angle = press_angle + (mouse_pos.x - press_mouse_pos.x) * sa * calc_mp(cards.size())
    else:
        now_pressed = 0

        # 自动吸附到最近卡牌
        var card_num = cards.size()
        if card_num != 0:
            var circle_angle: Array = []
            for i in range(card_num):
                var nf = i * 2 * PI / card_num + PI / 2
                if nf > 2 * PI:
                    nf -= 2 * PI
                circle_angle.append(nf)

            # 找到最近的角度
            var angle_min_index = 0
            for i in range(card_num):
                var ni = min(abs(circle_angle[i] - angle),
                            abs(circle_angle[i] - angle - 2 * PI))
                ni = min(ni, abs(circle_angle[i] - angle + 2 * PI))

                var nj = min(abs(circle_angle[angle_min_index] - angle),
                            abs(circle_angle[angle_min_index] - angle - 2 * PI))
                nj = min(nj, abs(circle_angle[angle_min_index] - angle + 2 * PI))

                if ni < nj:
                    angle_min_index = i

            # 固定角度模式
            if is_fixed:
                if angle_min_index == fixed_angle_index:
                    is_fixed = false
                else:
                    angle_min_index = fixed_angle_index

            # 平滑吸附
            var angle_min = circle_angle[angle_min_index]
            angle += (angle_min - angle) * a_angle
```

**步骤3**: 实现`calc_mp()`灵敏度计算

```gdscript
func calc_mp(n_count: int) -> float:
    if n_count == 0:
        return 1.0
    else:
        return pow(6.0 / n_count, 0.7) * 1.2
```

**步骤4**: 实现`rotate_to()`固定角度方法

```gdscript
func rotate_to(fp: int) -> void:
    var card_num = cards.size()
    is_fixed = true
    fixed_angle_index = fp
```

**步骤5**: 在`_process()`中调用

```gdscript
func _process(delta: float) -> void:
    handle_add_delete()
    move_cards()
    adjust_z_index()
    adjust_angle()  # ⭐ 添加这一行
```

#### 2.3 测试验证

```gdscript
# 测试场景1: 手动旋转
func test_manual_rotation():
    var initial_angle = angle
    # 模拟鼠标拖拽背景
    press_mouse_pos = Vector2(100, 100)
    angle = press_angle + (200 - 100) * sa * calc_mp(cards.size())
    # 检查：angle应该改变

# 测试场景2: 自动吸附
func test_auto_snap():
    angle = 1.0  # 设置一个随机角度
    # 运行adjust_angle()
    # 检查：angle应该吸附到最近的卡牌角度

# 测试场景3: 固定角度
func test_fixed_angle():
    rotate_to(2)  # 旋转到卡牌2
    # 检查：轮盘应该旋转并固定在卡牌2
```

---

### 问题#3: MouseInput依赖处理

#### 3.1 问题分析

**C#依赖**:
```csharp
MouseInput.get_mouse_input().is_mouse_press
MouseInput.get_mouse_input().mouse_on_node_name
```

**GDScript现状**: 自己实现了`_is_mouse_on_node()`

**影响**:
- 当前实现可能不够准确
- 需要测试验证

#### 3.2 解决方案

**方案A**: 简化版（推荐用于测试）

保持当前`_is_mouse_on_node()`实现，验证准确性：

```gdscript
func _is_mouse_on_node() -> bool:
    var mouse_pos = get_viewport().get_mouse_position()
    var texture_size = get_texture().get_size() * scale
    var texture_rect = Rect2(global_position - texture_size / 2, texture_size)
    return texture_rect.has_point(mouse_pos)
```

**方案B**: 完整版（实现全局MouseInput）

创建全局MouseInput单例：

```gdscript
# mouse_input.gd
extends Node

class_name MouseInput

static var instance: MouseInput

var is_mouse_press: bool = false
var mouse_pos: Vector2
var mouse_on_node_name: String = ""

func _init():
    instance = self

func _input(event: InputEvent) -> void:
    if event is InputEventMouseButton:
        is_mouse_press = event.pressed
        mouse_pos = event.position

static func get_mouse_input() -> MouseInput:
    return instance
```

**建议**: 先用方案A测试，如果发现问题再实现方案B。

---

### 问题#4: calc_mp()灵敏度计算

#### 4.1 功能说明

根据卡牌数量动态调整旋转灵敏度：

```gdscript
func calc_mp(n_count: int) -> float:
    if n_count == 0:
        return 1.0
    else:
        # 卡牌越多，灵敏度越低
        return pow(6.0 / n_count, 0.7) * 1.2
```

**示例**:
- 5张卡牌：calc_mp(5) ≈ 1.45
- 10张卡牌：calc_mp(10) ≈ 0.89
- 20张卡牌：calc_mp(20) ≈ 0.54

#### 4.2 验证方法

```gdscript
func test_calc_mp():
    print("5张卡牌灵敏度: ", calc_mp(5))
    print("10张卡牌灵敏度: ", calc_mp(10))
    print("20张卡牌灵敏度: ", calc_mp(20))

    # 预期：卡牌越多，灵敏度越低
    assert(calc_mp(5) > calc_mp(10))
    assert(calc_mp(10) > calc_mp(20))
```

---

### 问题#5: rotate_to()固定角度方法

#### 5.1 功能说明

程序化控制轮盘旋转到指定卡牌：

```gdscript
func rotate_to(fp: int) -> void:
    var card_num = cards.size()
    if fp >= 0 and fp < card_num:
        is_fixed = true
        fixed_angle_index = fp
```

#### 5.2 使用场景

```gdscript
# 示例1: 旋转到第一张卡牌
CardWheel.get_wheel().rotate_to(0)

# 示例2: 旋转到最后一张卡牌
CardWheel.get_wheel().rotate_to(cards.size() - 1)

# 示例3: 旋转到随机卡牌
CardWheel.get_wheel().rotate_to(randi() % cards.size())
```

---

## 📊 实施优先级

### Phase 1: 核心功能修复（P0）⭐

**目标**: 解决卡牌消失和基础旋转问题

- [ ] 问题#1: 异步添加/删除机制
- [ ] 问题#2: 角度调整系统（基础版）

**预计时间**: 1-2小时

**验收标准**:
- ✅ 卡牌不再从队列中消失
- ✅ 可以通过拖拽背景旋转轮盘
- ✅ 松开后自动吸附到最近卡牌

### Phase 2: 完整功能实现（P1）

**目标**: 实现所有C#功能

- [ ] 问题#2: 角度调整系统（完整版，含固定角度）
- [ ] 问题#3: MouseInput（如需要）
- [ ] 问题#4: calc_mp()灵敏度优化

**预计时间**: 1小时

**验收标准**:
- ✅ 旋转手感与C#版本一致
- ✅ 可以程序化控制旋转（`rotate_to()`）
- ✅ 灵敏度根据卡牌数量动态调整

### Phase 3: 测试与优化（P2）

**目标**: 全面测试和性能优化

- [ ] 单元测试（添加、删除、旋转）
- [ ] 集成测试（拖拽+旋转组合）
- [ ] 性能优化（帧率、内存）

**预计时间**: 1小时

**验收标准**:
- ✅ 所有单元测试通过
- ✅ 保持60FPS
- ✅ 无内存泄漏

---

## 🧪 测试计划

### 单元测试

```gdscript
# test_card_wheel.gd
extends "res://addons/gut/test.gd"

func test_add_card_async():
    var wheel = CardWheel.new()
    wheel.add_card(5, 2)
    # 验证：下一帧后卡牌被正确添加

func test_delete_card_async():
    var wheel = CardWheel.new()
    wheel.delete_card(0)
    # 验证：下一帧后卡牌被正确删除

func test_angle_adjustment():
    var wheel = CardWheel.new()
    wheel.angle = 1.0
    wheel.adjust_angle()
    # 验证：角度被吸附到最近卡牌
```

### 集成测试

```gdscript
func test_drag_and_rotate():
    # 拖拽卡牌时，轮盘不应该旋转
    cards[0].state = 1  # Dragging
    var initial_angle = angle
    # 模拟鼠标拖拽背景
    # 验证：angle保持不变

func test_add_while_dragging():
    # 拖拽中添加卡牌
    cards[0].state = 1
    add_card(5, 2)
    # 验证：拖拽不中断，下一帧卡牌被添加
```

### 性能测试

```gdscript
func test_performance():
    # 添加100张卡牌
    for i in range(100):
        add_card(i, i)

    # 检查帧率
    assert(Performance.get_monitor(Performance.TIME_FPS) > 55)
```

---

## 📝 实施记录

### 2026-02-09

**状态**: 分析完成，待实施

**已完成**:
- ✅ 深度分析C#源代码
- ✅ 对比GDScript实现差异
- ✅ 创建翻译标准文档
- ✅ 创建实施方案文档

**待完成**:
- ⏳ 实施Phase 1: 核心功能修复
- ⏳ 实施Phase 2: 完整功能实现
- ⏳ 实施Phase 3: 测试与优化

---

**创建者**: 张岚 (Claude Sonnet 4.5)
**版本**: v1.0
**最后更新**: 2026-02-09
