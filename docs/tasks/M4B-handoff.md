# M4B 交接卡（浏览器页面误拦修复）

status: completed
worktree: C:/Users/mio/.codex/worktrees/2761/Jiii
HEAD（开始时）: ae831f2cf96875c2cc016867bbcbc8a6ef320fa8（`docs: accept registry regression and scope browser false-positive fix`）
implementationCommit: 14ae494（`fix: replace contains URL matching with host+path check in ShortsPlatformRegistry`）
stoppedWriting: true

## 任务边界

按 `docs/tasks/M4B.md`：修复 registry `contains(marker)` 导致无关网站
query/fragment 含目标 URL 即误拦的缺陷（V5-PRE crafted URL 反例）。
显式授权改变 contains 语义；仅允许改 `ShortsPlatformRegistry.kt`、
`ShortsPlatformRegistryTest.kt` 与本卡。不改节点识别 / 计时 / Back /
权限 / 其他 App / 枚举 / UI / 持久化 / Gradle / 协议。

## 实际实现（14ae494）

- `ShortsPlatformRegistry.kt`
  - `matchesExistingUrl` 改为真正的 host + path 匹配，纯 `java.net.URI`
    解析，无 Android 依赖。
  - 预处理：无 `scheme:` 前缀时按浏览器地址栏习惯补 `https://`；
    有 scheme 则必须是 `http`/`https`，否则拒绝（`javascript:`、
    `data:`、`intent:`、`ftp:` 全部不命中）。
  - 拒绝 `userInfo` 非空、`host` 为空、`URISyntaxException` 的输入。
  - host 大小写不敏感（`lowercase()`）；允许集合 = 现有 markers 中各
    host ∪ 最短 host 及其 `www.`/`m.` 变体（Snapchat `web.` 已在 markers
    内，不额外扩）。任意其他子域 / 后缀 / 前缀均拒绝。
  - 路径用 `uri.rawPath`（不解码，编码斜线/段不能伪造匹配），按段边界
    前缀比对 marker 的 `/path/`；另允许去掉尾斜线的段根
    （`/shorts` 命中 `/shorts/` 前缀规则），query/fragment 不参与。
  - `allMetadata`/`urlMarkers` 的强不可变视图、`require` 完整性校验、
    包名/时长全部保持 M4A-R1 原样。
- `ShortsPlatformRegistryTest.kt`
  - 删除旧 `containsSemanticsArePreservedEvenOnCraftedUrls`，改为
    `craftedUrlWithTargetInQueryNoLongerMatches`（同一 crafted URL 断言
    false，注释指向被删除测试作红证据记录）。
  - 新增 6 组负例/正例：foreign host 后缀/前缀/任意子域、user@host、
    query/fragment 嵌入目标 URL、javascript/data/intent/ftp、无 host、
    空串、相似路径前缀、编码斜线/段、http/https/无 scheme、www/m/web、
    host 大小写、真实目标带 query 仍命中、普通 watch/搜索/主页不命中。
  - 原有完整性/时长/官方包/Reddit 无 browser/不可变 map/深度不可变
    list 测试全部保留未削减（16 项中 10 项为既有用例）。

## 红证据（修复前，HEAD=ae831f2）

`artifacts/M4B/old-src/`（`git show HEAD:` 导出）+ `old-classes` +
`old-junit.log`：旧实现编译 0 错误，JUnit **10 tests OK**，其中
`containsSemanticsArePreservedEvenOnCraftedUrls` 断言
`evil.example/?u=youtube.com/shorts/x` 命中 **true** —— 误拦实测成立。

## 实际验证（无 Gradle/daemon/设备）

工具链与 V5-PRE 相同：Android Studio bundled `K2JVMCompiler` +
JDK21 + Gradle 缓存 junit-4.13.2 / hamcrest-1.3 / kotlin-stdlib-2.2.20。

- 编译 4 源文件（AppConstants / PlatformFeatures /
  ShortsPlatformRegistry / ShortsPlatformRegistryTest）→
  `artifacts/M4B/kotlinc.log` 空，**0 错误 0 警告**。
- `JUnitCore ShortsPlatformRegistryTest` →
  `artifacts/M4B/junit.log`：**16 tests, 0 failures**。

## 行为改变点（明示）

- `evil.example/?u=youtube.com/shorts/x`、host 后缀/前缀形似、
  `user@host`、query/fragment 内嵌目标 URL、非 http(s) scheme、
  无 host、相似路径前缀、编码段伪造：由命中（或不确定）→ 明确不命中。
- 真实目标 URL（含 query/fragment）、段根无尾斜线、host 大小写混用、
  http/https/浏览器省略 scheme、官方 base/www/m/web 变体：仍命中。
- `matchesExistingUrl(feature, url)` 签名不变；manager/service 未改。

## 未验证边界

- 原 55 项既有单元测试未执行；Gradle daemon / 完整 testDebugUnitTest /
  APK 构建 / 设备 / AVD / 真实 App 均未触（按任务书留给主控免费整合
  验证）。
- `artifacts/M4B/` 为 gitignore 证据目录（old-src/old-classes/
  old-*.log/classes/classes2/kotlinc.log/junit.log），不进提交；
  `stub-src/` 为空预留未用。

## 接线需求 / 主控注意

- 主控后续免费验证：建议 `gradlew.bat :app:testDebugUnitTest`（能连
  daemon 时）或直接复用本卡 K2/JUnit 工具链做完整回归；此前
  Gradle 空等心跳属环境问题，未在本树复现。
- 本修复只收窄浏览器 URL 误拦；新增国产页适配仍无证据（M4-SCOUT），
  未猜任何新节点/feature 路径。
