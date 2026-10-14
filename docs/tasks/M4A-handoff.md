# M4A 交接卡

status: partial
worktree: C:/Users/mio/.codex/worktrees/2571/Jiii
HEAD（开始时）: afc7200a0da9c792b55044796e676925f23d28fe（`docs: scope existing page adapter metadata and preservation checks`）
implementationCommit: f5ef8c7（`feat: centralize shorts platform wiring metadata in ShortsPlatformRegistry`）
stoppedWriting: true

## 任务边界

M4A：把既有 feature 的包名 / 计时间隔 / URL marker 集中为 `ShortsPlatformRegistry`，防新增平台缺映射静默失效。不猜节点 ID、不宣称 B 站/微信/小红书支持。允许范围：`ShortsPlatformManager.kt`、`MindfulAccessibilityService.kt`、新 `ShortsPlatformRegistry.kt`、对应 `src/test/...`、本卡。

## 实际实现（f5ef8c7）

- 新增 `app/android/app/src/main/java/com/mindful/android/services/accessibility/ShortsPlatformRegistry.kt`
  - `internal object`，按 `PlatformFeatures` 枚举完整建表（7 项：INSTAGRAM_REELS / INSTAGRAM_EXPLORE / SNAPCHAT_SPOTLIGHT / SNAPCHAT_DISCOVER / FACEBOOK_REELS / REDDIT_SHORTS / YOUTUBE_SHORTS）。
  - 每项 `PlatformMetadata`：`packageName`（官方包）、`maxSessionGapMs`、`urlMarkers`（Reddit 为空列表）。
  - 类初始化时 `require` 校验：覆盖全部枚举、所有 `maxSessionGapMs > 0`；缺项立即 `IllegalArgumentException`，不再静默失效。
  - API：`packageFor(feature)` / `maxSessionGapForPackage(packageName)` / `matchesExistingUrl(feature, url)` / `allMetadata`（只读 `Map`）。
- `ShortsPlatformManager.kt`：删除 `maxAllowedDuration` 表与 6 个 `m*Urls` 列表及 `doesUrlContainsAnyElement`；计时与浏览器 URL 分支改走 registry。**节点/文本识别函数、优先级、`updateShortsScreenTime` 逻辑、`Throttler`/BACK/Toast、`.android.youtube` 归一化原样保留**。
- `MindfulAccessibilityService.kt`：`blockedFeatures → shortsPlatformPackages` 的 5 分支 `when` 替换为 registry 查询；YOUTUBE_SHORTS 分支仍走 `packageFor` 取官方包并保留非官方客户端 `Intent.ACTION_VIEW https://www.youtube.com` 查询 + 排除浏览器的旧行为。删除不再使用的 4 个 AppConstants import，REDDIT_PACKAGE 保留（`onAccessibilityEvent` 根节点判断仍在用）。
- 新增 `app/android/app/src/test/java/com/mindful/android/services/accessibility/ShortsPlatformRegistryTest.kt`：纯元数据 JUnit4 测试，覆盖完整映射、各时长与原常量一致、URL 正例/负例、Reddit 无 browser、未知包无 gap、`contains` 语义保留（含 crafted URL 反例）、返回 Map 只读。

## URL 匹配语义与已知风险

`matchesExistingUrl` 保留原有 `url.contains(marker)` 子串匹配，**不是域名/host 校验**。任务书明确保留此既有行为；registry 源码注释与测试 `containsSemanticsArePreservedEvenOnCraftedUrls` 如实记录了 crafted URL（如 `evil.example/?u=youtube.com/shorts/x`）会误命中的风险，不在本次顺手修。

## 实际验证

- **未通过任何构建/测试运行。** 本树无 `gradlew.bat`、`gradle-wrapper.jar`、`local.properties`（gitignore）；已按任务书授权从主控 `C:/Projects/Jiii/app/android/` 复制三份 ignored 文件（内容原样，未改全局）。
- `scripts/verify.ps1 -Task Dependencies`（`flutter pub get`）通过。
- `scripts/verify.ps1 -Task NativeTest`（`gradlew.bat :app:testDebugUnitTest`）：第一次运行 14:07 起，Gradle daemon 44988 空转 ~44 分钟无 `:app:build` 输出后 14:51 自行 `BUILD FAILED`（`compileFlutterBuildDebug` 因 `.dart_tool/package_config.json` 缺失失败）；补齐依赖后第二次运行 14:52 起，新 daemon 19292 空转至今（~57 分钟），`jstack` 显示 daemon main parking、无任何 `Daemon worker`/`Execution worker`/Kotlin 编译线程，`app/build` 目录从未创建 —— **Gradle 客户端与 daemon 之间空等心跳，无真实编译/测试错误**。15:48 左右按主控指令 Ctrl-C 取消我发起的会话 88997；未动其他 daemon / 全局锁。
- 两次构建均无 `testDebugUnitTest` 执行痕迹；测试与编译均未验证。

## 未验证项 / 遗留

- **所有 Kotlin 编译与全部单元测试（含新增 9 项 registry 测试与原 55 项既有测试）未在本树执行**。`internal` 可见性、`PlatformFeatures.entries`（Kotlin 1.9+ 语法，项目用 Kotlin 2.2.20 应支持）、`assertThrows` 等均未被编译器确认。
- `gradle-wrapper.jar` / `gradlew.bat` / `local.properties` 三份 ignored 文件留在本树（`git status` 不显示，不影响提交）。
- 主控接手建议：先 `gradlew.bat :app:compileDebugKotlin` 或直接 `testDebugUnitTest --offline` 在能连 daemon 的环境跑；若重现空等心跳需排查 Gradle/代理/锁，属环境问题非源码问题。

## 接线需求 / 主控注意

- 本次仅收敛既有注册信息；新增平台仍需在 registry 表 + 枚举 + `PlatformFeatures.fromName` + Dart 端字符串映射 + UI tile 同步补齐（registry `require` 只能挡 Kotlin 侧缺表，挡不住 Dart 侧字符串缺映射——M4-SCOUT 已记录的 `mapIndexedNotNull` 静默丢失风险仍在）。
- 未操作设备 / AVD / 外部 App / AI / 付费 / 推送 / 删树；未改枚举、持久化、Flutter、UI、Gradle、共享协议。

