# U10-NOTIFICATION-REPLIES-UI 交接

- status=completed
- deliveryBoundary=module_ready（实现与测试源码交付；测试执行、分析、共享接线与产品验收未完成）
- worktree=`C:/Users/mio/.codex/worktrees/notification-reply-ui/Jiii`
- baseCommit=`7faecce7e167d922290c0283d5e9e9af0c834623`
- implementationCommit=`2004a8a978d2fc4bd4747e45f620c179449c31bd`（包含初版实现 `d2fdff556b088781c186cb9911984520f7af731d`；本提交修复主控早审指出的恢复读取/失败写状态协调）
- 本卡独立提交；真实 finalHEAD 在主动回传中给出，不在卡中自指。
- 实现模型按派单为 `gpt-6.1-sol/high`；本会话没有担任测试 lead，没有运行测试/分析/编译/构建。
- 主控 threadId=`01a13916-2d49-7073-9078-6fd144498681`
- stoppedWriting=true

## 改动与所有权

仅新增七个模块/测试文件及本卡。未修改导航、监督页、MainActivity、Manifest、原生、依赖、锁文件或旧 feature；未操作主树及旧工作树。

- `app/lib/features/notification_replies/notification_replies_models.dart`：严格 `ReplyInboxSnapshot` / `NotificationReplyEntry`。顶层及条目精确字段，schemaVersion 必须整数1，时间必须整数且在 0..253402300799999，标准小写UUID，ID唯一，最多50条；列表独立拷贝且不可变，条目字段不可变，保留原生追加顺序而非按时钟排序。坏响应抛固定异常，不能变成空成功。
- `app/lib/features/notification_replies/notification_replies_api.dart`：默认 `jiii.notificationReplies.v1` MethodChannel，`getSnapshot()` 无参数，`markReviewed(String id)` 仅传 `{id}`。可继承注入 fake。写返回除严格结构校验外，还要求该目标存在且 reviewed=true，否则不当作保存确认。模型从 API 文件 export。
- `app/lib/features/notification_replies/notification_replies_screen.dart`：独立中文收件页面，纯 `SelectableText` 显示原文、本机收到时间、待查看/已查看，来源仅“来自监督提醒”。不直接显示规则ID/UUID或假装当前规则名。收到成功的标记快照后才更新；加载/写入/回调期间禁用重复操作，失败保留原列表，异常正文不回显。
- `app/test/features/notification_replies/notification_replies_fixtures.dart`：合成快照及可继承 fake API，无网络/设备/凭据。
- 三个 `*_test.dart`：6 项模型、4 项 API、18 项页面测试源码，合计 **28项待执行**。

## 主控补充契约已落实

本树的起点契约没有后补 Unicode/文案段。已按主控消息只读主树 `C:/Projects/Jiii/docs/NOTIFICATION-REPLIES-CONTRACT.md` 最新内容，未同步、合并或修改共享文档。

- 固定空白集合为 `0009..000D,0020,0085,00A0,1680,2000..200A,2028,2029,202F,205F,3000,FEFF`；不依赖 Dart/Kotlin 默认 trim。snapshot 中 text 必须已经按此集合裁首尾，且非空、最多1000 UTF16单位；非法文本拒绝而非截断或静默改写。ruleId 按同集合判非空但保留原值，最多80 UTF16单位。
- text/ruleId 均检查 UTF16 完整代理对，拒绝孤立高/低 surrogate；完整 emoji 允许。模型保留关联ID供内部使用，页面不展示这些ID。
- 错误提示使用“通知回复暂不可用”“读取通知回复失败”“未能确认已查看状态已保存”等机主可理解文案；不向机主讲 channel/schema、实现防线或接线术语。无回调则禁用并显示相应功能暂不可用。

## 异步与失败边界

