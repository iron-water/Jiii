# R30-REMOTEINPUT-AUDIT 交接

- status=completed / 未发现可执行反例
- worktree=`C:/Projects/Jiii`（主树，只读审核）
- 审核 HEAD=`ea0b64d38a42133153fa4420710a8c507502e0c5`（派单写 source c615f04，主树已前进到 ea0b64d；本次审核对象为 ea0b64d 当前源码）
- 主控 threadId=`01a13916-2d49-7073-9078-6fd144498681`
- stoppedWriting=true

## 审核范围与方法

只读独立审核。未跑测试/设备/模拟器/模型/ADB；未修改产品/测试/依赖。依据：真实源码 + AOSP master 源码（RemoteInput.java、ClipData.java、RemoteInputView.java、NotificationManagerService.java 已下载至 work/ 作证据缓存）。minSdk=24（app/android/build.gradle:2）。

审核文件：
- `app/android/app/src/main/java/com/mindful/android/supervision/NotificationReplyActions.kt`
- `NotificationReplyPolicy.kt` / `NotificationReplyTransactions.kt` / `NotificationReplyStore.kt` / `NotificationReplyBridge.kt` / `NotificationReplyReceiver.kt`
- `NotificationActions.kt`（N9 交互面）/ `N9NotificationPolicy.kt` / `MainActivity.kt` / `AndroidManifest.xml`

## 逐项核对（每项给文件行+官方出处）

### 1. 标准 ClipData 形状 vs replyText 白名单 —— 一致，不会拒绝

AOSP `RemoteInput.addResultsToIntent`（RemoteInput.java:446-464，master）：`intent.setClipData(ClipData.newIntent(RESULTS_CLIP_LABEL, clipDataIntent))`，其中 `RESULTS_CLIP_LABEL="android.remoteinput.results"`（:73），`clipDataIntent = new Intent()`（:450，无 action/component/data/type/selector/categories），extras 只含 `EXTRA_RESULTS_DATA="android.remoteinput.resultsData"`（Bundle）。`ClipData.newIntent`（ClipData.java:1013-1016）产出 `MIMETYPES_TEXT_INTENT` 单 item，`item.intent=clipDataIntent`，无 uri/text/htmlText。

系统侧 `RemoteInput.setResultsSource`（RemoteInput.java:515-520）仅向同一 clipDataIntent 加 `EXTRA_RESULTS_SOURCE="android.remoteinput.resultsSource"`。

`NotificationReplyActions.kt` 中 `replyText`（:63-83）逐项要求：itemCount==1、label=="android.remoteinput.results"、hasMimeType(MIMETYPE_TEXT_INTENT)、item 无 uri/text/htmlText、嵌套 Intent 无 data/type/selector/clipData/component/package/action/categories、extras key ⊆ {resultsData, resultsSource}、results.keySet()=={jiii_reply_text}。**与 AOSP 标准形状逐字段吻合，标准文本 RemoteInput 不会被拒。**

`getDataResultsFromIntent` 双重检查（:77-78，API>=26）正确：data results 需 extras 含 `android.remoteinput.dataTypeResultsData<mime>`（RemoteInput.java:79-80、497），该 key 已被前置 extras 白名单拒绝；文本结果不含 dataTypeResultsData → 通过。结论：防御层与系统语义对齐。

### 2. PendingIntent 填充与 mutability —— 正确

- `addReplyAction`（NotificationReplyActions.kt:31-33）：`FLAG_UPDATE_CURRENT or (SDK>=31 ? FLAG_MUTABLE : 0)`。API<31 无 mutability 概念，系统默认可被 RemoteInput 填充 → `else 0` 正确。API31+ 必须 FLAG_MUTABLE 系统才能填充 RemoteInput 结果 → 正确。
- **仅 reply 动作 mutable**：N9 feedback PendingIntent（NotificationActions.kt:74-75）与 inbox/content Intent（:127-132）均 FLAG_IMMUTABLE；MainActivity 入口 getActivity 也 IMMUTABLE。符合"只有该动作 PendingIntent 可 mutable"。
- PendingIntent 身份：PendingIntent 匹配基于 Intent.filterEquals（action/data/type/component/package/categories）。N10 intent action=`NOTIFICATION_REPLY` + component=`NotificationReplyReceiver` + data=`jiii-notification://<pkg>/reply/<ruleId>/<version>/<pubId>/<replyId>`；N9 action=`NOTIFICATION_FEEDBACK` + component=`ReminderActionReceiver` + data=…/feedback/…。两者 action/component/data 全不同 → 独立 PendingIntent，无 UPDATE_CURRENT 串扰。requestCode 全为 0 不构成碰撞（filterEquals 参与等价）。

### 3. setAuthenticationRequired —— 正确按版本守卫

`addReplyAction`（:43）`if (Build.VERSION.SDK_INT >= 31) action.setAuthenticationRequired(true)`。该方法 API 31 引入；契约明确"API31+ 额外设置"。API24-30 无此 API → 守卫正确。minSdk=24 保证 addRemoteInput（API 20+）可用。

