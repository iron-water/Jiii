# OpenMinis 执行沙箱 / 权限模型研究（S2）

研究对象：OpenMinis 官方仓库 `https://github.com/OpenMinis/OpenMinis`，固定 commit
`b4c0661d5631ebab4d1a2e6f3fd4c805d4030a6c`（main 分支 HEAD，merge PR #408 / v1.14，
2026-09-29）。本地证据缓存：`artifacts/S2-OPENMINIS-RESEARCH/openminis`（gitignored，
不进入交付）。全部结论只读自源码与仓库文档，无设备/模型试跑。

## 0. 定位先纠偏

- OpenMinis 是 **GPL-3.0**（`LICENSE` 首行即 GPLv3 全文）。Jiii 当前 `app/LICENSE`
  为 GPLv2 标准全文——但该文件本身只是许可证文本，其尾部 "How to Apply" 是 FSF 的
  **建议性模板**而非 Mindful 的授权声明。Mindful 源文件头实际声明为
  "This source code is licensed under the GPL-2.0 license license found in the
  LICENSE file"（`app/lib/main.dart`、`app/android/.../MainActivity.kt` 等），
  **未明示 "-or-later"**。GPLv2-only 与 GPLv2-or-later 对 GPLv3 的条件不同
  （GNU 官方：<https://www.gnu.org/licenses/gpl-faq.html#AllCompatibility>——
  GPLv2-only 与 GPLv3 不兼容，但 GPLv2-or-later 因含 "or any later version" 可
  随 GPLv3）。**当前 Jiii 授权范围未核实是否含 or-later**；本研究不复制其产品
  代码、不判断"可不可抄"、不自行换许可证，只提取架构事实，条件兼容性按 GNU
  原文处理。是否引入 GPLv3 组件是用户决定项。
- OpenMinis 的"沙箱"是**兼容运行环境**（PRoot = ptrace + seccomp 的用户态系统调用
  翻译 + 绑定挂载），**不是安全隔离边界**：guest 与 app 同 UID，`-b /dev /proc /sys`
  直通，rootfs 位于 app 私有目录、host 可自由读写，native_offload 是有意的
  execve 逃逸通道。把它当 security boundary 引用是误读。

## 1. rootfs 与 PRoot 二进制：来源 / 校验 / ABI

| 项 | 事实 | 来源 |
|---|---|---|
| rootfs 内容 | Alpine Linux **3.21.3 aarch64 minirootfs**，`https://dl-cdn.alpinelinux.org/alpine/v3.21/releases/aarch64/alpine-minirootfs-3.21.3-aarch64.tar.gz` | `scripts/prepare_android_sandbox.sh` |
| 分发方式 | **打包进 APK assets**（`src/android/app/src/main/assets/alpine-minirootfs.tar.gz`，.gitignore L118-120），**运行时无网络下载**；`RootfsManager.kt` 注释原文 "Neither platform actually downloads the rootfs from the network today — it ships bundled as an asset" | `RootfsManager.kt`、`scripts/prepare_android_sandbox.sh` |
| 完整性校验 | **无**。下载脚本只 `curl -fSL` 不落 hash；安装侧 `installIfNeeded()` 手写 POSIX tar 解包到 `filesDir/alpine-rootfs`，只校验存在性 + `.arch` 标记文件内容 == `aarch64`，**无 sha256/签名**。loader 二进制反有 sha256 pin（`44ef39c1…` / `25f6bd90…`，`deps/build_proot.sh` L367-386），对照之下 rootfs 的缺校验是显式缺口 | 同上 |
| ABI | 仅 **arm64-v8a / aarch64**（jniLibs 只有 arm64-v8a，`ANDROID_ABI="arm64-v8a"`、`ANDROID_API=26`）。ARM32/x86 无支持 | `deps/build_proot.sh`、`jniLibs/` |
| PRoot 二进制 | `nativeLibraryDir/libproot.so`（APK `lib/arm64-v8a/libproot.so` 自动解压，可执行）。来源 = `deps/proot`（OpenMinis/proot fork，GPL-2.0）自编译 + `deps/talloc`（LGPL-3.0-or-later）静态链接。另 vendored Termux proot 5.1.107-70 的两个 loader（`libproot-loader.so` / `libproot-loader32.so`，GPL-2.0，sha256-pinned，源码对应 termux/proot@4dba3afb） | `RootfsManager.kt`、`deps/build_proot.sh`、`THIRD_PARTY_LICENSES.md` |
| 为何 loader 走 jniLibs | Android 10+ W^X：`app_data_file` 标签的临时目录不可 exec，唯一可执行位置是 nativeLibraryDir；loader 以 `.so` 后缀装进去（实为可执行文件非共享库） | `deps/build_proot.sh` 头注 |
| default_mount overlay | 每次 boot 把 `assets/default_mount/` 全量覆写进 rootfs（`applyDefaultMountOverlay()`），bin/sbin 路径补 exec bit；`usr/local/lib/minis-mcp-cli/` 子树锁成 0555/0444 防 guest 篡改 | `RootfsManager.kt` |

