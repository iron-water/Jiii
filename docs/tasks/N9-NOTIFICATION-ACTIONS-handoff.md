# N9-NOTIFICATION-ACTIONS 交接

- status=completed
- deliveryBoundary=module_ready（实现与定向测试源码交付；编译、测试执行、Manifest接线与产品验收未完成）
- worktree=`C:/Users/mio/.codex/worktrees/notification-actions/Jiii`
- branch=detached HEAD
- baseCommit=`cd4214a02b232b7e23295c38606dedb988615ba9`
- implementationCommit=`3683b29ae5d63c2e40f67ea67898bfa6a68429f8`
- 写卡前实际 HEAD 为上述 implementationCommit；本卡随后单独提交，真实 finalHEAD 在主动回传给出，不自指或冒充实现 SHA。
- 主控 threadId=`01a13916-2d49-7073-9078-6fd144498681`
- stoppedWriting=true（本卡提交后只读核对与主动回传，不再修改任何源码/测试/文档）

## 实现范围

实现提交仅包含以下六个允许文件，706新增/12删除；其他已有源码、共享入口、Manifest/Gradle/权限未改。

1. `app/android/app/src/main/java/com/mindful/android/supervision/NotificationActions.kt`：提醒正文和常驻通知使用直接显式 MainActivity ACTION_VIEW + `com.mindful.android://open/supervision`、immutable getActivity，无Receiver/Service启动Activity跳板。提醒为PRIVATE并带简短publicVersion，不在公开锁屏摘要写规则标题或应用详情。保留原图标资源技术ID。
2. API31+发布 task complete/无minutes、snooze/固定10分钟，avoidApp allow/固定5分钟；每个变更Action调用 setAuthenticationRequired(true)。API24..30只给“进入应用确认”的Activity按钮，不创建变更广播入口。
3. 发布时读取当前规则与原生ruleVersion，使用event.id作为publicationId，每个动作提前生成独立UUID operationId。显式同包Receiver、immutable getBroadcast；URI身份包含owner/ruleId/ruleVersion/publicationId/action/operationId，requestCode相同也不靠extras区分。分钟与动作标签由白名单计算，绝不接受Intent title/text或任意分钟。
4. `ReminderActionReceiver.kt`：严格验证action、同包显式component/package、无extras/categories/type/selector/clipData，解析规范URI。API31+才允许变更，Receiver再查isKeyguardLocked/isDeviceLocked，写入前二次复查；Keyguard不可读按拒绝处理。只调用既有Store.applyFeedback，不改全局enabled、权限或规则保存逻辑，捕获异常，不日志输出输入/用户正文。
5. `N9NotificationPolicy.kt`：纯身份/固定参数策略与N9通知事务协调。publish/handle/cancelAll共用同进程串行锁；先核系统当前tag/id通知的publicationId+ruleVersion+原发布动作身份集合，写入成功后再次核同一发布才撤通知，失败也只更新同一发布。没有当前匹配通知的旧动作直接忽略。同一ruleVersion后来再次提醒仍有新publicationId，旧成功operationId重放不会撤掉或覆盖新通知。
6. 为防系统enqueue/cancel后的activeNotifications查询暂时滞后，协调器只缓存每ruleId最新publicationId及actionable位；每次实际发布按当前规则ID集修剪。它只是通知身份元数据，不保存规则、反馈或另建持久化真源。冷启动无缓存时依赖系统通知内的发布元数据与既有Store校验。成功/失败/服务取消均退休对应发布，排队重复不能再次写入；缓存不承诺跨进程持久化。
7. `SupervisionService.kt`只改通知接线：postReminder传入准确rule快照、委托新helper构造/发布；原notificationsAllowed/Store.enabled/渠道检查仍在前，notify正常返回及channelAllowed共同决定post成功；只有post成功才recordAlert，未改记录顺序或渠道策略。常驻通知接直达监督页及PRIVATE/publicVersion；原批量取消委托相同串行helper。

## 反馈持久化风险与主控裁定

静态阅读发现既有Store.applyFeedback与draft/observation不同：commit(false)后若Android已更新内存，成功账本的同ID重试会直接return，没有pending重提交标记。已立即主动报告主控，未在禁写Store文件修复，也未运行反例冒称已复现。

