# Android 原生通知交互调研与 Jiii 落地顺序

调研日期：2026-10-16。依据 Android 官方文档与本项目源码；未执行设备能力测试。推荐是产品设计判断，不代表这些交互已实现。当前 debug 候选及 SystemUI ANR 视觉边界仍见 CURRENT-DELIVERY.md。

## 结论

把通知作为“机主与助手的短回合交互入口”，优先解决无需切换应用即可反馈。首批用本地确定动作，不让网络可用性影响完成、延期、放行。文字回复随后接入，但不得把输入文本、模型建议与已执行规则混为一谈。

| 能力 | 对 Jiii 的价值 | 顺序与边界 |
| --- | --- | --- |
| 通知 Action | 任务“已完成 / 延后10分钟”；应用提醒“放行5分钟”；正文点击进入监督页 | P0，复用既有反馈存储与版本校验。最多3个系统动作按钮，具体折叠显示由系统决定 |
| RemoteInput 直接回复 | 输入“正在开会，晚点提醒”“这个提醒不合适”，不必先打开全屏应用 | P1，API24起有原生能力。先保存本地待处理回复，展示接收/失败状态；自然语言改变规则先预览确认 |
| MessagingStyle 对话历史 | 把助手追问、机主回复与处理结果串起来，不每回合产生一条无上下文提醒 | P1/P2，仅真实对话使用，不把所有规则提醒伪装聊天；AI身份明确，系统对话分区资格另行验实 |
| Bubbles 对话气泡 | 可选的小窗口助手，用户愿意时持续聊 | P2。用户设置可关闭，需满足对话/shortcut及可嵌入可调整Activity要求；不能承诺所有手机悬浮显示 |
| Chronometer / progress | 用户主动开始的有限时专注过程，展示计时和真实状态 | P2，先普通进度通知；不以动画或百分比冒充AI推理进度 |
| Android16 ProgressStyle / Live Updates | 评估用户主动开始、明确结束且需持续关注的活动 | P3条件性探索。普通提醒、推荐、聊天不适合推广Live Update；计时任务是否符合需单独审查及机型验证 |
| 渠道、分组与静默更新 | 服务低打扰，任务提醒可配置，复盘建议默认温和；同一事项更新而非刷屏 | P0/P1，用户控制重要性；刷掉通知不等于完成任务 |
| 锁屏摘要与解锁动作 | 锁屏不暴露安排/行为详情；改变限制的动作须解锁或进入应用 | P0。API31起可要求动作解锁；老版本敏感动作走受保护Activity确认 |

