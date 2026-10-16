# R30-REMOTEINPUT-AUDIT 交接

- status=completed / 未发现可执行反例
- worktree=`C:/Projects/Jiii`（主树，只读审核）
- 审核 HEAD=`ea0b64d38a42133153fa4420710a8c507502e0c5`（派单写 source c615f04，主树已前进到 ea0b64d；本次审核对象为 ea0b64d 当前源码）
- 主控 threadId=`01a13916-2d49-7073-9078-6fd144498681`
- stoppedWriting=true

## 审核范围与方法

只读独立审核。未跑测试/设备/模拟器/模型/ADB；未修改产品/测试/依赖。依据：真实源码 + AOSP master 源码（证据缓存见下）。minSdk=24（app/android/build.gradle:2）。

审核文件：
- `app/android/app/src/main/java/com/mindful/android/supervision/NotificationReplyActions.kt`
- `NotificationReplyPolicy.kt` / `NotificationReplyTransactions.kt` / `NotificationReplyStore.kt` / `NotificationReplyBridge.kt` / `NotificationReplyReceiver.kt`
- `NotificationActions.kt`（N9 交互面）/ `N9NotificationPolicy.kt` / `MainActivity.kt` / `AndroidManifest.xml`

## 证据出处与缓存

AOSP 源码均来自 android.googlesource.com `platform/frameworks/base` 仓库，`master` 分支；查询时点该分支 HEAD commit = `1cdfff555f4a21f71ccc978290e2e212e2f8b168`（Treehugger autosubmit, 2025-03-26）。行号对应该 commit 下文件内容，master 前进后行号可能漂移。

| 缓存文件（绝对路径） | AOSP 路径 | 完整 URL |
|---|---|---|
| `C:/Users/mio/Documents/Codex/2026-10-16/jiii-v27-validation/work/RemoteInput-aosp-master.java` | `core/java/android/app/RemoteInput.java` | https://android.googlesource.com/platform/frameworks/base/+/1cdfff555f4a21f71ccc978290e2e212e2f8b168/core/java/android/app/RemoteInput.java |
| `C:/Users/mio/Documents/Codex/2026-10-16/jiii-v27-validation/work/ClipData-aosp-master.java` | `core/java/android/content/ClipData.java` | https://android.googlesource.com/platform/frameworks/base/+/1cdfff555f4a21f71ccc978290e2e212e2f8b168/core/java/android/content/ClipData.java |
| `C:/Users/mio/Documents/Codex/2026-10-16/jiii-v27-validation/work/aosp-src-0.java` | `services/core/java/com/android/server/notification/NotificationManagerService.java` | https://android.googlesource.com/platform/frameworks/base/+/1cdfff555f4a21f71ccc978290e2e212e2f8b168/services/core/java/com/android/server/notification/NotificationManagerService.java |
| `C:/Users/mio/Documents/Codex/2026-10-16/jiii-v27-validation/work/aosp-src-1.java` | `packages/SystemUI/src/com/android/systemui/statusbar/RemoteInputController.java` | https://android.googlesource.com/platform/frameworks/base/+/1cdfff555f4a21f71ccc978290e2e212e2f8b168/packages/SystemUI/src/com/android/systemui/statusbar/RemoteInputController.java |
| `C:/Users/mio/Documents/Codex/2026-10-16/jiii-v27-validation/work/aosp-src-3.java` | `packages/SystemUI/src/com/android/systemui/statusbar/policy/RemoteInputView.java` | https://android.googlesource.com/platform/frameworks/base/+/1cdfff555f4a21f71ccc978290e2e212e2f8b168/packages/SystemUI/src/com/android/systemui/statusbar/policy/RemoteInputView.java |
| `C:/Users/mio/Documents/Codex/2026-10-16/jiii-v27-validation/work/aosp-src-5.java` | `core/java/android/app/Notification.java` | https://android.googlesource.com/platform/frameworks/base/+/1cdfff555f4a21f71ccc978290e2e212e2f8b168/core/java/android/app/Notification.java |

**版本边界**：本次只对照 `master@1cdfff55` 单一版本源码，**未逐版读取 API 24–35 各 release 分支**的 RemoteInput/ClipData/NMS/SystemUI 实现，也未对照任何 OEM 分叉（小米 MIUI、华为 EMUI、三星 OneUI 等常在 SystemUI/通知填充路径有改动）。因此下文"与标准形状一致"仅表示**未发现与 master 标准形状的冲突**，不等于对所有历史 release 或 OEM 版本的兼容性保证；那些版本/分叉是否产生额外 extras、额外 item、不同 label 或改动嵌套 Intent 结构，需按对应 release 标签源码或 R29 设备实测分别确认。
## 逐项核对（每项给文件行+官方出处）

### 1. 标准 ClipData 形状 vs replyText 白名单 —— 与 master 标准形状一致，未发现冲突