## 2. 执行模型：取消、超时、输出限制

- **当前默认策略 = FRESH_PROCESS**：`ShellExecutionStrategy.DEFAULT = FRESH_PROCESS`，
  每条命令一个 `proot … /bin/sh -c` 进程，`Process.waitFor()` 直接拿退出码。
  这一改动是"结构性修复"而非偏好——注释记录了 in-band `__MINIS_DONE__` marker 的
  三次失败史（split-marker 挂死、hold-back 吞掉全部短输出、超时命令字节串扰到
  下一条 = Issue #358）。WARM_SHELL 池化路径保留一个 release 周期作回滚。
  Pixel 6 实测 `sh -c "echo hi"` = 4.2ms，相对 65–90ms 工具调用开销 <6%。
- **取消**：`FreshProcessShell.stop()` → `killCommand()` 杀**命令进程组**
  （`ForegroundCommandGroup.wrapForFreshProcess` 让命令做 group leader），不是杀
  proot——proot 可能还在 trace 之前命令 detach 的 daemon。Stop 返回 exit 130 +
  `[Cancelled]`；超时返回 124 + `[Command timed out after Ns]`。区分开很关键：
  124 会被 agent loop 当成"超预算可重试"，130 不会。
- **超时分级**：`ShellTimeoutPolicy` 按命令前缀分级（quick 60s / network 180s /
  install 600s / build 1200s / long-running 1800s / default 600s），但注释明确
  "**Not wired yet**"——发布的是策略表，调用点尚未接入，实际只有统一 600s 默认。
- **输出限制**：`TerminalSanitizer.sanitize` 先 400k 字符预裁、去 ANSI/CR fold、
  再 `truncateIfNeeded` 硬截到 **50_000 字符**。debug 构建 stderr 分管由
  `StderrDrain` 兜底（64KB pipe 满挂死的历史 bug），release 合并流。
- **并发闸门**：`GlobalShellThrottle`，全 app 进程预算 `PROCESS_BUDGET = 16`，
  队列等位最长 `MAX_QUEUE_WAIT_MS = 600s`，排队时间不吃命令自身 timeout；
  spawn 失败（`exit=-1 && SPAWN_FAILED_PREFIX`）才可自动重排。排队命中时给模型
  发 `<system-reminder>` queueNote。
- **seccomp 自愈**：`SeccompFallbackPolicy`——仅当"致命信号(132/135/139/159) ∧
  存活 <1500ms ∧ 零输出"时以 `PROOT_NO_SECCOMP=1` 重试**恰好一次**（GH#186）。
  SIGKILL/SIGTERM/SIGABRT 明确排除，避免重跑有副作用的命令。
- **PersistentShell**（池化暖路径）：每 sessionId 可多 shell，per-shell mutex，
  `MINIS_CHAT_SESSION_ID` env 传给 offload 作权限作用域。

## 3. 主机文件 / 网络边界

- **挂载面**：`/var/minis/` 分两层。全局子目录 `memory/skills/shared/mcp-servers`
  → `filesDir/minis-global/*`；会话私有 `workspace/attachments/offloads/browser`
  → `filesDir/minis-sessions/<sessionId>/*`，且**只进该 shell 自己的 argv**
  （`SessionMounts.build`），不进全局 `bindMounts` 表——这是修"last-writer-wins
  把别的会话 workspace 暴露给终端"的 bug 之后的形态。用户 SAF 挂的外部目录在
  `/var/minis/mounts/<name>`，树 URI 解不出 POSIX 路径就静默丢弃（日志计数）。
