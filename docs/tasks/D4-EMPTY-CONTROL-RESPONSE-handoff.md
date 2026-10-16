# D4-EMPTY-CONTROL-RESPONSE 交接

- status=completed
- worktree=`C:/Users/mio/.codex/worktrees/control-empty-response/Jiii`（独立受管树，未写主树/旧N10树）
- 起点 HEAD=`fe3952b03e59c15a2a5d79bf76491dc6d513c5f2`；本卡提交时真实 HEAD 见提交记录
- 主控 threadId=`01a13916-2d49-7073-9078-6fd144498681`
- stoppedWriting=true

## 问题与最小修复

`scripts/jiii-control.ps1` `ConvertFrom-ResultB64` 的 `[Parameter(Mandatory=$true)][string]$AdbStdout` 在**参数绑定层**先拦空串（"无法将自变量绑定到参数 'AdbStdout'，因为它是空字符串"），根本没进函数体的 `result_b64` 协议错误分支 — R33 `before-snapshot.json` 实测就是这个绑定错误而非清晰的协议失败。

最小修复（`scripts/jiii-control.ps1`）：
- 参数加 `[AllowEmptyString()]`（保 Mandatory，仍要求传参）；
- 函数体首行 `IsNullOrWhiteSpace($AdbStdout)` → `throw '未收到有效控制响应（adb content call 返回空输出）。'`。

效果：空/纯空白 stdout 进入统一 catch → `jiii-control: 未收到有效控制响应…` 到 stderr、`exit 1`、stdout 不输出任何 JSON。不修 ADB 为何空输出的根因、不加重试、不伪造 result、不回显 payload。

## 改动文件

- `scripts/jiii-control.ps1`：`[AllowEmptyString()]` + 空/空白守卫（约 +7 行，含注释）。
- `scripts/tests/jiii-control.tests.ps1`：fake-adb 新增 `empty-stdout`/`blank-stdout` 两场景 + 2 条断言（非0、stderr 含固定中文、stderr 不含 `绑定到参数|AdbStdout`、stdout 无 `"ok":true`/`requestId`）。

## 红/绿证据

| 阶段 | 命令 | 结果 |
|---|---|---|
| 红（旧源码） | 手动 fake-adb content 返回空 stdout 跑 `jiii-control.ps1 snapshot` | `exit=1`，stderr `无法将自变量绑定到参数 'AdbStdout'，因为它是空字符串` → 复现绑定层拦截。**存 `artifacts/D4-EMPTY-CONTROL-RESPONSE/red-empty-stdout.txt`** |
| 绿基线（旧源码原套件） | `pwsh -File scripts/tests/jiii-control.tests.ps1` | **23 passed, 0 failed**（存 `baseline-tests.txt`） |
| 绿（修复后原+新套件） | 同上 | **25 passed, 0 failed**（存 `final-tests.txt`；新增 `空stdout[empty-stdout]`/`空stdout[blank-stdout]` 两例均 PASS） |

验证命令：`pwsh -NoLogo -NoProfile -NonInteractive -File scripts/tests/jiii-control.tests.ps1`（离线 fake-adb.cmd→pwsh -File fake-adb.ps1 包装，无设备/网络/凭据）。

## 边界

- 仅 `scripts/jiii-control.ps1`、`scripts/tests/jiii-control.tests.ps1`、本卡、`artifacts/D4-EMPTY-CONTROL-RESPONSE/**`。未动产品/手机端/依赖/共享文档/AGENTS。
- 无设备、无网络、无真实凭据、无模型 API。login:false；复杂 PS 遵循 powershell-safe-invocation。
- 区分保持：空 stdout（绑定层→现在的协议错误）、`adb 调用失败`、`run-as 检查失败`、`超时`、`服务端错误 [code]` 各自文案互不相同。
- 未执行：真实 adb 空 stdout 复现属 R33 设备侧证据，本任务纯离线 fake-adb 验证。
