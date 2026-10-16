# S2-OPENMINIS-RESEARCH 交接卡

- taskId: S2-OPENMINIS-RESEARCH
- status: completed（只读源码研究完成；无设备/模型试跑，无代码改动）
- 执行会话: 本线程
- 主控 threadId: `01a13916-2d49-7073-9078-6fd144498681`
- 研究对象: `https://github.com/OpenMinis/OpenMinis` @ `b4c0661d5631ebab4d1a2e6f3fd4c805d4030a6c`（main HEAD，merge PR #408 / v1.14，2026-09-29）
- 证据缓存: `C:/Projects/Jiii/artifacts/S2-OPENMINIS-RESEARCH/openminis`（gitignored，非交付）
- 交付文档: `docs/OPENMINIS-EXECUTION-RESEARCH.md`（本仓库）
- 最终 HEAD: 本卡独立提交后用 `git rev-parse HEAD` 采集并在主动回传中给出
- stoppedWriting=true（本卡提交后不再写入）

## 关键发现（摘要，详见研究文档）

- **许可条件兼容性未核实 or-later**：OpenMinis = GPL-3.0；Jiii `app/LICENSE` 为
  GPLv2 全文，但其 "How to Apply" 是 FSF 建议模板而非授权声明；Mindful 源文件头
  实际声明 "GPL-2.0" **未明示 -or-later**（`app/lib/main.dart`、
  `app/android/.../MainActivity.kt`）。按 GNU 原文 GPLv2-only 与 GPLv3 不兼容、
  GPLv2-or-later 可随 GPLv3；**授权范围未查清前暂不直接混入 GPLv3 实现**。
  研究只取架构事实与字段设计，未复制代码，未改许可证，未给无来源法律结论。
  proot(GPLv2)/talloc(LGPLv3+)/Alpine 聚合/Shizuku-API(MIT) 许可在 §7 逐条列出。
- **rootfs 不下载**：Alpine 3.21.3 aarch64 minirootfs 构建期 curl 后打包进 APK
  assets，运行时本地解包。**无 hash/签名校验**（对照：两个 proot loader 反而
  sha256-pinned）。ABI 仅 arm64-v8a。
- **"沙箱"是兼容运行环境非安全隔离**：PRoot=ptrace+seccomp 用户态翻译，guest 与
  app 同 uid，-b /dev /proc /sys 直通，共享宿主网络栈（--fake-netlink 伪造空
  接口表），rootfs host 可读写，native_offload 是有意 execve 逃逸通道。
- **执行模型**：默认 FRESH_PROCESS（一命令一 proot 进程，waitFor 拿退出码，废掉
  三次踩坑的 in-band marker）；取消杀命令进程组（130）区别于超时（124）；
  输出上限 50k 字符 + ANSI 剥离；全局进程预算 16 + 排队 10min 上限；
  seccomp 早死零输出才 `PROOT_NO_SECCOMP=1` 重试一次。
- **权限语义**：BYPASS/ASK_ONCE/NOT_ALLOWED per-tool 持久档 + per-session 内存
  grant/deny；**默认几乎全部 BYPASS**（仅 a11y_cli/shizuku_cli 默认
  NOT_ALLOWED）；门在 offload IPC handler 入口（guest 任何 execve 路径必经），
  会话身份靠 `MINIS_CHAT_SESSION_ID` env。
- **Shizuku = 有意提权 offload 通道**（不是逃逸）：binder-first 状态机认官方
  Shizuku/AXManager/Sui 三家；`shizuku_cli exec` 是任意 shell 透传——能力面比
  Jiii SHIZUKU-CONTRACT 的 self-only 四操作大得多，只能借门结构不能借能力面。
- 已交付"最小可拆分架构"（执行入口契约 / SessionMounts / 权限门 / 超时取消 /
  输出约束 / 审计缺口 / 调用身份载体），证据不足项逐条标未知（§8）。

## 实际验证

- `git -C artifacts/S2-OPENMINIS-RESEARCH/openminis log -1` 实采 commit `b4c0661…`。
- 通读：RootfsManager.kt / PRootKernel.kt / ExecutionCoordinator.kt /
  FreshProcessShell.kt / PersistentShell / ShellExecutor.kt /
  ShellTimeoutPolicy.kt / SeccompFallbackPolicy.kt / SessionMounts.kt /
  StderrDrain.kt / TerminalSanitizer.kt / GlobalShellThrottle.kt /
  NativeOffload.kt / OffloadGate.kt / OffloadPermissionManager.kt /
  ShizukuManager.kt / ShizukuBackend.kt / ShizukuOffloadHandler.kt /
  scripts/prepare_android_sandbox.sh / deps/build_proot.sh /
  deps/prepare_alpine_rootfs.sh / THIRD_PARTY_LICENSES.md / LICENSE / .gitmodules。
- NOT RUN：编译、设备、模拟器、JUnit、任何 Jiii 代码改动、网络调用。

## 临时状态与恢复

- 工作树中 `app/android/…` 及 `app/lib/features/shizuku/` 的改动为**他人在位工作**
  （S1 等），本任务未触碰、未 stage。
- 本任务仅 stage：`docs/OPENMINIS-EXECUTION-RESEARCH.md` 与本卡。
- 无 push / 历史改写 / 清理。