- **PRoot `-b` 无只读修饰符**：只读挂载是靠两层补偿——(a) host 侧
  `FileWriteTool/FileEditTool` 在 `isLinuxPathUnderReadOnlyMount` 预检；(b) guest 内
  `/usr/local/bin/{touch,tee,cp,mv,mkdir,rm,rmdir,ln,dd}` 的 wrapper 脚本读
  `/var/minis/.mount-readonly-prefixes` 拒绝写。**纯 `>` redirect 不在 wrapper
  覆盖内**，靠 host FS 的 EACCES 兜底——即所谓"只读"是 cooperative，不是强制的。
- **网络**：guest 直接用宿主网络栈（无 netns）。`-b /proc` 直通 +
  `--fake-netlink`（proot 伪造空 rtnetlink 接口表，因为 untrusted_app 建不了
  NETLINK_ROUTE socket；注释自标"⚠️ INTERNAL TESTING ONLY，当前无条件开启无用户
  开关"）。DNS 从 ConnectivityManager 读系统 DNS 写 guest `resolv.conf`，兜底
  8.8.8.8/8.8.4.4；系统 HTTP proxy 六个 env 注入每个进程。容器内的 `curl` 与
  app 本体出网等价。
- **/dev /proc /sys 直通**：guest 进程可读写 `/proc`（受宿主 hidepid/SELinux 对
  app uid 的常规限制）；`top` 因 hidepid=2 挂了，靠 `/usr/local/bin/top` wrapper
  只列可读 PID 绕过。这进一步说明它是兼容层。

## 4. 权限模型：BYPASS / ASK_ONCE / NOT_ALLOWED 真实语义

`OffloadPermissionManager`（`offload/OffloadPermissionManager.kt`）：

- 三档作用于**工具名**，存 SharedPreferences `level_<tool>`：
  - `BYPASS` — 直接放行。**注册表里除两个集成 CLI 外全部默认 BYPASS**（日历、
    定位、剪贴板、联系人、相册、TTS、媒体、语音、闹钟、天气、通知、设备信息）。
    未注册工具 fallback 也是 BYPASS（注释："the user opted into running an agent
    app"）。**即默认姿态是放开，不是默认拒绝。**
  - `NOT_ALLOWED` — 直接拒，无对话框。默认档只有 `a11y_cli` 和 `shizuku_cli`
    （INTEGRATIONS 类，T330）。
  - `ASK_ONCE` — 弹 `OffloadPermissionDialog` 挂起等用户；三选一回包：
    `ALLOW_SESSION`（本会话不再问）/ `ALLOW_ONCE`（仅此一次）/ `DENY_SESSION`
    （本会话记住拒绝、agent 不能刷屏再问，T338）。会话 grant/deny 都是
    `sessionId → Set<tool>` 内存 map，`clearSessionGrants` 随会话结束清空；
    持久升降级只能去 Settings。
- **offload CLI 的门在 handler 入口**：`OffloadGate.allow/enforce` 在每个
  `android-*` CLI 的 `NativeOffloadHandler.handle` 顶端跑 `checkPermission`
  （`runBlocking` 桥接，IPC 线程阻塞没问题因为回复本来就 gate 住 guest），
  会话作用域取 `MINIS_CHAT_SESSION_ID` env（T340），terminal 等无会话场景落到
  `OFFLOAD_GLOBAL_SESSION_ID` 进程级槽位。所以"LLM 构造了什么命令"绕不过这个门。
- 另有系统层两个闸门通道：`requestAndroidPermission`（120s 超时，转发系统
  runtime-permission 对话框）和 `requestSettingsGate`（in-app 对话框 → 跳系统
  设置页 → 500ms 轮询确认，120s 超时）。

## 5. Shizuku：不是沙箱逃逸，是有意的提权 offload

