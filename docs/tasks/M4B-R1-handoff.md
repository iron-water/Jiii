# M4B-R1 交接卡（点段返工）

status: completed
worktree: C:/Users/mio/.codex/worktrees/2761/Jiii
HEAD（返工开始时）: 8434a4f2a9a55be4300c84aacdf0b97e362c6347（`docs: M4B handoff`）
implementationCommit: fe13c6f（`fix: reject dot-segment paths in shorts URL matcher`）
stoppedWriting: true

## 返工范围

主控 V6 复验发现 M4B 输入级 matcher 误判：`/shorts/../watch` 与
`/shorts/%2e%2e/watch` 仍 true（URI.normalize 语义把它们带出 shorts）。
本卡按返工任务书**仅收窄点段**：rawPath 中任何段精确是 `.`/`..` 或
其单次 `%2e` 大小写/混合编码 → 一律拒绝；不递归解码、不泛化其它 `%`
转义、不改 host/prefix 规则、不改 `matchesExistingUrl` 签名、不改
manager/其他产品/节点/路径。

## 红证据（修复前，HEAD=8434a4f）

`artifacts/M4B/pre-r1-src/`（`git show HEAD:` 导出 4 文件）+
`pre-r1-classes/` + `pre-r1-probe.log`：独立 `DotSegmentProbe` 直接调
`matchesExistingUrl`（`-Xfriend-paths`）实测——

    https://youtube.com/shorts/../watch?v=x      => true
    https://youtube.com/shorts/%2e%2e/watch?v=x  => true
    https://youtube.com/shorts/%2E./watch?v=x    => true
    https://youtube.com/shorts/x/../watch?v=x    => true
    https://youtube.com/shorts/./x               => true

5/5 点段 URL 全 true，误判实测成立。

## 实际实现（fe13c6f）

- `ShortsPlatformRegistry.kt`
  - `matchesExistingUrl` 在 prefix 比对前逐段扫描 `uri.rawPath`：
    `isDotSegment(segment)` 为 true 即整个 URL 返回 false。
  - `isDotSegment`：`segment.lowercase()` 后用 `Regex("%2e")` 做
    **仅一次、仅 %2e** 的替换为 `.`，再判断是否精确等于 `.` 或 `..`。
    长度 >6 早退。`%252e`（解一次是 literal "%2e" 字符串）不匹配 `%2e`
    连续子串 → 不算点段；其它 `%` 转义不展开。
  - host 集合、prefix 匹配、段根无尾斜线、userinfo/scheme/host 拒绝、
    `allMetadata`/`urlMarkers` 强不可变全部保持 M4B 原样。
- `ShortsPlatformRegistryTest.kt`
  - 新增 `dotSegmentsLiteralOrEncodedAreRejected`（8 断言）：
    literal `..` / `%2e%2e` / `%2E.` 混合 / `.%2e` / 深层
    `x/../watch`（保守拒，即使会 normalize 回 shorts）/ `./x` / 
    `%252e` 双重编码负例（非点段，按普通段处理：非 shorts 路径 false、
    shorts 路径内 true 证明不过度拦截）。
  - 原 16 项测试零削减。

## 实际验证（同 M4B 工具链，无 Gradle/daemon/设备）

- 编译 4 源文件 → `artifacts/M4B/r1-kotlinc.log` 空，**0 错误 0 警告**。
- `JUnitCore ShortsPlatformRegistryTest` → `artifacts/M4B/r1-junit.log`：
  **17 tests, 0 failures**。

## 行为改变点

- 任何 `rawPath` 段为 `.`/`..`/`%2e` 单次编码变体（大小写/混合）→ false。
- `/shorts/x/../watch` 按任务书保守拒（尽管 normalize 仍在 shorts 内），
  不误写成普通 watch。
- `/shorts//watch`（空段）**不改**：不等于越界 watch，仍按原 prefix 逻辑
  命中；任务书明确只记录不扩大修复。
- `%252e` 双重编码段不是点段，按普通段处理（不递归解码）。

## 未验证边界

- 原 55 项既有单元测试 + 主控 V6 的 71 全量未在本会话执行；Gradle /
  APK / 设备 / AVD / 真实浏览器 UI 未触。输入级 matcher 修复不代表
  真实浏览器 UI 已复现。
- `artifacts/M4B/pre-r1-*` 与 `r1-*` 为 gitignore 证据目录，不进提交。

## 接线需求

- 主控免费 V6 复验：跑完整 71 项 + APK，确认无其他输入级绕过。
