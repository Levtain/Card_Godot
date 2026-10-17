# C# 到 GDScript 翻译标准 v1.0

**创建日期**: 2026-02-09
**适用项目**: Card_Godot (命運戰場 - Theater of Kismet)
**源项目**: Godot 4.1 + C#
**目标项目**: Godot 4.6 + GDScript

---

## 📋 目录

1. [核心翻译原则](#核心翻译原则)
2. [数据类型映射](#数据类型映射)
3. [API调用映射](#api调用映射)
4. [设计模式翻译](#设计模式翻译)
5. [常见陷阱与解决方案](#常见陷阱与解决方案)
6. [验证清单](#验证清单)

---

## 🎯 核心翻译原则

### 原则1: 100%逻辑等价 ⭐

**错误做法**: "理解了大概意思，重新实现一个类似的"

**正确做法**: "逐行翻译，保持逻辑完全一致"

```csharp
// C#源代码
Vector2 pi=cards[i].Position;
Vector2 dest=circle_p[i]-pi;
cards[i].Position+=(dest-pi)*tau;
```

```gdscript
# ✅ 正确翻译：保持数学逻辑完全一致
var pi = cards[i].position
var dest = circle_p[i] - pi
cards[i].position += (dest - pi) * tau

# ❌ 错误翻译：虽然结果一样，但改变了实现方式
cards[i].position = cards[i].position.lerp(circle_p[i], tau)
```

### 原则2: 保留所有异步机制 ⭐

**C#模式**: 使用等待队列延迟处理

```csharp
// C#源代码
private int[] add_wait=new int[101];
private int add_wait_num=0;

public int add_card(int card_id,int pos){
    add_wait[add_wait_num++]=card_id;  // 只记录请求
    add_pos[add_wait_num-1]=pos;
    return pos;
}

private void handle_add_delete(){
    for(int i=0;i<add_wait_num;i++){
        // 真正的添加逻辑在这里
    }
    add_wait_num=0;
}
```

```gdscript
# ✅ 正确翻译：完全保留等待队列机制
var add_wait: Array[int] = []
var add_wait_num: int = 0

func add_card(card_id: int, pos: int) -> int:
    add_wait.append(card_id)  # 只记录请求
    add_pos.append(pos)
    add_wait_num += 1
    return pos

func handle_add_delete():
    for i in range(add_wait_num):
        # 真正的添加逻辑在这里
    add_wait_num = 0

# ❌ 错误翻译：直接操作，破坏了异步机制
func add_card(card_id: int, pos: int) -> int:
    cards.insert(pos, cards[card_id])  # 立即执行！
    return pos
```

### 原则3: 保留所有复杂算法 ⭐

**C#模式**: 自动吸附算法

```csharp
// C#源代码：复杂的角度吸附逻辑
float ni=(float)Math.Min(Math.Abs(circle_angle[i]-angle),
                         Math.Abs(circle_angle[i]-angle-2*Math.PI));
ni=(float)Math.Min(ni,Math.Abs(circle_angle[i]-angle+2*Math.PI));
// ... 比较所有角度差值，找到最近的
```

```gdscript
# ✅ 正确翻译：保留所有计算步骤
var ni = min(abs(circle_angle[i] - angle),
             abs(circle_angle[i] - angle - 2 * PI))
ni = min(ni, abs(circle_angle[i] - angle + 2 * PI))
# ... 后续比较逻辑

# ❌ 错误翻译：简化算法，丢失精度
var ni = abs(circle_angle[i] - angle)
if ni < 0.1:
    angle_min_index = i
```

### 原则4: 保留所有状态机逻辑 ⭐

**C#模式**: 明确的状态转换

```csharp
// C#源代码
if(state==0){
    if(_dragging){
        state=1;
    }
}else if(state==1){
    if(!_dragging){
        state=2;
    }
}
```

```gdscript
# ✅ 正确翻译：完全保留状态机
if state == 0:
    if _dragging:
        state = 1
elif state == 1:
    if not _dragging:
        state = 2

# ❌ 错误翻译：合并状态，丢失控制流
if _dragging:
    # 做某事
else:
    # 做另一件事
```

---

## 📊 数据类型映射

### 基础类型

| C# 类型 | GDScript 类型 | 备注 |
|--------|--------------|------|
| `float` | `float` | 完全等价 |
| `int` | `int` | 完全等价 |
| `bool` | `bool` | 完全等价 |
| `string` | `String` | 首字母大写 |
| `Vector2` | `Vector2` | 完全等价 |
| `Vector2` | `Vector2i` | ⚠️ 整数向量，无数学方法 |

### 集合类型

| C# 类型 | GDScript 类型 | 翻译方式 |
|--------|--------------|---------|
| `List<T>` | `Array` | `var list: Array = []` |
| `Stack<T>` | `Array` | 用`append()`+`pop_back()`模拟 |
| `Dictionary<K,V>` | `Dictionary` | 完全等价 |

### 特殊情况

```csharp
// C#: 固定大小数组
private int[] add_wait=new int[101];

// GDScript: 没有固定大小数组，用Array代替
var add_wait: Array = []
# 或者用TypedArray（GDScript 2.0+）
var add_wait: PackedInt32Array = PackedInt32Array()
```

---

## 🔧 API调用映射

### Godot节点API

| C# API | GDScript API | 备注 |
|--------|-------------|------|
| `GetParent()` | `get_parent()` | ✅ 方法名一致 |
| `GetChildren()` | `get_children()` | ✅ 方法名一致 |
| `GetPosition()` | `get_position()` 或 `.position` | ✅ 属性访问 |
| `Position` | `position` | ✅ 属性名一致 |
| `ZIndex` | `z_index` | ⚠️ 下划线命名 |
| `QueueFree()` | `queue_free()` | ✅ 方法名一致 |
| `GetViewport()` | `get_viewport()` | ✅ 方法名一致 |

### 数学API

| C# API | GDScript API | 备注 |
|--------|-------------|------|
| `Math.Cos(x)` | `cos(x)` | 全局函数 |
| `Math.Sin(x)` | `sin(x)` | 全局函数 |
| `Math.PI` | `PI` | 常量 |
| `Math.Min(a,b)` | `min(a,b)` | 全局函数 |
| `Math.Abs(x)` | `abs(x)` | 全局函数 |
| `Math.Pow(x,y)` | `pow(x,y)` | 全局函数 |

### 类型转换和检测

```csharp
// C#
if(node is Card){
    Card card=node as Card;
}

// GDScript
if node is Card:
    var card: Card = node as Card
    # 或者直接用
    var card: Card = node  # GDScript自动转换
```

---

## 🏗️ 设计模式翻译

### 单例模式

```csharp
// C# 实现
public class CardWheel : Node2D{
    public static CardWheel instance;
    public CardWheel(){
        instance=this;
    }
    public static CardWheel get_wheel(){
        return instance;
    }
}
```

```gdscript
# GDScript 实现（使用autoload）
# 方式1: 使用全局变量
class_name CardWheel

static var instance: CardWheel

func _init():
    instance = self

static func get_wheel() -> CardWheel:
    return instance

# 方式2: 使用Godot的autoload（推荐）
# 项目设置 -> AutoLoad -> 添加CardWheel.tscn
# 然后直接用 CardWheel 全局访问
```

### 状态机模式

```csharp
// C# 实现
public int state=0;
// 0-Initial, 1-Dragging, 2-DraggedOut

private void check_state(){
    if(state==0){
        if(_dragging){
            state=1;
        }
    }else if(state==1){
        if(!_dragging){
            state=2;
        }
    }
}
```

```gdscript
# GDScript 实现（使用enum更清晰）
enum State { INITIAL, DRAGGING, DRAGGED_OUT }
var state: State = State.INITIAL

func check_state():
    match state:
        State.INITIAL:
            if _dragging:
                state = State.DRAGGING
        State.DRAGGING:
            if not _dragging:
                state = State.DRAGGED_OUT
```

---

## ⚠️ 常见陷阱与解决方案

### 陷阱1: Vector2i vs Vector2

```csharp
// ❌ 错误：Vector2i没有数学方法
var dir: Vector2i = target_pos - current_pos
dir = dir.normalized()  # 编译错误！

// ✅ 正确：转换为Vector2
var dir: Vector2 = Vector2(target_pos - current_pos)
dir = dir.normalized()
```

### 陷阱2: 数组越界

```csharp
// C#: List会自动扩容
List<int> list = new List<int>();
list.Add(1);  // OK

// GDScript: Array也会自动扩容
var list: Array = []
list.append(1)  # OK

// 但PackedArray不会！
var list: PackedInt32Array = PackedInt32Array()
list.append(1)  # 如果未预先分配大小可能失败
```

### 陷阱3: 异步机制丢失

**问题**: 直接翻译`add_card()`方法，丢失等待队列机制

**解决方案**: 在`_process()`中调用`handle_add_delete()`

```gdscript
func _process(delta: float) -> void:
    handle_add_delete()  # 不要忘记这一行！
    move_cards()
    adjust_z_index()
```

### 陷阱4: 导出参数拼写

```csharp
// C#
[Export]
public float tau = 0.25f;
```

```gdscript
# ✅ 正确
@export var tau: float = 0.25

# ❌ 错误：@export后面没有空格
@export var tau: float = 0.25
```

### 陷阱5: 浮点数比较

```csharp
// ❌ 错误：直接比较浮点数
if(angle == 2 * Math.PI)

// ✅ 正确：使用范围比较
if(angle > 2 * Math.PI - 0.001 && angle < 2 * Math.PI + 0.001)
```

---

## ✅ 验证清单

### 翻译完成检查

- [ ] **逻辑等价性**: 每个C#方法都有对应的GDScript实现
- [ ] **数据类型**: 所有类型都正确映射（Vector2, Array, Dictionary等）
- [ ] **异步机制**: 所有等待队列、延迟处理都保留
- [ ] **状态机**: 所有状态转换逻辑完整
- [ ] **算法完整性**: 复杂算法（如吸附、插值）没有简化
- [ ] **命名规范**: 符合GDScript snake_case风格
- [ ] **导出参数**: `@export`标注正确
- [ ] **类型提示**: 尽可能添加类型提示

### 功能测试检查

- [ ] **椭圆布局**: 卡牌正确排列在椭圆上
- [ ] **平滑移动**: 卡牌移动流畅，无抖动
- [ ] **ZIndex排序**: 前面的卡牌遮挡后面的
- [ ] **亮度/缩放**: 非活动卡牌变暗、缩小
- [ ] **拖拽功能**: 可以拖拽最前面的卡牌
- [ ] **旋转功能**: 可以通过拖拽背景旋转轮盘
- [ ] **自动吸附**: 松开后自动吸附到最近卡牌
- [ ] **添加卡牌**: 可以添加新卡牌到队列
- [ ] **删除卡牌**: 可以删除卡牌并保持队列稳定
- [ ] **边界检测**: 上划得分、下划效果

### 性能检查

- [ ] **帧率**: 保持60FPS
- [ ] **内存**: 无内存泄漏（`is_instance_valid()`检查）
- [ ] **GC**: 没有频繁的垃圾回收

---

## 📚 参考资料

- **C#源代码**: `d:\open code\projects\CiGA_GJ_2024\scripts\`
- **GDScript文档**: https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/gdscript_basics.html
- **Godot 4.6 API**: https://docs.godotengine.org/en/stable/classes/

---

## 🎓 案例研究：CardWheel.cs → card_wheel.gd

### 完整翻译示例

参见项目文件：
- **源代码**: `d:\open code\projects\CiGA_GJ_2024\scripts\CardWheel.cs`
- **翻译版本**: `d:\open code\projects\Card_Godot\src\cards\card_wheel.gd`
- **对比文档**: `d:\open code\projects\Card_Godot\docs\CardWheel翻译分析.md`（待创建）

---

**创建者**: 张岚 (Claude Sonnet 4.5)
**版本**: v1.0
**最后更新**: 2026-02-09