- `shizuku_cli` 是 `native_offload` handler：`/usr/local/bin/android-shizuku-cli`
  是 stub，guest `execve` 它被 proot 扩展改写，经抽象 unix socket
  `native-offload` 送到 host `ShizukuOffloadHandler`。**它本就不走沙箱内执行**，
  是 host 侧经 `Shizuku.newProcess`（反射调 hidden API，返回
  `ShizukuRemoteProcess extends Process`）跑特权进程。"是否逃逸沙箱"对它不成立——
  它是显式的提权通道。
- `ShizukuManager`/`ShizukuBackend` 状态机 binder-first：`READY`（binder 活+已授权）
  / `NEED_PERMISSION` / `NOT_RUNNING`（binder 死但 manager APK 在）/
  `NOT_INSTALLED`。同时认三家同协议 provider：官方 Shizuku APK、AXManager、
  Sui（root module 无 APK，`Sui.isSui()` 只用于 UI 标签）。`runProcess` 带
  timeout，`waitFor(timeout)` 有 SDK bug（抛 IllegalArgumentException）时退
  50ms 轮询 `exitValue()`；超时返回 124。
- 双闸门：`OffloadGate`（默认 NOT_ALLOWED，INTEGRATIONS 类）+ Shizuku 自己的
  per-app 授权（manager 端弹）。`exec` 子命令是**任意 shell 透传兜底**
  （`exec <any shell command>`），一旦 INTEGRATIONS 权限放行，能力面 = Shizuku
  uid（通常 shell/ADB 级，Sui 时 root 级）。

## 6. 给 Jiii 的最小可拆分架构（设计输入，非实现）

原则：抄**结构**，不抄代码（GPLv3 ≠ GPLv2-only，见 §0）；把"兼容环境"与
"安全边界"分开对待。

```
┌ guest (PRoot/Alpine, app uid) ──────────────┐   ┌ host (app 进程) ──────────────┐
│ /bin/sh -c <cmd>  ← FRESH_PROCESS 一命令一进程 │   │ ExecutionCoordinator          │
│   ├ 退出码 = waitFor()（无 in-band marker）    │→→│  ├ SessionMounts.build(sid)     │
│   ├ /var/minis/{session,global,mounts}         │   │  ├ GlobalShellThrottle(预算)    │
│   └ execve stub → ──unix-sock──→ offload       │   │  ├ TerminalSanitizer(50k cap)   │
└──────────────────────────────────────────────┘   │  └ SeccompFallbackPolicy        │
                                                   │ NativeOffloadServer             │
                                                   │  └ OffloadGate → PermissionMgr  │
                                                   │     (BYPASS/ASK_ONCE/NOT_ALLOW) │
                                                   │ ShizukuBackend (binder-first)   │
                                                   └─────────────────────────────────┘
```

可拆分组件与最小契约：

1. **执行入口 `execute(sessionId, command, timeout, env, fsSessionId?)` →
   {output, exitCode, durationMs, queueNote?}**。输入：UTF-8 命令字符串（由
   `sh -c` 解释，参数不经额外转义层）、会话 id、可选 fsSessionId（helper 挂父
   会话目录）。输出：退出码取进程真实 status；124=超时、130=用户取消、-1=spawn
   失败（仅 spawn 失败可自动重试）；output 经 sanitize + 截断上限。
2. **会话挂载 `SessionMounts.build(filesDir, sessionId?) → {mounts, skipped}`**。
   host dir 不可建则跳过并记日志（proot 对缺失 `-b` 只 warning，不失败——跳过比
   让 guest 写到幻影目录诚实）。会话私有目录只进 per-shell argv，**不进进程全局表**。
3. **权限门 `checkPermission(tool, sessionId) → bool`**：三档 per-tool 持久配置 +
   per-session 内存 grant/deny。门必须放在 IPC handler 入口（所有到达路径必经），
   而不是 LLM tool-call 层——CLI 由 guest execve 触发，绕得过 tool 层。
   `DENY_SESSION` 防提示轰炸是 T338 修过的真坑。
4. **超时 / 取消**：超时杀"命令进程组"（setsid 化 guest 命令），不杀 tracer；
   取消与超时返回不同退出码。分级超时表先发布再接线的做法可借鉴。
5. **输出约束**：单一字符上限（OpenMinis=50k）+ ANSI 剥离 + stderr 独立 drain；
   debug/release 的 stderr 合并策略差异要早定，否则 64KB pipe 死锁是真实踩过的坑。
