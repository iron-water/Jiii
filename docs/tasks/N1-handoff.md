# N1 原生监督模块交接

- worktree：`C:\Users\mio\.codex\worktrees\c0b7\Jiii`
- 起点：`5f4d5c91c226e2968388ec03371af3c5bfbdc263`
- 实现提交：`03f0bb58437e3d9c5a38aa6c295bb6f35b27369d`
- 原始 N1 交接卡提交：`1e65c5bf2be81c73057a71e0ef982b8448aa74e5`。
- 当前有效交付以文末 N1-R2 补充为准；最终 HEAD 由主控消息回传。

## 改动

- 新增 `SupervisionBridge(activity)`：实现 `getSnapshot`、全量严格验证并保存 `saveRules`、启停监督、打开使用情况访问设置、请求 Android 13+ 通知权限。
- 新增 `SupervisionStore`：单份 SharedPreferences 持久化规则、提醒去重状态及新到旧最多 100 条事件；整组规则和去重状态用单次 commit 更新；规则变化清除对应旧去重状态。
- 新增 `SupervisionRules`：纯 Kotlin 规则解析、时间窗、精确包名判断和冷却判定。
- 新增 `SupervisionService`：前台服务每 5 秒检查；task 每个规则版本只提醒一次；avoidApp 仅在已观察到的精确前台包名匹配时按冷却提醒；屏幕熄灭或锁屏时清空观察；停止时取消本模块尚在通知栏的提醒；权限撤销后关闭监督并记录状态错误。
- 新增 `SupervisionBootReceiver`：启动/应用更新时仅恢复已启用且权限仍有效的监督。
- 新增 `SupervisionRulesTest`：时间窗边界、停用/过期、未知/错误包名、冷却阈值、规则版本变更、重复 ID、非法字段/类型/范围反例。

## 实际验证

- 纯规则测试：通过，7 tests，0 failures。使用本机 Kotlin 编译器、缓存中的 JUnit 4.13.2 与 JDK 21；未发起模型 API 请求。
- 原生 Kotlin 编译：通过。监督模块源码以 Android SDK `android-36.1/android.jar` 编译；Flutter、AndroidX 通知构建器、生成的 `R` 使用临时接口桩，因此这不是 Gradle 或 APK 构建证据。
- `git diff --cached --check`：通过。
- Kotlin 编译有 deprecation/平台类型警告：UsageEvents 旧前后台常量、AppOps 检查 API，以及 Android `SharedPreferences.getString` 可空平台类型；没有编译错误。

## 未验证与未完成

- 未运行 Android Gradle 单元测试、静态检查或 APK 构建：本工作树缺少 `gradle-wrapper.jar`，且 `C:\Users\mio\.codex\worktrees\c0b7\Jiii\.tools\flutter` 不存在。主控提供的 Kotlin 编译器、JDK 与 Android SDK 已用于上述可运行验证。
- 未在模拟器或真机验证前台服务限制、UsageEvents 实际前台识别、通知展示、开机恢复、权限撤销及停止竞态。
- 持久化原子性、100 条历史截断、跨进程重启去重和通知管理器真实展示未做 Android 运行时集成测试。
- 实现只满足 M1 本地规则监督提醒，不含云模型、AI 规则生成、临时放行或总体产品验收。

## 主控接线需求

- 在 `MainActivity` 注册独立 `jiii.supervision.v1` MethodChannel，将方法调用委托给 `SupervisionBridge(this)` 并在销毁时 `dispose()`。
- 在 Manifest 声明适用的使用情况访问、通知、前台服务及开机恢复权限；注册 `SupervisionService`、`SupervisionBootReceiver` 和开机/应用更新广播。根据项目 target SDK 核实 Android 14+ 前台服务类型与声明要求。
- 配置 Android 单元测试依赖（若当前 Gradle 配置没有 JUnit），运行真实 Gradle 测试与 debug APK 构建；随后完成模拟器/目标机型服务、通知、锁屏、重启和权限撤销验证。
- Dart API 应传递规则字段；`cooldownMinutes` 可省略并默认为 10。启用前 UI 检查 `usageAccess` 与 `notificationsAllowed`；权限请求返回后重新读取快照。

stoppedWriting=true

## N1-R1 返工补充