- 仅首次、手动刷新、前台恢复读取。没有 timer/轮询、网络、推送、全局 provider、SupervisionApi 写入或文本指令解析。
- 所有读取、标记、导航回调有代次及 mounted 检查；旧读不能覆盖新写，旧请求 finally 不能结束新请求的 busy 状态。注入 API 变化时隔离旧来源的迟到结果。
- 恢复发生在写入/回调期间时合并成一次后续读取，避免读写竞态。读取恢复成功会清除旧读取失败提示；写失败另记待核对目标ID，不拿读取成功直接抹掉该失败。
- 失败写后的读取按实际目标状态协调：reviewed=true 时清除旧错误，并显示“上次标记未能确认保存；已重新核对，该回复为已查看”；仍 pending 时说明最新状态仍待查看；目标缺失时明确无法核对上次标记结果。后两者不声称保存成功，也不在已经更新列表后继续声称原列表未变。此修订来自主控早审，未伪称测试发现或运行通过。
- `_navigate` 捕获同步与异步回调异常；离页后迟到结果/异常不 setState。不会因点击草案/监督页就自动 markReviewed、改规则或显示假处理成功。

## 测试源码覆盖（尚未执行）

- 模型6项：源集合后续变动与不可变性；原生顺序；Unicode固定空白含 BOM/NEL/空白-only；内层空白与原始 ruleId 保真；孤立 surrogate；500 emoji=1000 UTF16单位与超限；schema/缺失/未知字段、UUID/布尔/时间类型与范围、50条/重复ID。
- API4项：默认 channel 与确切参数；空/坏快照拒绝；标记返回目标不存在/未reviewed时拒绝；非法ID不发通道调用及 storage_error 仍失败。
- 页面18项：未确认空列表不冒成功；纯文本与隐私；无回调禁用；无轮询/自动标记；刷新/保存失败保留列表；写入待确认与重复操作；坏标记回执；旧读晚于新读/新写；恢复排队；读取/写入/回调期间离页与迟到失败；Unicode原文回调一次；同步/异步导航错误与重试；成功导航不消耗回复；替换API后旧finally不解除新busy；读取失败后resume恢复；写失败+queued resume返回已查看时可见核对结果；目标缺失时保留未能核对说明（原有queued resume返回pending用例也已加强断言）。

## 实际执行与证据

- 已读取本树 AGENTS、PLAN、STATUS、CONTRACT、任务书与通知回复契约，以及主控后补的主树契约。
- 已执行 `C:/Projects/Jiii/.tools/flutter/bin/dart.bat format lib/features/notification_replies test/features/notification_replies`（本树 `app/`）。七文件格式化完成。一次从树根调用同相对目录未找到路径，随后在正确 app 目录修正，无文件副作用。
- formatter 提示本树未准备依赖解析配置，无法解析 `package:flutter_lints/flutter.yaml` 的 include；格式化仍完成。没有把该提示称作 analyze 结果。未为此运行 pub get（避免触发其他 tracked 生成文件）；后续免费验证会话可按授权离线 `flutter pub get --offline --enforce-lockfile` 准备本树。
- staged `git diff --cached --check` exit0；implementation 提交后工作区干净。实际源码计数28项不代表运行通过。
- **未运行** flutter test、dart/flutter analyze、编译、APK build、模型API、设备/AVD/harness/GUI；未读 adbkey、凭据或改全局设置。

## 主控接线

```dart
import 'package:mindful/features/notification_replies/notification_replies_screen.dart';

NotificationRepliesScreen(
  api: optionalFakeOrDefault,
  onUseAsGoal: (String text) async { /* 仅以原文预填草案页 */ },
  onOpenSupervision: () async { /* 打开通用监督列表 */ },
);
```

回调是 `FutureOr<void> Function(String)?` / `FutureOr<void> Function()?`。草案默认允许包空、统计off、不传密钥、仍需机主显式生成/预览/确认，由主控接线负责。原生通道/MainActivity/Manifest/通知跳转与共享入口亦由主控负责；本模块未导入或验证这些共享改动。

下一门槛为免费会话执行本模块28项和定向 analyze，再由主控审核集成；真实通知 RemoteInput、锁屏、进程重建、OEM 与设备运行验收独立，不能用本模块源码或格式化替代。

## 临时状态与恢复

没有设备、权限、服务或后台任务变更，无需恢复；没有新增全局/SDK配置或 tracked 生成文件。保留新受管工作树，不推送、不清理工作树、不改写历史。
