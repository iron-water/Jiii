# N10-NOTIFICATION-REPLIES 原生交接

- status=completed
- deliveryBoundary=module_ready（原生实现与必要测试源码完成；编译、测试执行、共享接线与设备验收待做）
- worktree=`C:/Users/mio/.codex/worktrees/notification-reply-native/Jiii`
- branch=detached HEAD
- baseCommit=`7faecce7e167d922290c0283d5e9e9af0c834623`
- implementationCommit=`81e97e012b3fdd177a9bebe08c509528776b1fca`（完整源码链的最终 HEAD）
- primaryImplementationCommit=`ffed74fe586c4133e4a8c5e83545447569852933`
- 源码链：ffed74f交主体实现/测试，81e97e0补显式Unicode转义语法反例及注释。写卡前实际HEAD为81e97e0；本卡单独提交后的真实finalHEAD在主动回传中提供，不在卡内假自指。
- 主控threadId=`01a13916-2d49-7073-9078-6fd144498681`
- stoppedWriting=true（本卡提交后只读核对与回传，不再修改源码/测试/文档）

## 实现

仅新增六个产品文件与五个测试/fixture文件，均为允许的NotificationReply*.kt；没有修改N9、NotificationActions、Service、SupervisionStore/Bridge、MainActivity、Manifest、Flutter、Gradle、依赖或共享协议。

- `NotificationReplyPolicy.kt`：不可变Source/Entry与外层/entries/逐项不可变snapshot。固定schemaVersion=1，标准小写UUID，ruleId原值1..80 UTF16，text首尾按冻结集合裁剪后1..1000 UTF16，接收时间0..253402300799999；禁止孤立高/低surrogate，完整emoji合法。使用主控追加的固定空白集合0009..000D、0020、0085、00A0、1680、2000..200A、2028/2029/202F/205F/3000/FEFF，不依赖默认trim；ruleId原值不裁，只核非空与合法UTF16。
- 同文件提供规范回复URI，绑定本包owner/ruleId/ruleVersion/publicationId/replyId，拒绝额外query/fragment、外域、非规范别名、错UUID/长度。持久化读取使用仅接受冻结entries数组/标量对象的严格JSON reader，拒绝未知/重复键、错类型、非整数时间、非JSON引号/键/尾逗号、重复id/publication以及超限/坏Unicode。`\\u`解码先取恰好4字符、核ASCII hex后再toInt(16)，不接受正负号；未扩展成通用JSON库。
- `NotificationReplyStore.kt`：独立private prefs `jiii_notification_replies_v1`，key=`entries`存一个JSON数组，一次同步commit。所有实例共享进程锁和按prefs对象共享dirty标记；每次写入前设dirty，commit(false)或throw均保留标记，getSnapshot/重复append/重复markReviewed成功前必须重提交CURRENT raw。CURRENT raw损坏时拒绝，不清库、不回滚成旧缓存、不显示空成功。50条上限，只淘汰按追加顺序最老reviewed项；全未读返回inbox_full。同id同source/text重送保留原接收时间/已查看状态；同id异内容或同publication第二id为operation_conflict。markReviewed只改目标布尔值，找不到not_found。
- `NotificationReplyBridge.kt`：`NotificationReplyBridge(context:Context):MethodCallHandler`。精确getSnapshot(null/空Map)、markReviewed({id:String})，成功返回完整snapshot；未知方法notImplemented。固定code/message：invalid_argument/storage_error/inbox_full/operation_conflict/not_found，异常不回显输入。桥不订阅后台、不读监督prefs、不写规则。
- `NotificationReplyActions.kt`：精确入口`addReplyAction(context, Notification.Builder, ruleId,ruleVersion,publicationId)`，附加“回复说明”RemoteInput及自身metadata，不改N9已有动作/metadata。发布时预生成replyId，固定结果key=`jiii_reply_text`。仅此显式同包component/package/action/data固定的PI允许mutable（31+显式FLAG_MUTABLE，24..30沿平台默认mutable），31+认证标记。提取时只允许标准RemoteInput文字ClipData容器/固定结果key与CharSequence→String，拒绝URI/图片/附件等数据；不将外层任意extras作为来源或操作参数。
- `NotificationReplyReceiver.kt`：无Activity跳板/网络/AI/密钥/通知监听。来源绑定通过后，所有版本保存前检查Keyguard（未知拒绝），在同N9串行锁中再次确认未锁。没有匹配当前发布/版本/自身replyIdentity与原reply动作的系统通知，就不保存或产生成功回执。
- `NotificationReplyTransactions.kt`：复用`N9NotificationTransactions.serialized`与`permitsCurrentPublication`。保存前后核当前发布，旧发布/N9已退休或失败失效的通知不可用；保存与同条回执串行。成功固定“已保存回复，仅保存在本机，尚未调整规则或发送AI”；失败固定“回复未确认保存，打开应用核对”。成功/失败只移除并取消reply动作/identity，重建同tag/id回执，保留N9反馈动作与metadata。回执入口直接immutable MainActivity `com.mindful.android://open/notificationReplies`；PRIVATE与简短publicVersion不含原文，不从旧通知正文推导来源；没有启用可选RemoteInputHistory原文复制。
- 回复排队去重仅为进程内200条LRU元数据，不改变N9 publication actionable，N9反馈按钮仍可用；回执更新异常后也阻挡本进程排队重复。LRU淘汰/50条持久收件保留窗之外不承诺无限重放保护，不把缓存当规则真源或磁盘证明。