- 返工起点：`1e65c5bf2be81c73057a71e0ef982b8448aa74e5`；原worktree保持不变。
- R1 实现提交：`9a9b44910afecbbb945faaafb9a8be7501f68140`、`f7739ddc0051ee2bac0e6c45f9b94d357c34b47c`。
- 主控复核提出的五项问题均已处理；当前R1代码和验证结果覆盖此前正文的实现状态。

### R1 改动

- 通知：启用前检查提醒频道；`IMPORTANCE_NONE` 或频道缺失不会调用成功记录路径。只有频道可用且 `notify()` 正常返回时才记录事件/持久去重。频道关闭时快照给出 `reminder_channel_disabled`。
- 通知设置：Android 13+首次/可再次请求时弹系统权限请求；系统不再允许请求时打开本应用通知设置。Android 13 以下全局通知关闭时打开本应用设置；单独提醒频道关闭时打开该频道设置。设置页返回后由上层重查快照。
- 前台观察：提取纯 Kotlin `ForegroundReducer`；只接受服务进程开始后的时间戳。暂停、停止、锁屏、熄屏、空包名/无效包名恢复事件以及 `queryEvents == null` 都清为未知；avoidApp规则和观察包名都必须符合 Android 包名语法。屏幕/锁屏状态仍由系统服务额外复核。
- 指纹：规则字段使用长度前缀编码，消除字段内容含分隔符时的拼接碰撞。
- 启动失败：服务捕获 `onCreate`/`startForeground` 异常；先保持 `running=false`，失败时设置错误、清空观察、持久关闭 enabled 并停止服务。只有前台通知和广播接收器启动完成后才报告运行中。

### R1 实际验证

- 纯 Kotlin/JUnit：通过，11 tests，0 failures。覆盖原有规则边界及分隔符指纹碰撞、进程开始时间过滤、暂停/停止/锁屏/熄屏/null/无效包名清未知、关闭提醒频道不计成功发送、旧系统/永久拒绝/频道关闭的设置页决策。
- `git diff --check`：通过。
- 使用 Android SDK 36.1 `android.jar` 的 `javap` 确认本次引用的 UsageEvents 状态常量与通知设置 Intent 常量存在；已连接模拟器 API 36，但本次没有安装或运行本模块。
- 本机 Flutter 3.47.7 可运行；工作树 Android 目录缺少 `gradlew.bat` 和 `gradle-wrapper.jar`，且无 `local.properties`。因此未执行 Android Gradle 编译、APK 构建或模拟器行为测试；没有使用接口桩宣称 Android 运行通过。

### R1 未验证边界

- 未验证系统通知设置页实际导航结果、被禁用频道下的真实通知/历史表现，以及 `startForeground` 真实异常路径。
- 未验证 UsageEvents 在目标 Android/OEM 上对锁屏、熄屏和 Activity 生命周期的事件顺序；纯 reducer 测试不等价于设备行为。
- 主控仍需在实际 Manifest/Gradle/MethodChannel 接线后构建并运行模拟器和目标机型验证。

stoppedWriting=true

## N1-R2 最小编译修正

- 返工起点：`6124531fdf84f33ae0e9dbfbcf6be9b824c7a925`。
- R2 实现提交：`2d93eb454cc11b63042de6e36fa632cf851ab726`。
- 主控复核指出的编译缺陷：R1 删除 `activePackage` 后，`SupervisionService.evaluate` 仍读取该字段。
- 修正：`evaluate` 改为读取 `reducer.current().packageName`；在 `SupervisionRules` 增加 reducer 当前状态访问器。已检索 supervision 包，`activePackage`/`activeAt` 无残留。

### R2 实际验证

- 整个 supervision Kotlin 源码编译：通过，使用 Kotlin 编译器、Android SDK 36.1 `android.jar`，并对生成的 `R`、Flutter MethodChannel、AndroidX 通知/权限类使用临时接口桩。该结果证明源码编译，不证明 Gradle 集成或 Android 设备运行。
- 纯 Kotlin/JUnit：11 tests，0 failures。
- `git diff --check`：通过；残留字段搜索无匹配（`rg` exit 1，为预期无匹配）。
- Android Gradle/APK/模拟器运行留给主控 V1b 验证。

stoppedWriting=true
