# M4A-R1 交接卡（返工）

status: completed
worktree: C:/Users/mio/.codex/worktrees/2571/Jiii
HEAD（返工开始时）: 3c851befcffdd9143d3cc0dec9c686a3852e2b18（`docs: M4A handoff`）
implementationCommit: df51c6b（`fix: make ShortsPlatformRegistry views truly unmodifiable`）
stoppedWriting: true

## 返工范围

按主控对账指令修 `allMetadata` 可变引用泄露：`mapOf(...)` 在 JVM 上是 `LinkedHashMap`，原 getter 直接 `get() = metadata`，外部 `as MutableMap` + `put` 可写穿 registry 内部状态（V5-PRE `MutabilityProbe` 实测 `packageFor(REDDIT_SHORTS)` 被改成 `com.evil.tampered`）。仅改 registry/tests 与本卡，未动 manager/service/协议/UI/依赖。

## 实际实现（df51c6b）

- `ShortsPlatformRegistry.kt`
  - 新增 `private val immutableMetadata = Collections.unmodifiableMap(metadata)`；`allMetadata` getter 返回该视图而非内部表。
  - 每项 `urlMarkers` 再包 `Collections.unmodifiableList(...)`（含 Reddit 的空列表）——堵住 `MutableList.set(index)` / `add` / `removeAt` / `clear` 四条写路径；`listOf().add` 抛 UOE 不证明 `set` 不可写。
  - 所有元数据值与原常量一致（包名/时长/URL marker 未变）。
- `ShortsPlatformRegistryTest.kt`
  - `metadataIsCompleteAndReadOnly`：`assertThrows(UnsupportedOperationException)` on `put` 与 `clear`，并断言 `packageFor(REDDIT_SHORTS)` 仍为 `com.reddit.frontpage`（独立确认内部状态未被写穿）。
  - 新增 `urlMarkersAreDeeplyUnmodifiable`：对每个 feature 的 `urlMarkers` 断言 `add`/`clear` 抛 UOE，非空时再断言 `set(0)`/`removeAt(0)` 抛 UOE；并比对 markers 仍为原值。

## 实际验证（无 Gradle/daemon/设备；复用 V5-PRE 工具链）

- K2JVMCompiler（Android Studio bundled，`plugins/Kotlin/kotlinc/lib/*`）+ JDK21 + Gradle 缓存 junit-4.13.2 / hamcrest-1.3 / kotlin-stdlib-2.2.20。
- 编译 4 源文件（AppConstants / PlatformFeatures / ShortsPlatformRegistry / ShortsPlatformRegistryTest）→ 0 错误 0 警告。
- `JUnitCore ShortsPlatformRegistryTest` → **10 tests, 0 failures**（原 9 项修复后全绿 + 新增 1 项深度不可变测试）。证据 `artifacts/M4A-R1/junit.log`。
- 独立反例 `artifacts/M4A-R1/stub-src/MutabilityProbeR1.kt`（`-Xfriend-paths` 注入 internal）：`put threw java.lang.UnsupportedOperationException`，`packageFor(REDDIT_SHORTS) = com.reddit.frontpage` —— 写不穿、内部状态未变。

## 未验证边界

- 原 55 项既有单元测试未在本会话执行（主控已另派免费验证做完整集成回归）；本次只验证了 registry 相关 4 文件与新增/修复断言。
- 真实 App/设备/YT 未运行；未触 Gradle daemon/全局锁/设备。
- `artifacts/M4A-R1/` 为 gitignore 证据目录（junit.log / stub-src / classes），不进提交。

## 遗留

- Dart 侧 `mapIndexedNotNull` 静默丢失风险仍在（registry 只挡 Kotlin 侧），已在 M4A 卡记录。

