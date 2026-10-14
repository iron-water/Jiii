# V5-PRE M4A 独立预验证交接卡

- task: V5-PRE（对 worker2571 的 M4A 交付 f5ef8c7/3c851be 做轻量编译 + JUnit 实测 + 差异审查；源码只读，不改 worker）
- status: completed — **结论：存在一处真实缺陷，测试 2/9 失败，需 worker 返工；不删测试换绿**
- 会话: `01a139a2-d6df-7a71-b933-4c74a4645014`（devin/swe-2 免费档）
- 验证对象: worktree `C:/Users/mio/.codex/worktrees/2571/Jiii`，实现 `f5ef8c7`，卡 `3c851be`
- 证据目录: `C:/Projects/Jiii/artifacts/V5-PRE/`（kotlinc.log / junit.log / method.txt / stub-src 反例 / classes）
- stoppedWriting=true

## 方法与工具链（无 Gradle、无 daemon、无设备）

用 Android Studio 自带 `plugins/Kotlin/kotlinc/lib/*.jar` 的 `K2JVMCompiler` + Gradle 缓存的 junit-4.13.2/hamcrest-core-1.3，JDK21。详见 `method.txt`。源码 4 文件（AppConstants.kt / PlatformFeatures.kt / ShortsPlatformRegistry.kt / ShortsPlatformRegistryTest.kt）均编译为 6 个 .class，**编译 0 错误 0 警告**。

## JUnit 实测结果：`Tests run: 9, Failures: 2`

| 测试 | 结果 | 分析 |
|---|---|---|
| metadataIsCompleteAndReadOnly | FAIL | `assertThrows(ClassCastException)` 未抛——`(all as MutableMap)[k]=v` **实际写入成功**，未抛异常 |
| unknownPackageHasNoSessionGap | FAIL | 上一测试把 `"tampered"` String 写进 `metadata.values`，本测试 `maxSessionGapForPackage` 里 `it.packageName` 读到 String 崩 `ClassCastException`。**同一缺陷的顺序耦合后果，非第二个 bug**（单独跑会通过，但 JUnitCore 默认顺序下两失败同时出现） |
| 其余 7 项（完整性/时长/URL 正负例/Reddit 无 browser/crafted URL 语义保留/官方包映射） | PASS | — |

## 根因（经独立最小反例确认，未改 worker 源码）

`allMetadata` 的 getter 直接 `get() = metadata` 返回内部 `mapOf(...)`。Kotlin `mapOf` 对 >0 元素返回的是 `LinkedHashMap`——**JVM 上是可变 Map**；cast `as MutableMap` 不抛，`put` 真实写入 registry 内部状态。

`stub-src/MutabilityProbe.kt`（`-Xfriend-paths` 注入 internal 访问，无设备）实测输出：

    tampered packageFor(REDDIT_SHORTS) = com.evil.tampered

即外部持有 `allMetadata` 后可直接改注册表 → 破坏 `packageFor`/`maxSessionGapForPackage`/`matchesExistingUrl` 全部查询，还能让 init 校验形同虚设。这是真实可变引用泄露，不是理论风险。

`urlMarkers` 经 `ListMutabilityProbe` 实测：`MutableList.add` 抛 `UnsupportedOperationException`（Kotlin 只读 list 的运行时实现安全），**仅 Map 泄露可写**。修复方向建议（不代改）：`Collections.unmodifiableMap(metadata)` 或每次 getter 返回 `metadata.toMap()`，并让测试断言 `UnsupportedOperationException` 而非 `ClassCastException`（`put` 在 unmodifiableMap 上抛 UOE）。

## 差异审查（afc7200 → f5ef8c7，仅 manager/service/registry/test 四文件）

- `ShortsPlatformManager`：`maxAllowedDuration` 表 + 6 个 URL 列表 + `doesUrlContainsAnyElement` 删除，替换为 `ShortsPlatformRegistry.maxSessionGapForPackage` / `matchesExistingUrl`。**节点/文本识别函数、`mFbNodeTexts`、优先级、`updateShortsScreenTime`、`Throttler`/BACK/Toast、`.android.youtube` 归一化全部原样**。时长值逐一比对与原常量一致（90/90/60/60/90/60/180s）。
- `MindfulAccessibilityService`：5 分支 when → `else -> packageFor(feature)`；**YOUTUBE_SHORTS 分支保留非官方客户端 `ACTION_VIEW youtube.com` intent 查询 + 浏览器排除**，官方包改走 `packageFor`。`REDDIT_PACKAGE` import 保留（`onAccessibilityEvent` 仍在用）。
- `contains` URL 语义原样保留（含 crafted URL 反例测试如实记录风险）。

## 未验证边界

- 原 55 项既有单元测试未跑（本次只编 registry 相关 4 文件；Gradle/daemon 空等问题未再触）。
- 真实 App/设备/YT 未运行；dart 侧 `mapIndexedNotNull` 静默丢失风险（M4-SCOUT 记录）仍在，registry 挡不住。
- stub-src 反例文件在 `artifacts/V5-PRE/` 内，不属产品源码。

## 结论

M4A 结构迁移方向与 diff 保持性合格，但 `allMetadata` 可变引用泄露是**会实际生效的缺陷**（含已验证反例），worker 自己的只读断言也失败。**返工给原 worker 会话**：修 `allMetadata` 返回真正只读视图 + 修对应断言类型，9/9 绿后再报。