## 测试源码与实际验证边界

新增预期29项测试，全部 **notRun**：

- `NotificationReplyPolicyTest.kt`：8项，规范身份/来源隔离，恶意URI，严格JSON/重复键/类型/上限，深不可变，UTF16/冻结BOM/NEL等空白全集/规则原值保真，孤立surrogate与合法emoji，显式`\\u+041`/`\\u-001`/非hex/不足四位/孤立代理及合法完整代理对。
- `NotificationReplyStoreTest.kt`：10项，追加顺序/时钟回拨、幂等与冲突、50未读保护/只淘汰最老已查看、dirty append/read/重复/mark、dirty mark、commit前后抛异常、多实例共享CURRENT raw修复并保留中间条目/查看位、坏JSON/错prefs类型不清库、边界/时间/非法输入不写与并发不丢更新。
- `NotificationReplyTransactionsTest.kt`：8项，当前未锁保存一次，锁屏/未知/再次加锁拒写，错来源/旧发布/N9退休拒写，空/超长/保存失败回执不冒成功，回执异常阻挡重复且不退休N9反馈，处理期间新发布不被覆盖，与N9发布共享串行锁，200条LRU边界与保留窗语义。
- `NotificationReplyBridgeTest.kt`：3项，精确方法/参数/完整返回、错误固定无原文泄露、dirty或损坏收件不返回空成功。
- `NotificationReplyFixtures.kt`：复用现有MemoryPreferences，不改其源码；独立fluent Editor wrapper计数commit，模拟before/after throw与内存可见失败。其durableRaw只是测试模型，不是物理磁盘/系统进程持久化证据。

本会话按派单只进行了源码静态阅读与`git diff --check`/`git diff --cached --check`，均无空白错误；暂存路径全在允许范围。对共享N9/NotificationActions/Service/Store/MainActivity/Manifest/Flutter/Gradle做diff核对，无变更。实现提交后树干净，后续只有本卡。没有调用Kotlin编译器、JUnit/Gradle/Flutter测试、build、模型试跑或设备工具，不把静态阅读写成分析/编译通过。

已只读主树最新契约两补充段；已落实固定Unicode集合与有界缓存。主控后续指出Unicode转义带符号风险时，当前Reader原已有4字符ASCII hex检查；81e97e0补显式反例与说明，未运行测试冒称复现/修复绿灯。独立最低成本验证lead仍由主控安排devin/swe-2/high。

实现依据查阅了官方[RemoteInput文字结果](https://developer.android.com/reference/android/app/RemoteInput#getResultsFromIntent(android.content.Intent))及[PendingIntent可变性](https://developer.android.com/reference/android/app/PendingIntent#FLAG_MUTABLE)；文档不替代真实平台/OEM证据。

## 主控接线

1. 在既有N9 NotificationActions发布builder完成原反馈动作之后、notify/build之前，仍处N9串行锁内，以`runCatching`调用`NotificationReplyActions.addReplyAction(context,builder,ruleId,ruleVersion,event.id)`。主控已说明会包装异常，附加回复失败不阻断原提醒；本树不改共享文件，也未验证其接线。
2. Manifest注册`.supervision.NotificationReplyReceiver`，exported=false、无intent-filter、默认进程；不要另设process破坏与N9的锁协作。
3. MainActivity为独立`jiii.notificationReplies.v1` channel注册`NotificationReplyBridge(context)`；不改原监督schema。清理channel handler生命周期由主控处理，没有新增全局订阅。
4. 主控/U10接`com.mindful.android://open/notificationReplies`路由和收件UI，文本只作原文展示/机主主动预填，不自动解释为complete/snooze/allow，不传页面密钥，不自动请求AI或写规则。

## 待验证、未完成与副作用

本包只是可集成原生模块。主控仍需免费独立编译/执行29项预期用例、必要既有N9/Store回归及共享接线；Bridge测试需要项目Flutter embedding测试classpath，不能拿只编译纯policy子集代替完整原生验证。

真实RemoteInput、系统extras/ClipData注入形状是否符合严格提取、mutable PI与认证行为、Keyguard、Android通知回执保持N9动作、异步系统视图、进程死亡/磁盘持久化、OEM/低API24兼容及深链接UI全部未验证，不能以纯fixture/旧截图验收。回执更新异常时本地收件可能已保存，固定失败提示/收件页核对才是正确边界；通知消失不等于保存成功。

没有设备/AVD/权限/服务/安装包/用户数据或全局配置变化，没有读取凭据/adbkey、联网AI/付费请求、其他应用通知、推送、历史改写或工作树删除；没有需恢复的临时状态，没有测试/build进程残留。所有命令使用notification-reply-native新树，旧0514/notification-actions/ai-behavior-review未写。

本卡提交后完整读回，核真实finalHEAD与干净状态，停止写入并按授权主动回传主控，检查工具发送成功。
