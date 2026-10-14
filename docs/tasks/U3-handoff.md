# U3 M2b 观察时间线 UI 交接

- task: U3
- 状态: completed（界面模块实现与本地验证完成；尚未与并行 N3 原生模块集成）
- worktree: `C:\Users\mio\.codex\worktrees\m2b-timeline-ui\Jiii`
- 输入 HEAD: `1190aa2901e8df44f915799072d736fd1702ab62`
- implementationCommit: `f210a37d1c751cf4d74657592565b0604f36c575`
- 实现交付 HEAD: `f210a37d1c751cf4d74657592565b0604f36c575`。交接卡作为后续独立文档提交；主控回传中提供包含交接卡的最终 HEAD。
- 产品实现只改任务允许范围：`app/lib/features/supervision/**`、`app/test/features/supervision/**`。没有新增依赖、没有修改共享协议、导航、全局 provider 或原生代码。

## 实现

- 新增 `SupervisionObservation` 模型（id、sessionId、atMs、elapsedMs、kind、可选 packageName、reason）；`SupervisionSnapshot.observations` 为可选字段，缺失时解析为空列表，兼容现有原生响应。
- 监督页新增“观察时间线”区块，按时间展示原生 observations：中文 kind 映射（serviceStarted/serviceStopped/foreground/unknown/screenOff 等）与 reason 枚举中文映射，包名存在时一并展示。
- 区块附说明卡，说明约 5 秒抽样、不记录应用使用时长、服务中断时记录可能缺失；无数据时显示明确空态文案。
- 保留 U2/M2a 全部反馈功能、读写代次 `_invalidateReads()` 与 busy 保护；本任务未改动反馈路径。

## 实际验证

- `flutter pub get --offline`: 退出码 0，复用本机缓存；未修改 pubspec/lock。
- `pwsh -NoProfile -File .\scripts\verify.ps1 -Task Analyze`: 退出码 0，监督 lib/test scoped analyze 无问题。
- `pwsh -NoProfile -File .\scripts\verify.ps1 -Task Test`: 退出码 0，18 项全部通过（U2 的 15 项 + observations API 解析、时间线中文展示、空态新增覆盖）。
- `pwsh -NoProfile -File .\scripts\verify.ps1 -Task Build`: 退出码 0，debug APK 成功，`assembleDebug` 用时约 317 秒。
- APK: `artifacts/releases/Jiii-M2b-U3-debug.apk`，175132225 字节，SHA256 `78E6D090B99697E6E8F14A08B19B903D911B2DB99DF223467AA6FB0A607F081B`。不覆盖既有 M1/P1/P2/M2a 包；APK 为被忽略构建产物，不进 Git。
- `git diff --check` 与实现提交前 whitespace 检查通过（4 个文件，+535/-285）。

## 未验证与接线

- Flutter tests 使用 fake channel/API；不证明原生 observations 采集、5 秒抽样、去重、sessionId 关联、持久化或服务中断后记录缺失的实际行为。
- 未运行 Android 模拟器或真实设备。没有将 fake 测试或 APK 构建称为产品运行验收。
- 需要主控集成 N3 原生实现后验证 observations 字段/枚举取值对应，并按冻结协议测试抽样间隙、前后台事件、screenOff、会话边界、重启持久化及去重。
- 构建期间收到主控协调消息（N3 侧 JVM malloc 资源紧张），核实本会话 Gradle/Java 进程正常运行后按指示等待，构建已正常完成，无遗留进程问题。
- 无额外导航接线需求；U3 复用现有监督页面。
- 未运行设备；设备权限/服务状态未变。
- stoppedWriting=true