Action、直接回复、通知更新和锁屏可见性参考：[Create a notification](https://developer.android.com/develop/ui/compose/notifications/create-notification)。渠道由用户最终控制，创建后不能由应用任意提高重要性：[Channels](https://developer.android.com/develop/ui/compose/notifications/channels)。

对话通知的 MessagingStyle、长期shortcut及使用条件：[Conversations](https://developer.android.com/develop/ui/views/notifications/conversations)。气泡须用户允许，配置不满足时退回普通通知：[Bubbles](https://developer.android.com/develop/ui/compose/notifications/bubbles)。AI一对一聊天能否得到各设备的对话分区待遇尚未验证，不能据API存在就承诺。

ProgressStyle自Android16引入：[Progress-centric notifications](https://developer.android.com/about/versions/16/features/progress-centric-notifications)。Live Updates还要求持续/用户发起/时效性等资格、推广权限与设置；OEM可增加条件，聊天/普通提醒不在合适用途内：[Live Updates](https://developer.android.com/develop/ui/views/notifications/live-update)。不要把样式可创建与实际获系统推广当成同一件事。

## 现有代码实况

- `SupervisionService.postReminder` 目前为 BigTextStyle，设置自动取消/高优先级；**没有 contentIntent，也没有 addAction**。`buildOngoing` 仅显示服务状态。
- 原生 `SupervisionStore.applyFeedback` 已有 complete/snooze/allow/resume、原子commit、operationId幂等、ruleVersion与冲突校验。反馈应沿这条真源，不从通知另建一套规则状态。
- 监督服务与监督提醒已有独立 LOW/HIGH 渠道，已有通知总开关/渠道禁用检查；系统不保证一定横幅、响铃或锁屏展示。
- 原有 `NotificationHelper`/`NotificationTimer` 已有某些功能通知和动作，不能把它们误计成监督提醒按钮已实现。
- AI端点/模型可存，密钥只在页面会话内。**当前不能实现通知收文本后后台直接调用真实AI**。P1先本地收件→进入应用预览/显式发送；后台AI如需持久凭据，须独立设计授权、Android Keystore、生命周期和撤销，不偷偷持久化现有密钥。
- 自己的通知交互不需要读取其他应用通知。上游已有通知监听功能不等于获得AI读取/上传第三方正文的授权；此调研不扩大上下文采集范围。

## 建议交互实例（尚未实现）

任务通知：“现在是你安排的阅读时间。” → [已完成] [延后10分钟]；点击正文打开监督页。

应用提醒：“当前应用与你设置的这条规则冲突。” → [放行5分钟]；点击正文查看规则与原因。不要在没有使用时长证据时写“你已经刷了40分钟”。

文字回复：“我正在处理工作消息。” → “已收下这条说明，尚未更改规则”；打开后选择“临时放行 / 调整安排 / 忽略说明”。未来若显式AI分析，展示“等待发送 / 分析中 / 建议待确认 / 失败可重试”，只有原生存储成功才写“已调整”。

AI分析结果通知：“复盘已完成，有2条建议待你确认。” → [查看建议]；不在锁屏暴露分析正文，不自动执行建议。此后台结果流程依赖独立后台请求能力，不是当前U8页面请求的既有能力。

## 工程约束与验收

1. 点击正文必须使用直接指向 Activity 的 PendingIntent，不能先到Receiver/Service再启动Activity；Android12对notification trampoline有限制。[Android12行为变更](https://developer.android.com/about/versions/12/behavior-changes-12#notification-trampolines)
2. 本地动作使用显式、非导出Receiver，固定动作白名单；带原生ruleVersion与预生成operationId。PendingIntent身份不能只依赖extras，避免不同提醒串操作。一般动作immutable；RemoteInput单独按平台要求mutable且显式目标，不把可变权限泛化给所有动作。
3. 旧通知遇规则修改/删除/到期不能作用于新规则；重复点击不重复延期，失败不显示成功。通知消失不能证明动作成功，必须核持久化与反馈记录。
4. Receiver只做有界本地处理；网络交给独立可取消/可恢复队列，不能在onReceive同步等模型，也不能假设goAsync可无限运行。[Broadcasts](https://developer.android.com/develop/background-work/background-tasks/broadcasts)
5. Android13起有POST_NOTIFICATIONS运行时权限；拒绝后不能把前台服务状态当通知已展示。[通知权限](https://developer.android.com/develop/ui/compose/notifications/notification-permission)
6. 锁屏默认PRIVATE/publicVersion摘要；API31+敏感动作要求解锁，旧版本走应用确认，不绕过已有应用认证。[Action.setAuthenticationRequired](https://developer.android.com/reference/android/app/Notification.Action.Builder#setAuthenticationRequired(boolean))
7. 分开记录 posted/interactionReceived/applied/failed；notify返回不证明人已看到，dismiss不推断完成，未回复不推断沉迷。默认沿既有有限提醒/反馈记录，不新建无限通知遥测。
8. 定向反例：旧版本动作、重复PendingIntent、保存失败、权限/渠道关闭、进程死亡后操作、锁屏、长/空文本、离线、取消/迟到AI结果。最低成本模型验证；普通模块测试不冒称真实通知手势/锁屏/OEM通过。

## 开发拆分

- N9：通知正文进入监督页 + 本地完成/延后/放行动作；敏感操作解锁边界。不包含RemoteInput或后台AI。
- N10：本地RemoteInput收件、状态回执、应用内待处理列表与明确确认；不保存/借用API密钥。
- U9：根据实际会话设计MessagingStyle/快捷回复；是否接后台AI须先完成独立凭据与请求授权契约。
- R22：在无ANR遮挡的隔离环境验证真实通知交互、锁屏与数据保留；此前R21不算视觉通过。Bubbles/Live Updates独立后排，不阻塞P0。
