# V5-INTEGRATION M4A 整合验证交接卡

- task: V5-INTEGRATION（root 集成后全量原生回归 + 整包构建）
- status: completed — **65/65 native 测试 0 失败 0 错误，debug APK 构建成功**
- 工作树: `C:/Projects/Jiii`（root，源码只读，仅写 `artifacts/V5/`、`artifacts/releases/Jiii-M4a-debug.apk`、本卡；未提交）
- 验证 HEAD: `4923e236fb2e0d8c5699a9e336ac46046b387894`（集成后 root HEAD，docs 提交）
- 会话: `01a139a2-d6df-7a71-b933-4c74a4645014`（devin/swe-2 免费档）
- stoppedWriting=true

## 修复核验（root 4923e23 实测源码）

- `ShortsPlatformRegistry.kt`：`allMetadata` getter 返回 `Collections.unmodifiableMap(metadata)` 包装的 `immutableMetadata`；7 项 `urlMarkers` 全部 `Collections.unmodifiableList(...)`（Reddit 为 `unmodifiableList(emptyList())`）。
- 测试断言改为 `UnsupportedOperationException`（put/clear/add/set/removeAt），并断言内部状态不变。

## 轻量 K2 预检（证据 `artifacts/V5/`）

- `kotlinc`（Android Studio bundled K2JVMCompiler）编译 4 文件：0 错 0 警 → `classes/`。
- `JUnitCore ShortsPlatformRegistryTest`：**10 tests, 0 failures**（`junit-registry.log`）——确认 root 树里的修复版本本身绿。

## Gradle 全量原生回归（低资源 init，gradle.properties 已含 Xmx1536m/workers=2/in-process）

- 命令：`gradlew.bat :app:testDebugUnitTest`（env JAVA_HOME=JDK21、Android SDK、CI=true），`artifacts/V5/gradletest.log`。
- 结果：`BUILD SUCCESSFUL in 2m 26s`，143 tasks（15 executed / 128 up-to-date）。无空等 daemon 现象（与 2571 树两次空转不同——本树直接跑通）。
- `test-results/testDebugUnitTest/TEST-*.xml` 汇总（`test-results-summary.txt`）：

| 套件 | tests | fail | err | skip |
|---|---|---|---|---|
| ShortsPlatformRegistryTest | 10 | 0 | 0 | 0 |
| SupervisionDraftTest | 17 | 0 | 0 | 0 |
| SupervisionFeedbackRequestTest | 4 | 0 | 0 | 0 |
| SupervisionFeedbackTest | 4 | 0 | 0 | 0 |
| SupervisionObservationTest | 11 | 0 | 0 | 0 |
| SupervisionRulesTest | 11 | 0 | 0 | 0 |
| SupervisionStorePersistenceTest | 8 | 0 | 0 | 0 |
| **合计** | **65** | **0** | **0** | **0** |

即 55 原有 + 10 registry，与预期 65 一致。

## 整包构建

- 命令：`flutter build apk --debug --no-pub`（`artifacts/V5/build.log`），34.9s，`√ Built app-debug.apk`。
- 产物改名：`artifacts/releases/Jiii-M4a-debug.apk`，size=202,318,245 B，SHA256=`07CE91BFE57065B37541AAE9AAE919DC4E4FDFE15538E88AE3C99FACFE8CE98E`（`artifacts/releases/SHA256-M4a.txt`）。
- 构建输入 HEAD=`4923e23`。

## 未验证边界

- 未跑 Flutter/Dart 侧分析或测试（按任务书：仅 native Kotlin 变化）。
- 未触设备/AVD/真实 AI/测试 harness；未验证 APK 安装/运行、页面屏蔽真实行为——本次仅编译+单测回归，不冒称 APP 运行验收。
- `compileDebugKotlin` 与 `compileDebugUnitTestKotlin` 有既有 deprecation/Java-mismatch warnings（FgMethodCallHandler/SafeServiceConnection/SupervisionDraftTest 等），均为上游既有告警，非本次新增。
- 未提交任何 git 变更；`?? adbkey` 为既有未跟踪文件，未触碰。