AOSP `RemoteInput.addResultsToIntent`（RemoteInput.java:446-464，master）：`intent.setClipData(ClipData.newIntent(RESULTS_CLIP_LABEL, clipDataIntent))`，其中 `RESULTS_CLIP_LABEL="android.remoteinput.results"`（:73），`clipDataIntent = new Intent()`（:450，无 action/component/data/type/selector/categories），extras 只含 `EXTRA_RESULTS_DATA="android.remoteinput.resultsData"`（Bundle）。`ClipData.newIntent`（ClipData.java:1013-1016）产出 `MIMETYPES_TEXT_INTENT` 单 item，`item.intent=clipDataIntent`，无 uri/text/htmlText。

系统侧 `RemoteInput.setResultsSource`（RemoteInput.java:515-520）仅向同一 clipDataIntent 加 `EXTRA_RESULTS_SOURCE="android.remoteinput.resultsSource"`。

`NotificationReplyActions.kt` 中 `replyText`（:63-83）逐项要求：itemCount==1、label=="android.remoteinput.results"、hasMimeType(MIMETYPE_TEXT_INTENT)、item 无 uri/text/htmlText、嵌套 Intent 无 data/type/selector/clipData/component/package/action/categories、extras key ⊆ {resultsData, resultsSource}、results.keySet()=={jiii_reply_text}。**与 AOSP master 标准形状逐字段一致：在本次对照的 master 源码上未发现标准形状冲突。**（"不会被拒"仅限 master；历史 release/OEM 分叉的填充形状未逐版核对，见上"版本边界"。）

`getDataResultsFromIntent` 双重检查（:77-78，API>=26）正确：data results 需 extras 含 `android.remoteinput.dataTypeResultsData<mime>`（RemoteInput.java:79-80、497），该 key 已被前置 extras 白名单拒绝；文本结果不含 dataTypeResultsData → 通过。结论：防御层与 master 系统语义对齐；历史版本 dataTypeResultsData 键名未逐版核对。

### 2. PendingIntent 填充与 mutability —— 与 master/公开文档语义一致

- `addReplyAction`（NotificationReplyActions.kt:31-33）：`FLAG_UPDATE_CURRENT or (SDK>=31 ? FLAG_MUTABLE : 0)`。API<31 无 mutability 概念，系统默认可被 RemoteInput 填充 → `else 0` 符合公开文档语义（API<31 无 mutability 标志，系统默认可被 RemoteInput 填充）。API31+ 需 FLAG_MUTABLE 才能被填充——此为公开 API 文档要求；本审核未在 API24/31 真机验证系统填充行为。
- **仅 reply 动作 mutable**：N9 feedback PendingIntent（NotificationActions.kt:74-75）与 inbox/content Intent（:127-132）均 FLAG_IMMUTABLE；MainActivity 入口 getActivity 也 IMMUTABLE。符合"只有该动作 PendingIntent 可 mutable"。
- PendingIntent 身份：PendingIntent 匹配基于 Intent.filterEquals（action/data/type/component/package/categories）。N10 intent action=`NOTIFICATION_REPLY` + component=`NotificationReplyReceiver` + data=`jiii-notification://<pkg>/reply/<ruleId>/<version>/<pubId>/<replyId>`；N9 action=`NOTIFICATION_FEEDBACK` + component=`ReminderActionReceiver` + data=…/feedback/…。两者 action/component/data 全不同 → 独立 PendingIntent，无 UPDATE_CURRENT 串扰。requestCode 全为 0 不构成碰撞（filterEquals 参与等价）。

### 3. setAuthenticationRequired —— 正确按版本守卫

`addReplyAction`（:43）`if (Build.VERSION.SDK_INT >= 31) action.setAuthenticationRequired(true)`。该方法 API 31 引入（公开 SDK 文档）；契约明确"API31+ 额外设置"。API24-30 无此 API → 守卫逻辑与文档一致。minSdk=24 保证 addRemoteInput（API 20+）可编译调用；API24/31 真机上该守卫与 RemoteInput 填充的交互未实测。

### 4. Receiver 侧 Keyguard 兜底 —— 源码层面覆盖

`NotificationReplyReceiver.kt:14-17`：`keyguard.isKeyguardLocked || keyguard.isDeviceLocked`，任意锁定即 locked=true；KeyguardManager 缺失（null）直接 return，不会误判为解锁。
`NotificationReplyTransactions.handle`（:30-32）：保存前 `locked() || !matches() || locked()` 双重检查，窗口期二次确认；保存后 `stillCurrent` 再校验才发回执。锁定结果→Outcome.IGNORED，不发"已保存"回执。以上为源码层面兜底；`isDeviceLocked` 在 API24-30 OEM 实现差异及锁屏转换竞态未实测。