### 4. Receiver 侧 Keyguard 兜底 —— 全版本覆盖

`NotificationReplyReceiver.kt:14-17`：`keyguard.isKeyguardLocked || keyguard.isDeviceLocked`，任意锁定即 locked=true；KeyguardManager 缺失（null）直接 return，不会误判为解锁。
`NotificationReplyTransactions.handle`（:30-32）：保存前 `locked() || !matches() || locked()` 双重检查，窗口期二次确认；保存后 `stillCurrent` 再校验才发回执。锁定结果→Outcome.IGNORED，不发"已保存"回执。

### 5. 回执保留 N9 feedback —— 元数据与 PendingIntent 均保留

`port.receipt`（NotificationReplyActions.kt:93-120）：
- `remaining` = 原 actions 滤掉本 reply identity 的动作（:100-104），其余（含 N9 feedback Action 对象及其 immutable PendingIntent）原样 `receipt.addAction(it)`（:119）→ N9 动作在新通知上仍指向 ReminderActionReceiver，intent 结构未变。
- extras 显式携带 `N9_ACTIONS` 原 array（:109-111）→ N9 `port.current()`（NotificationActions.kt:96-104）继续读到 publicationId/ruleVersion/identities，`matches()` 中 identity 在 identities 集合内的判定仍满足 → **保存回执后 N9 feedback 可继续触发**。
- 被移除的 reply PendingIntent `actionIntent?.cancel()`（:102）→ 防二次填充覆写。

### 6. consumed 去重 —— 键为 ruleId 的 per-通知单回复语义正确

`NotificationReplyTransactions.kt:13` `consumed: LinkedHashMap<ruleId, replyId>`（上限 200，LRU）。`matches()` 第一关 `consumed[ruleId] == source.id`：同 replyId 重送 → 命中 → IGNORED（幂等）；新 publication 生成新 replyId → 不命中 → 可处理。契约"每条实际发布的提醒最多一条说明"由 `consumed[ruleId]=source.id` 落（:38）+ `Store.append` 的 `publicationId` 唯一约束（:28-30）双重保证。200 上限对应契约"去重并不承诺超出持久50条保留窗口的无限重放保护"。

### 7. current() 绑定实际通知 —— 三层身份校验

`port.current`（:68-79）先查 `activeNotifications` 中 `tag==jiii_supervision_<ruleId> && id==ruleId.hashCode()` 的系统当前通知（app 自身通知，API23+ `getActiveNotifications` 同包可读），再要求 extras IDENTITY 解析出的 source.ruleId==参数、PUBLICATION==publicationId、VERSION==ruleVersion，且带该 identity 的动作恰好 1 个、其 PendingIntent creatorPackage==本包。冷进程无 latest 缓存时 `permitsCurrentPublication` 缺省放行但 `current()` 仍以系统通知为准 → 不凭内存冒认。

### 8. URI 身份严格性 —— 白名单+回环校验

`NotificationReplyPolicy.parse`（:74-85）：scheme/authority/port/query/fragment/userInfo 全固定，rawPath 必须 6 段且第 2 段 `reply`；解码后重建 `identity(owner, source) == raw` 回环校验，拒绝百分号别名/编码技巧。`source()`（:51-57）先校验 action/component/package/selector/type/categories 再 parse → 恶意 URI/无来源意图被拒。

## 未验证/边界

- **设备行为未验**：RemoteInput 在实际 SystemUI/SystemServer 的填充序列、OEM 差异、进程重建后 `activeNotifications` 实时性、Keyguard 转换竞态——本审核仅源码与 AOSP 对照，不构成设备验收。版本分支逻辑与 `RemoteInput.getResultsFromIntent` 的 Bundle 反序列化在真实通知中的行为需 R29 设备会话确认。
- `consumed` 是进程内 map，进程重建后清空；同 replyId 重送在重建后依赖 `Store.append` 的幂等冲突兜底——语义正确但属持久层，非本审核设备范围。
- `RemoteInputHistory` 相关"保留输入供机主核对"契约未实现（代码未调用 `setRemoteInputHistory`）——契约用"可以保留"表述，非强制，不构成缺陷，仅记录为未实现的可选能力。
- `getResultsFromIntent` 的 results Bundle 中 value 被强制转 `CharSequence`（:82）→ 非文本结果返回 null → handle 按 invalid_argument FAILED；不会误把 data result 当文本。

## 结论

按派单口径：在源码 + AOSP master 对照范围内，**未发现可执行反例**。RemoteInput 标准 ClipData 形状与 `replyText` 白名单逐字段一致；PendingIntent mutability/`setAuthenticationRequired` 版本守卫正确；N9 元数据与 PendingIntent 在回执中完整保留；Keyguard 三层校验覆盖；URI 身份回环严格。

阻断等级：无。遗留项全部归入"设备验收未验"（属 R29 范围）与"RemoteInputHistory 可选能力未实现"（非契约强制）。本审核不替代设备实测。