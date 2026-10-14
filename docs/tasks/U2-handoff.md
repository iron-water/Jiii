# U2 M2a 反馈界面交接

- task: U2
- 状态: completed（界面模块实现与本地验证完成；尚未与并行 N2 原生模块集成）
- worktree: `C:\Users\mio\.codex\worktrees\m2-feedback-ui\Jiii`
- 输入 HEAD: `01ee77cdc297e71dc485c2d4aeaafa1f98098741`
- implementationCommit: `c9810d95303fae40b17bffd595b1b8e8831493e4`
- 实现交付 HEAD: `c9810d95303fae40b17bffd595b1b8e8831493e4`。交接卡作为后续独立文档提交；主控回传中提供包含交接卡的最终 HEAD。
- 产品实现只改任务允许范围：`app/lib/features/supervision/**`、`app/test/features/supervision/**`。没有新增依赖、没有修改共享协议、导航、全局 provider 或原生代码。

## 实现

- M1 快照缺少 `ruleStates`/`feedback` 时按空列表解析，兼容现有原生响应；新字段按冻结协议解析版本、抑制状态、完成标志与反馈操作记录。
- 新增 `applyFeedback` MethodChannel API，传递 operationId、ruleId、ruleVersion、action 和可选 minutes。限制 action 集合及 snooze/allow 的 1..1440 分钟参数，其他动作拒绝 minutes。使用 `Random.secure()` 生成 RFC 4122 version 4 UUID。
- 规则卡显示停用/未开始/结束/已完成/暂停至/当前生效/等待原生状态；任务提供完成、延期、恢复，avoidApp 提供临时放行与恢复。延期/放行选项从 10 分钟默认值开始；忙碌期间操作控件禁用。
- 写操作复用现有 `_invalidateReads()` 读写代次机制。成功采用原生完整 snapshot；失败显示明确状态且保留原快照。原生错误映射包含 `rule_expired`、`stale_rule`、`operation_conflict`、`storage_error`。
- 独立“操作记录”展示反馈动作、规则 ID、操作时间、截至时间和 operationId；原有提醒 events 区域保持原语义，不伪装成完整观察时间线。

## 实际验证

- `flutter pub get --offline`: 退出码 0，复用本机缓存；没有联网获取依赖，未修改 pubspec/lock。
- `pwsh -NoProfile -File ..\scripts\verify.ps1 -Task Analyze`: 退出码 0，监督 lib/test scoped analyze 无问题。
- `pwsh -NoProfile -File ..\scripts\verify.ps1 -Task Test`: 退出码 0，15 项全部通过（原有 6 项，加 API 协议与 UUID 测试、完成/恢复、延期、放行、旧快照兼容、失败保留状态、busy 防重复等新增覆盖）。
- `pwsh -NoProfile -File .\scripts\verify.ps1 -Task Build`: 退出码 0，debug APK 成功，用时 25.7 秒。输出保留 Gradle 8.14.2、AGP 8.11.1、Kotlin 2.2.20 未来升级提示及 Flutter `synthetic-package` 弃用提示。
- APK: `artifacts/releases/Jiii-M2a-U2-debug.apk`，175105037 字节，SHA256 `C44CEE863884A589DDB3E1059B9DBC958A3C16B22E1EC6A56EB0F3A64C2385EC`。不覆盖既有 M1/P1/P2 包；APK 为被忽略构建产物，不进 Git。
- `git diff --check` 与实现提交前 staged whitespace 检查通过。

## 未验证与接线

- Flutter tests 使用 fake channel/API；不证明原生 `applyFeedback`、幂等与持久化、ruleVersion 变更、到期恢复、service 抑制或 storage_error 的运行效果。
- 未运行 Android 模拟器或真实设备。没有将 fake 测试或 APK 构建称为产品运行验收。
- 需要主控集成 N2 原生实现后验证 MethodChannel 字段/错误码对应，并按冻结协议测试重复 operationId、参数冲突、旧版本、规则改回、延期到期/恢复、重启持久化、写盘失败及原 11 Kotlin 测试。
- 用户说明不改“服务停止后的短暂陈旧状态”边界；本次没有改变该行为。
- 无额外导航接线需求；U2 复用现有监督页面。
- 未运行设备；设备权限/服务状态未变。
- stoppedWriting=true