### 5. 回执保留 N9 feedback —— 元数据与 PendingIntent 均保留

`port.receipt`（NotificationReplyActions.kt:93-120）：
- `remaining` = 原 actions 滤掉本 reply identity 的动作（:100-104），其余（含 N9 feedback Action 对象及其 immutable PendingIntent）原样 `receipt.addAction(it)`（:119）→ N9 动作在新通知上仍指向 ReminderActionReceiver，intent 结构未变。
- extras 显式携带 `N9_ACTIONS` 原 array（:109-111）→ N9 `port.current()`（NotificationActions.kt:96-104）继续读到 publicationId/ruleVersion/identities，`matches()` 中 identity 在 identities 集合内的判定仍满足 → **保存回执后 N9 feedback 在源码层面仍可触发**（设备上 SystemUI 对回执通知的按钮渲染/分发未实测）。
- 被移除的 reply PendingIntent `actionIntent?.cancel()`（:102）→ 防二次填充覆写。

### 6. consumed 去重 —— 键为 ruleId 的 per-通知单回复语义正确

`NotificationReplyTransactions.kt:13` `consumed: LinkedHashMap<ruleId, replyId>`（上限 200，LRU）。`matches()` 第一关 `consumed[ruleId] == source.id`：同 replyId 重送 → 命中 → IGNORED（幂等）；新 publication 生成新 replyId → 不命中 → 可处理。契约"每条实际发布的提醒最多一条说明"由 `consumed[ruleId]=source.id` 落（:38）+ `Store.append` 的 `publicationId` 唯一约束（:28-30）双重保证。200 上限对应契约"去重并不承诺超出持久50条保留窗口的无限重放保护"。

### 7. current() 绑定实际通知 —— 三层身份校验（源码层面）

`port.current`（:68-79）先查 `activeNotifications` 中 `tag==jiii_supervision_<ruleId> && id==ruleId.hashCode()` 的系统当前通知（app 自身通知，API23+ `getActiveNotifications` 同包可读），再要求 extras IDENTITY 解析出的 source.ruleId==参数、PUBLICATION==publicationId、VERSION==ruleVersion，且带该 identity 的动作恰好 1 个、其 PendingIntent creatorPackage==本包。冷进程无 latest 缓存时 `permitsCurrentPublication` 缺省放行但 `current()` 仍以系统通知为准 → 不凭内存冒认（源码层面）；activeNotifications 返回时延与同包可见性在 OEM 上未实测。

### 8. URI 身份严格性 —— 白名单+回环校验

`NotificationReplyPolicy.parse`（:74-85）：scheme/authority/port/query/fragment/userInfo 全固定，rawPath 必须 6 段且第 2 段 `reply`；解码后重建 `identity(owner, source) == raw` 回环校验，拒绝百分号别名/编码技巧。`source()`（:51-57）先校验 action/component/package/selector/type/categories 再 parse → 恶意 URI/无来源意图被拒。

## 未验证/边界

- **设备行为未验**：RemoteInput 在实际 SystemUI/SystemServer 的填充序列、OEM 差异、进程重建后 `activeNotifications` 实时性、Keyguard 转换竞态——本审核仅源码与 AOSP 对照，不构成设备验收。版本分支逻辑与 `RemoteInput.getResultsFromIntent` 的 Bundle 反序列化在真实通知中的行为需 R29 设备会话确认。
- `consumed` 是进程内 map，进程重建后清空；同 replyId 重送在重建后依赖 `Store.append` 的幂等冲突兜底——语义正确但属持久层，非本审核设备范围。
- `RemoteInputHistory` 相关"保留输入供机主核对"契约未实现（代码未调用 `setRemoteInputHistory`）——契约用"可以保留"表述，非强制，不构成缺陷，仅记录为未实现的可选能力。
- `getResultsFromIntent` 的 results Bundle 中 value 被强制转 `CharSequence`（:82）→ 非文本结果返回 null → handle 按 invalid_argument FAILED；不会误把 data result 当文本。

## 结论

按派单口径：在源码 + AOSP `master@1cdfff55` 对照范围内，**未发现标准形状冲突或可执行反例**。RemoteInput 标准 ClipData 形状与 `replyText` 白名单在 master 上逐字段一致；PendingIntent mutability/`setAuthenticationRequired` 版本守卫与公开文档语义一致；N9 元数据与 PendingIntent 在回执中完整保留；Keyguard 三层校验源码层面覆盖；URI 身份回环严格。以上不构成对 API24–35 各 release 分支或 OEM 分叉的兼容性声明——那些版本/分叉的 RemoteInput 填充实现未逐一读取，需按 release 标签源码或设备实测分别确认。

阻断等级：无。遗留项全部归入"设备验收未验"（属 R29 范围）与"RemoteInputHistory 可选能力未实现"（非契约强制）。本审核不替代设备实测。