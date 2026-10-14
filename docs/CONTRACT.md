# M1 共享接口 v1（主控所有）

## M2b 冻结扩展：最小观察时间线

保持全部M1/M2a协议兼容。Snapshot新增可选 `observations:List<Observation>`（缺省空，最新追加在前，最近200条）；不合并或改写events/feedback。Observation字段：`id:String(UUID),sessionId:String(UUID),atMs:int(epoch),elapsedMs:int(本次设备启动elapsedRealtime),kind:String,packageName:String?,reason:String`。kind=foreground/unknown/screenOff/serviceStarted/serviceStopped；reason固定枚举：usage_event/foreground_unknown/screen_off/keyguard_locked/query_unavailable/service_started/service_disabled/permission_revoked/service_destroyed。

仅监督enabled期间采样，记录必要包名/状态，不记录正文、截图、页面文字或全量UsageEvents；不补采服务启动前历史。每次新service实例创建新sessionId，启动记录serviceStarted；已知包变化记录foreground，包未知记录unknown；重复相同(kind,packageName,reason)连续状态不追加。启动后未知状态可以有一条；相同包从unknown重新变为已知应追加。熄屏广播与轮询统一去重，screenOff必须packageName=null；keyguard未知必须packageName=null。query返回null标query_unavailable，不能当确认无使用。

使用现有reducer结果与实际Power/keyguard观察决定，不推测漏采的切换、开始结束时长；轮询约5秒，只是抽样时间线。atMs是观察写入时间，非伪称应用真实切换时间；顺序按追加次序，不能只按wall clock排序，回拨时也保留顺序。elapsedMs为观察采样时值，跨OS重启不可比较；sessionId区分运行，不显示精确连续使用时长。

持久化沿用单真源及PROCESS_LOCK，单次追加同步commit并限200条，失败不返回成功；与反馈/规则并发不能丢更新。service停止尽力记录serviceStopped（disabled/permission_revoked/destroyed相应reason）；系统杀进程可能无停止记录，UI明确“记录可能中断”，不得补造停止事件。停用后的getSnapshot不得记录新观察；新service/session重新允许同状态首条。旧数据迁移不虚构观察。清空/导出、完整使用时长统计不在本包。

UI在监督页新增独立“观察时间线”，展示本地观察时间、状态/包名/原因，标注约5秒采样及未知/中断边界；旧快照兼容，保留反馈和最近提醒，不将unknown当未使用。验收：去重、unknown恢复、熄屏/缺权限、session更替、保留上限、时钟回拨、并发及失败持久化测试，真实设备切换后有时间线，整合后最低成本模型验收。

## M2a 冻结扩展：提醒反馈与临时放行

保持channel、schemaVersion=1及全部M1字段/方法兼容，扩展字段缺省时Flutter按空集合处理。首包只交付提醒反馈，不采集完整应用切换时间线；后续独立扩展。

Snapshot新增 `ruleStates:List<{ruleId:String,ruleVersion:String,suppressedUntilMs:int?,completed:bool}>`（每个现有规则一条）及 `feedback:List<{operationId:String,ruleId:String,ruleVersion:String,action:String,atMs:int,untilMs:int?}>`（最新在前，最多100条）。ruleVersion是原生分配的非空UUID：旧规则首次读取时持久化分配；规则任何字段变化或删除重建必须换版本；原样保存保持版本，不得直接用fingerprint充当版本，避免改回旧值复用版本。

新方法 `applyFeedback` 参数 `{operationId:String,ruleId:String,ruleVersion:String,action:String,minutes:int?}` 返回完整Snapshot。operationId非空UUID字符串；action只接受complete/snooze/allow/resume。complete仅task，snooze仅task，allow仅avoidApp，resume均可；snooze/allow要求minutes为整数1..1440，其他动作不接受minutes。原生严格整体验证。

complete使当前版本task不再提醒；snooze/allow保存suppressedUntilMs=min(now+minutes*60000,endsAtMs)，到时自动恢复。task延期必须清当前taskSent标记使到期可再提醒；complete与snooze互斥。resume清completed及suppressedUntilMs，task清taskSent允许下一轮提醒；avoidApp保留正常冷却。所有动作仅允许enabled且仍未结束的规则，未开始规则可操作；启用服务与规则状态分开，不自动启动服务。时间为epoch毫秒，区间仍[start,end)。过期规则操作返回rule_expired，版本不符/删除返回stale_rule。

幂等：最近100个成功operationId及完整参数必须与反馈/状态在一次同步commit持久化；同ID同参数重试返回当前Snapshot且不重复作用（即使规则后来修改）；同ID不同参数报operation_conflict。超出保留窗口不保证幂等，UI每次新动作生成新UUID且忙时禁用重复操作。失败不记录成功反馈。任何状态保存失败报storage_error。单进程所有store实例共享同一锁，防止bridge与service多实例丢更新。规则变化清其当前反馈状态，历史反馈保留原版本；历史事件不回填虚构版本。

监督判定：completed或now<suppressedUntilMs时跳过当前版本；不把临时放行等同停用。UI显示任务已完成/暂停至本地时间/当前生效，延期及放行提供10分钟默认选择与恢复操作。每次写操作沿用读写代次保护；错误明确展示并保留原状态。M2a反馈列表为独立“操作记录”，不得把旧events扩充为不存在的观察证据。

验收重点：重复操作、同ID冲突、旧版本、修改后改回、延期过期/恢复、重启持久化、存储失败不假成功；原6Flutter/11Kotlin基线不退化。真实设备操作和构建仍需集成后独立验收。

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