主控明确裁定：N9 fail-closed；失败通知移除变更广播动作，仅保留监督页核对，Store pending由另包修。现实现任何applyFeedback异常都会把该发布标记为不可操作，取消原动作PendingIntent，并用同tag/id重建固定“操作结果未核实”说明，清动作身份/按钮，保留进入监督页入口。不从原通知复制正文extras，避免错误说明被旧正文覆盖。通知更新自身异常仍不抛出；同进程失败发布标记继续阻挡排队重复。通知更新失败或系统/进程异常的真实表现未做设备验证，不能把通知消失或内存反馈当磁盘成功。

## 定向测试源码（全部 notRun）

- `NotificationActionsPolicyTest.kt`：6项。固定complete/snooze10/allow5；operationId在发布时绑定、重解析不变；不同规则（含hash碰撞）/版本/发布/action/operation URI不串；中文与URI分隔符opaque ruleId保真；恶意/空/未知字段路径/外域/伪UUID/超长参数拒绝；重复operationId构造拒绝；API24..30保守降级策略。
- `ReminderActionStoreTest.kt`：15项。复用现有MemoryPreferences与真实SupervisionStore代码，覆盖成功固定参数/重复不延期、complete/allow及全局enabled保持、锁屏/低版/二次加锁拒写、未知动作身份、旧版本/删除/过期/停用失败不撤通知、commit失败（含applyBeforeFailure内存已变）不重试冒成功、失败通知更新抛异常后排队重复阻挡、同版本新publication隔离、系统查询暂滞后、处理期间通知替换不受影响、冷Receiver、Keyguard/通知查询失败、cancel异常、服务取消后滞后视图和并发发布串行性。

这些只是必要的策略/Store fixture测试源码；没有真实PendingIntent、锁屏解锁、通知手势或Android系统通知对象执行证据。没有以测试数量当通过数量，没有实际运行红/绿反例。

## 实际执行与核对

- 本次所有命令显式使用notification-actions新树；旧0514与ai-behavior-review树未写。开工树干净，真实起点cd4214a。
- 已读取AGENTS/PLAN/STATUS/CONTRACT/NOTIFICATION-ACTIONS-CONTRACT、N9任务书、ANDROID-NOTIFICATION-INTERACTION调研及现有Service/Store/反馈/规则/测试fixture。
- 只做源码静态核对、`git diff --check`、暂存`git diff --cached --check`，均无空白错误。完整读取修改后的Service差异和新增关键文件，暂存路径仅本包六文件。
- 针对Manifest/MainActivity/Store/Rules/Bridge/Gradle/Flutter的`git diff --exit-code`无差异。实现提交后树干净，后续只加本卡。
- 查阅官方API用于实现选择：[Action.Builder.setAuthenticationRequired](https://developer.android.com/reference/android/app/Notification.Action.Builder#setAuthenticationRequired(boolean))、[NotificationManager.getActiveNotifications](https://developer.android.com/reference/android/app/NotificationManager#getActiveNotifications())。API31认证约束和系统当前通知查询仅为文档/源码依据，不是本机运行通过。
- 未执行Kotlin编译/静态编译器、JUnit/Gradle/Flutter测试、build、模型试跑、设备/AVD/GUI/安装/真实AI。依派单，将执行lead留给显式免费`devin/swe-2/high`，不得把本卡当已编译或已通过分析。

## 待主控接线与后续验证

Manifest由主控单写，需在application中注册（不要intent-filter，不要另设android:process，以保持与Service相同进程的发布串行锁）：

```xml
<receiver
    android:name=".supervision.ReminderActionReceiver"
    android:exported="false" />
```

主控需独立审查并安排免费会话编译与运行两新增测试类及必要既有通知/Store回归。按项目已有NativeTest工具执行，不在本轮强模型实现会话构建。另包Store反馈pending修复须独立收卡/验证，不由本包冒称完成。

APK与隔离设备验收待做：真实正文/常驻深链接及应用访问保护；API31+认证解锁与Receiver锁复查；24..30仅入应用；恶意外部广播被非导出拒绝；真实PI身份/进程死亡后动作、同版本二次提醒与旧成功动作重放、失败更新/渠道关闭/关通知不记成功。需遵守保留数据设备不可运行卸载型harness边界；模块fixture不等于系统/OEM/真机验收。

## 临时状态与副作用

没有设备/AVD、权限、服务、包、数据或全局配置变更，没有凭据/adbkey读取、网络AI、付费调用、推送、历史改写或工作树清理；无需恢复的临时状态。未启动编译器/测试/build进程，无遗留运行进程。本卡提交后读回并取真实finalHEAD，再按授权主动回传主控并核工具成功。
