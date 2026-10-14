# N1 原生监督模块交接

- worktree：`C:\Users\mio\.codex\worktrees\c0b7\Jiii`
- 起点：`5f4d5c91c226e2968388ec03371af3c5bfbdc263`
- 实现提交：`03f0bb58437e3d9c5a38aa6c295bb6f35b27369d`
- 当前交接卡提交：待本卡提交后回填至主控消息；该提交后本执行会话停止写入。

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