6. **依赖与体积**（估计来源）：Alpine minirootfs ~3MB 压缩 / ~15MB 解压（aarch64）；
   libproot.so + 两个 loader ≈ 数百 KB；talloc 静态链入。rootfs 打包进 APK 必然
   把 APK 推高约 3–4MB + 首次安装解压。Play/asset 分发或压缩资产可做权衡。
7. **审计 / 敏感信息**：OpenMinis 侧无 shell 审计日志（只有 logcat 行），敏感参数
   （token 在 env 里）会进 proot argv/env——Jiii 若做执行能力，审计层（命令、
   挂载、权限决策、来源 session）需自建，env 注入要过凭据过滤。
8. **调用身份**：`MINIS_CHAT_SESSION_ID` env 是唯一的会话身份载体，offload IPC
   协议（MAGIC + version + argv/env/cwd/sessionId）可直接参考其字段设计。

## 7. 许可与归属（逐条来源）

- OpenMinis 仓库整体：**GPL-3.0**，`LICENSE` 全文，README 同声明。
  `THIRD_PARTY_LICENSES.md` 明确 "iSH (ARM64 fork) GPL-3.0 … core reason the app is GPLv3"。
- Jiii `app/LICENSE`：**GPLv2 全文**（含 FSF "How to Apply" 建议模板，非授权声明
  本体）。Mindful 实际源文件头声明为 **"GPL-2.0"**，**未核实是否含 or-later**
  授权范围。按 GNU 原文：GPLv2-only 与 GPLv3 不兼容，GPLv2-or-later 可随 GPLv3
  ——条件兼容性取决于该 or-later 是否存在，**当前不直接混入 GPLv3 实现**；本文
  不提供"可直接抄"结论，不替用户决定是否改许可证或另寻组件。
- 可单独取用的组件许可（来自其 `THIRD_PARTY_LICENSES.md`，非 OpenMinis 自研）：
  proot GPL-2.0、talloc LGPL-3.0+、Alpine rootfs 聚合（musl MIT / busybox GPL-2.0
  等）、Shizuku API `dev.rikka.shizuku:api` 13.1.5 MIT。**思路与字段设计不受版权
  限制；逐行复制 GPLv3 源文件受限制。** proot 本身 GPLv2-only 与 Jiii GPLv2
  兼容，但链接/分发形态仍需按其条款处理，本研究不出法律结论。
- S1 卡已明确"不复制 OpenMinis GPL3 实现"，本研究仅供给结构设计参照。

## 8. 证据不足 / 未知项

- rootfs **完整性校验缺失**是观察事实（无 hash、无签名、`.arch` 只是标记），
  但是否为其已知决策未查 issue 记录，标"未确认是否有意"。
- `ShellTimeoutPolicy` 已发布未接线（自述 "Not wired yet"），接线时间点未知。
- `--fake-netlink` 无条件开启且作者自标 internal-testing-only；上线策略未定。
- `native_offload` proot 扩展的 C 侧实现在 `deps/proot`（fork 内 patch），
  本次未展开 diff；抽象 unix socket 的访问控制（任意同 uid 进程可连？）未验证，
  标未知。
- 包体积数字为估计量级（minirootfs 3.21.3 官方 tarball ~3.0MB），未实测 APK diff。
- 只读了 Android 侧；iOS iSH 侧 `docs/specs/ios-sandbox-ish-summary.md` 存在但
  与 Jiii(Flutter/Android) 无直接关系，未纳入。

## 9. 与 Jiii 现状的对应

- `docs/SHIZUKU-CONTRACT.md` 的"四个 self-only 受限操作、显式调用、无任意 shell"
  与 OpenMinis `shizuku_cli exec` 透传是**相反**的能力面；Jiii 契约更窄更稳。
  OpenMinis 模型可借鉴的是 **权限档持久化 + 会话 grant/deny + handler 入口强制**
  这一套门结构，而不是 exec 透传本身。
- OpenMinis "默认 BYPASS" 立场不适用于 Jiii 的监督场景；若引入执行能力，
  默认档应为 NOT_ALLOWED（其 INTEGRATIONS 类已是此默认）+ 显式确认。
