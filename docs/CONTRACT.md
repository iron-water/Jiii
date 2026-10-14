# M1 共享接口 v1（主控所有）

Flutter/Android 使用单独 MethodChannel：`jiii.supervision.v1`。JSON 通过 StandardMessageCodec 的 Map/List 传输，不使用 JSON 字符串。唯一持久化真源在 Kotlin supervision 模块。没有初始化完成前 UI 不得覆盖规则。

## 字段

Rule map：`id:String`、`title:String`、`kind:String(task|avoidApp)`、`packageName:String`（task为空）、`startsAtMs:int`、`endsAtMs:int`、`enabled:bool`、`cooldownMinutes:int`（1..1440，默认10）。标题trim后1..120；id非空最多80；avoidApp包名非空；时间end>start且非负。至少在原生严格验证；不接受未知kind、错误类型或静默部分保存。

Event map：`id:String`、`ruleId:String`、`atMs:int`、`title:String`、`message:String`、`packageName:String`。仅成功发出的提醒进入事件列表，保留最近100条。没有观察到包名时不得命中avoidApp。

Snapshot map：`schemaVersion:1`、`enabled:bool`、`rules:List<Rule>`、`events:List<Event>`（新到旧）、`usageAccess:bool`、`notificationsAllowed:bool`、`serviceRunning:bool`、`lastObservedPackage:String?`、`lastObservedAtMs:int?`、`error:String?`。观察状态只表示本次运行得到的结果，启动未知时必须为空。serviceRunning是真实服务活动状态，不是配置enabled。

## 方法

- `getSnapshot` 无参数 → Snapshot。
- `saveRules` 参数 `{rules:List<Rule>}` → Snapshot；原子验证整个列表（ID唯一，最多50条）后持久化；保存成功不表示服务已运行。保留应用全局enabled。更新/删除规则应取消过时状态。
- `setEnabled` 参数 `{enabled:bool}` → Snapshot；启用在Activity前台调用启动foreground service；缺少使用情况访问或通知权限时明确PlatformException，保持disabled。停用停止服务，清除当前观察。
- `openUsageAccess` 无参数 → null，打开系统使用情况访问设置。
- `requestNotifications` 无参数 → null，通过Activity请求Android13+通知权限；UI返回应用后重新查询状态。

原生公共facade：`SupervisionBridge(activity: Activity)`，`fun onMethodCall(call: MethodCall,result:MethodChannel.Result)`，`fun dispose()`。服务：`SupervisionService`。启动恢复：`SupervisionBootReceiver`（主控负责Manifest，执行者在模块内实现类）。所有位于 `com.mindful.android.supervision`。

Flutter公共入口：`SupervisionScreen`（const构造），以及 `SupervisionApi` 服务；独立feature内可读本协议和其他现有代码，不改现有 MethodChannelService 或数据库结构。

## 生命周期

后台服务每约5秒检查时段，使用UsageEvents获取前台应用；锁屏/熄屏视为无前台；未知状态不累计和猜测。task只在时段内发一次，avoidApp按冷却分钟去重；重启不能立刻重复已发提醒。规则更新只让被修改规则的新版本生效。通知正文说明用户任务/约束，不使用AI判断字样。权限撤销停止监督并在状态显示；禁止尝试绕过权限。前台运行通知与用户提醒分频道。

## 所有权

主控：本协议、pubspec/Gradle、Manifest、MainActivity、导航和home入口、共享项目文档。
N1：`app/android/app/src/main/java/com/mindful/android/supervision/**`、`app/android/app/src/test/java/com/mindful/android/supervision/**`、`docs/tasks/N1-handoff.md`。
U1：`app/lib/features/supervision/**`、`app/test/features/supervision/**`、`docs/tasks/U1-handoff.md`。
