# V6-INTEGRATION M4B 整合验证交接卡

- task: V6-INTEGRATION（M4B host+path matcher 集成后独立复核 + 全量原生回归 + 整包构建）
- status: completed — **71/71 native 测试 0 失败 0 错误，debug APK 构建成功；发现 1 条 URI 归一化边界如实上报**
- 工作树: `C:/Projects/Jiii`（root，源码只读，仅写 `artifacts/V6/`、`artifacts/releases/Jiii-M4b-debug.apk`、本卡；未提交）
- 验证 HEAD: `fbac9d124f1cd10ea089b5570d8a564bab2dd7d3`（集成 M4B 后 root HEAD）
- 会话: `01a139a2-d6df-7a71-b933-4c74a4645014`（devin/swe-2 免费档）
- stoppedWriting=true

## 独立审查（root fbac9d1 实测 `matchesExistingUrl`）

- `java.net.URI` 解析；无 scheme 补 `https://`；scheme 仅 http/https；拒 userInfo/空 host/URISyntaxException。
- host lowercase 后 `in allowedHosts`；path 用 **`rawPath`（不解码）** 按段边界 `startsWith(prefix)`，另允许段根去尾斜线；query/fragment 不参与。
- `allowedHosts` = marker hosts ∪ 最短 host 及其 `www.`/`m.`；Snapchat `web.` 已在 markers。Reddit allowedHosts 为空直接 false。

## URI 边界只读探测（`artifacts/V6/stub-src/UriEdgeProbe.kt`，`-Xfriend-paths`，K2 编译实测）

| URL | 结果 | 备注 |
|---|---|---|
| `youtube.com/shorts/../watch?v=x` | **true** | rawPath 字面以 `/shorts/` 开头即命中 |
| `youtube.com/shorts/%2e%2e/watch?v=x` | **true** | rawPath 不解码，`%2e%2e` 字面仍在 `/shorts/` 前缀下 |
| `youtube.com/shorts//watch?v=x` | true | 双斜线同样字面命中 |
| `youtube.com/shorts/x/../watch` | true | 前段在 `/shorts/` 下即命中 |
| `youtube.com/watch?v=youtube.com/shorts/x` | false | query 不参与，正常 |
| `//shorts/x`（path 以 `//` 起） | false | 不在 `/shorts/` 段边界 |
| `youtube.com/shorts`（无尾斜线） | true | 段根放行 |
| `WWW.YOUTUBE.COM/shorts/x`、`m.`、bare、`www.`、无 scheme | true | host 集合/大小写正常 |

### 判定（区分 URI 归一化 vs 浏览器最终显示，不先当假设）

`..`/`%2e%2e`/`//` 命中的是**URI 字面前缀匹配**这一层；`java.net.URI` 的 `rawPath` 不做 `..` 归一化也不解码，所以这些 URL 的原始路径确实落在 `/shorts/` 前缀下。但**浏览器最终渲染会把 `/shorts/../watch` 归一化为 `/watch`**（普通 watch 页），任务书明确"非目标普通 watch/搜索/主页不命中"。按"浏览器最终显示"口径这是一条**会被实际误拦的真实边界**：用户访问 `/shorts/../watch?v=x` 这类畸形 URL 时页面是普通 watch 却仍被拦截。命中面较窄（必须真的发出这种畸形路径），但非纯理论。

按任务授权"具体违反普通 watch 不命中则先报告，不改产品"——**此处先报告，未改任何源码**。修复方向（若主控要修）：在 `rawPath` 上前缀比较前做 RFC-3986 `..`/`%2e%2e` 归一化，或要求 path 段中不含 `..`/`.`/编码点号。

## Gradle 全量原生回归（低资源 init，gradle.properties 已有 Xmx1536m/workers=2/in-process）

- `gradlew.bat :app:testDebugUnitTest`：`BUILD SUCCESSFUL in 1m 11s`（`artifacts/V6/gradletest.log`）。
- `test-results/testDebugUnitTest/TEST-*.xml` 汇总（`test-results-summary.txt`）：7 套件 **71 tests / 0 fail / 0 err / 0 skip** = 55 原有 + ShortsPlatformRegistryTest **16**。

## 整包构建

- `flutter build apk --debug --no-pub`：24.0s，`√ Built app-debug.apk`（`artifacts/V6/build.log`）。
- 产物：`artifacts/releases/Jiii-M4b-debug.apk`，size=202,318,245 B，SHA256=`1C5313B8611A855A1C27A3F997FEF36A4CE3A83952BA549789DA3989FFF217E3`（`artifacts/releases/SHA256-M4b.txt`）。
- 构建输入 HEAD=`fbac9d1`。

## 未验证边界

- 未跑 Flutter/Dart 分析/测试（任务书：仅 native 变化）；未触设备/AVD/真实 AI/harness；未验证 APK 真实安装/页面屏蔽行为——真实 APP 版本兼容仍未验收。
- `compileDebugKotlin`/`compileDebugUnitTestKotlin` 有上游既有 deprecation/Java-mismatch warnings，非本次新增。
- 未提交 git；`?? adbkey` 既有未跟踪文件未触碰。
