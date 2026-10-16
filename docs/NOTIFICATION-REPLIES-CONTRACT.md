# N10 / U10 通知回复本地收件契约（主控冻结）

目标：通知原生文字输入→本地持久保存/明确回执→应用收件列表→机主选择监督页或预填AI策略草案。此包不解析自然语言、不自动改规则、不请求AI、不存凭据、不读其他应用通知。每条实际发布的监督提醒最多接受一条说明；不是持续聊天。

## 通道与模型

独立MethodChannel `jiii.notificationReplies.v1`，不改原监督schema。`getSnapshot`参数null或空Map；`markReviewed`参数仅`{id:String}`，返回当前完整snapshot。未知方法notImplemented，额外参数/类型/空ID拒绝。固定error code：invalid_argument/storage_error/inbox_full/operation_conflict/not_found；错误消息固定，不回显原输入或异常正文。

Snapshot精确结构：`{schemaVersion:1,entries:[{id:String,ruleId:String,ruleVersion:String,publicationId:String,receivedAtMs:int,text:String,reviewed:bool}]}`。id、ruleVersion、publicationId为标准小写UUID；ruleId非空1..80 UTF16单位；text为trim后1..1000 UTF16单位纯字符串，绝不截断冒完整；receivedAtMs为本机收到的epoch毫秒，0..253402300799999。entries最新追加在前，最多50条且id唯一；每项及列表不可变投影。reviewed仅表示读过说明，不表示任务完成、规则改变或AI已处理。

跨语言trim固定为以下UTF16字符集合：0009..000D、0020、0085、00A0、1680、2000..200A、2028、2029、202F、205F、3000、FEFF；不依赖Kotlin/Dart各自默认trim版本。只裁text首尾，ruleId保持原值但同集合去空白后不得为空；text/ruleId拒绝孤立高/低surrogate（完整emoji代理对允许）。这防止原生已收文本被Flutter拒绝或编码替换。长度仍UTF16而非码点。

## 原生存储

独立私有prefs `jiii_notification_replies_v1`，一份JSON entries单次同步commit，进程内所有Store实例共享锁；不动supervision prefs/Drift/旧数据。满50条时只可移除最老reviewed条目腾位，不能静默淘汰pending；全未读时拒绝inbox_full并明确未收下。原文不日志、不进统计摘要或既有AI上下文。

id绑定发布时生成的replyId：同id同source/context/text重送幂等，不改receivedAtMs/reviewed；同id不同内容operation_conflict。失败不假称成功；考虑commit(false)/throw已修改内存，采用按prefs共享dirty/pending重提交CURRENT raw值策略，成功才清标记。重复append/markReviewed及getSnapshot在dirty时必须先尝试持久重提交，失败则storage_error，不能把内存可见当持久成功。JSON损坏/类型不符fail-closed，不归一化为空或清库。markReviewed只改目标reviewed；不存在not_found，成功才回快照。

## 通知边界与原生接口

Native实现独立object `NotificationReplyActions`，入口精确为 `fun addReplyAction(context: Context, builder: Notification.Builder, ruleId: String, ruleVersion: String, publicationId: String)`：向现有builder附加一个“回复说明”的RemoteInput动作及自身metadata；N9已有feedback动作/metadata不变。task原2按钮+回复=3，avoidApp原1+回复=2；低版N9原入应用按钮仍保留。API24+均可文字输入，API31+额外setAuthenticationRequired(true)，所有版本Receiver保存前再次确认Keyguard未锁定（未知按锁定处理）。

回复动作是可选附加能力：主控decorate调用捕获其构造异常，不能让RemoteInput构造失败阻断原有监督提醒发布。交互去重的进程内metadata也须有明确上限，不维护随规则删除/重建无限增长的map；去重并不承诺超出持久50条保留窗口的无限重放保护。

Receiver类 `NotificationReplyReceiver`，主控Manifest注册exported=false/no filter/default process。Native桥 `NotificationReplyBridge(context:Context): MethodChannel.MethodCallHandler`，供主控MainActivity接独立channel，无网络/后台订阅/额外权限。

RemoteInput结果key固定 `jiii_reply_text`。只有该动作PendingIntent可mutable（API31+ FLAG_MUTABLE，较低版本按系统兼容），显式component/package/action/data全部绑定。回复URI自身包含ruleId/version/publicationId/replyId并严格白名单/规范解析，不能仅靠extras区分身份。Receiver只允许本包固定动作，提取纯文字，不接受图片/附件或任意规则操作。

N10需在`N9NotificationTransactions.serialized`中校验N9 `permitsCurrentPublication(ruleId,publicationId)`、系统当前同tag/id通知的publication/version、自己的replyIdentity，再保存并更新同条通知。主控已增加该共享helper；冷进程无缓存时仍须系统当前通知证据。旧发布/已处理通知/恶意URI/无来源/锁屏/空或过长输入不能冒接收成功，不撤或覆盖新通知。

成功回执“已保存回复，仅保存在本机，尚未调整规则或发送AI”，正文入口为 `com.mindful.android://open/notificationReplies`（显式MainActivity getActivity immutable），保留N9 feedback动作并移除本次reply动作/identity，避免第二段文本覆写。失败保留同条通知为固定“回复未确认保存，打开应用核对”，移除/取消reply动作，仅处理仍匹配的发布；可以保留输入在private RemoteInputHistory供机主核对，但publicVersion不含原文。N9失败处理可以撤全部动作，N10必须尊重其身份失效；不得使用其他原始通知正文构造来源。

## Flutter接口与界面

允许模块 `lib/features/notification_replies/**`，提供 `NotificationRepliesApi`（可继承注入fake，默认上述MethodChannel），不可变`ReplyInboxSnapshot`/`NotificationReplyEntry`，入口 `NotificationRepliesScreen({super.key, this.api, this.onUseAsGoal, this.onOpenSupervision})`。

回调：`FutureOr<void> Function(String text)? onUseAsGoal`；`FutureOr<void> Function()? onOpenSupervision`。机主点击“用作策略草案”只传该条原文，主控以AiPolicyScreen(initialGoal:text)预填、默认允许包空/本地统计off/不传密钥，仍需显式生成、预览、确认；无回调则禁用且说明尚未接线。打开监督页是通用列表，不谎称已定位原规则。此包不通过文本自动识别complete/snooze/allow，不调用SupervisionApi写操作。

中文列表区分待查看/已查看，显示本机收到时间、说明原文及通用来源“来自监督提醒”，不要把ruleId/UUID直接摆在主界面或假装当前规则名；关联ID仍保留在模型中供内部定位。隐私说明“仅本机；未调整规则、未发送AI”。“标记已查看”必须待原生成功返回才改变，失败保留原列表与错误；不可仅optimistic移除。加载/写入/回调期间防重复；首次、手动刷新、前台恢复有代次和mounted保护，旧读不能覆盖新写、离页无迟到setState。不设轮询/网络/推送/全局provider。只渲染文本，不将回复视为指令或HTML。Dart严格校验snapshot schema/类型/上限/UUID/唯一ID/时间，失败不能显示空成功。

## 所有权及验收

主控单写MainActivity、Manifest、AppRoutes、监督页入口、NotificationActions.kt唯一decorate调用，以及N9共享helper。Native执行者仅新NotificationReply*.kt及对应测试；UI执行者仅新feature/test。两者不互改文件。原生与Flutter先各交实现/测试源码，执行lead后派最低成本devin；真RemoteInput/锁屏/系统extras/进程重建/OEM只凭实际隔离设备证据验收，不以纯fixture/编译或旧R21截图替代。
