# V6-R1 M4B 限定复验交接卡

- task: V6-R1（M4B-R1 点段收窄修复后限定复验 + 全量原生回归 + 新包构建）
- status: completed — **72/72 native 测试 0 失败，debug APK 构建成功；V6 上报的 `..`/`%2e` 边界已实测关闭**
- 工作树: `C:/Projects/Jiii`（root，源码只读，仅写 `artifacts/V6-R1/`、`artifacts/releases/Jiii-M4b-R1-debug.apk`、本卡；未提交）
- 验证 HEAD: `8deca8038d3e12fdad8ed06d2546dd5c4ef66aab`（集成 M4B-R1 后 root HEAD，实现 `d30346e`）
- 会话: `01a139a2-d6df-7a71-b933-4c74a4645014`（devin/swe-2 免费档）
- stoppedWriting=true

## 独立核差异（root 8deca80 实测 d30346e）

- `matchesExistingUrl` 在 prefix 比对前逐段 `path.split('/')` 扫 `isDotSegment`；true 则整 URL false。
- `isDotSegment`：`lowercase()` 后 `Regex("%2e")` **仅一次替换**为 `.`，判精确 `.`/`..`；长度>6 早退。不递归解码、不泛化其他转义、不改 host/prefix/签名/manager。
- 测试新增 `dotSegmentsLiteralOrEncodedAreRejected`（8 断言），原 16 项零削减。

## 轻量 K2 预检 + 边界复测（`artifacts/V6-R1/`）

- K2JVMCompiler 编译 4 源文件 0 错 0 警；`JUnitCore ShortsPlatformRegistryTest`：**17 tests, 0 failures**（`junit-registry17.log`）。
- `UriEdgeProbeR1`（`-Xfriend-paths`，`uri-edge-r1.log`）：

| URL | R1 前 | R1 后 |
|---|---|---|
| `/shorts/../watch` | true | **false** |
| `/shorts/%2e%2e/watch` | true | **false** |
| `/shorts/%2E./watch` | true | **false** |
| `/shorts/x/../watch` | true | **false**（保守拒，任务书要求） |
| `/shorts/./x` | true | **false** |
| `/shorts/%252e%252e/watch`（双重编码） | — | true（非点段，不过度拦截） |
| `/shorts//watch`（空段） | true | **true**（任务书明确不变） |
| `/shorts/x`、普通 `watch` 负例 | — | 正常 true / false |

未扩大探测面，仅复测 V6 上报的精确点段集合。

## Gradle 全量原生回归（低资源 init）

- `gradlew.bat :app:testDebugUnitTest`：`BUILD SUCCESSFUL in 1m 9s`（`gradletest.log`）。
- `test-results-summary.txt`：7 套件 **72 tests / 0 fail / 0 err / 0 skip** = 55 原有 + ShortsPlatformRegistryTest **17**。

## 整包构建

- `flutter build apk --debug --no-pub`：19.8s（`build.log`）。
- 产物：`artifacts/releases/Jiii-M4b-R1-debug.apk`，size=202,318,245 B，SHA256=`ABD2C7EB689C24E91456C87E1D3A159A51D05FA1EFF715BEA23B02E5DDF92A79`（`artifacts/releases/SHA256-M4b-R1.txt`）。
- 构建输入 HEAD=`8deca80`；原 `Jiii-M4b-debug.apk` 保留未动。

## 未验证边界

- 未跑 Flutter/Dart 分析/测试（仅 Kotlin 变化）；未触设备/AVD/harness/安装/卸载/数据/真实 AI/全局锁/无关进程。
- APK 真实安装与浏览器 UI 屏蔽行为未验收；输入级 matcher 修复不等于真实浏览器已复现。
- 未提交 git；`?? adbkey` 既有未跟踪文件未触碰。
