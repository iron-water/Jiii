# D2-CONTROL-CLI 交接卡

- taskId: D2-CONTROL-CLI
- status: completed（主机端 PowerShell 客户端与离线 fake-adb 测试完成；真实设备/真实 adb 调用未执行）
- worktree: `C:/Users/mio/.codex/worktrees/78f4/Jiii`
- 执行会话: 本线程（root）
- 主控 threadId: `01a13916-2d49-7073-9078-6fd144498681`
- 起点实采 HEAD: `581fb4a`（docs/DEBUG-CONTROL-CONTRACT.md 冻结点，工作树 clean）
- implementationCommit: `abb28cf`
- 最终 HEAD: 本卡独立提交后用 `git rev-parse HEAD` 采集并在主动回传中给出；不以 implementationCommit 冒称含卡最终 HEAD
- stoppedWriting=true（本卡提交后不再写入）

## 实现

- `scripts/jiii-control.ps1`：严格按 `docs/DEBUG-CONTROL-CONTRACT.md`。
  - `-Serial` 必填，无默认设备。
  - `-Command` `ValidateSet`：`snapshot/apps/saveRules/feedback/commitDraft/setEnabled/aiConfig.get/aiConfig.set`。
  - `-ArgumentsPath`：UTF-8 JSON 对象；省略等价 `{}`；顶层非对象/数组/标量拒绝。
  - `-AdbPath`：默认 `adb`，可注入离线 fake。
  - 固定 debug 包 `com.mindful.android.jiii.debug` 与 authority `${applicationId}.debugcontrol`。
  - 设备门禁：`adb -s <serial> get-state` 必须为 `device`；`run-as <pkg> --user 0 true` 必须 exit 0。
  - 请求严格为 `{requestId(GUID),command,arguments}`，UTF-8 JSON ≤64KiB，base64 后作为 `content call --arg` 唯一参数；不拼接原始 JSON。
  - 解析 `Bundle(result_b64=...)` → UTF-8 JSON，校验 `requestId` 匹配与 `ok`；`ok=false` 只回显 `error.code`/`error.message`。
  - `arguments` 递归拒绝 `apiKey`/`secret`/`token`/`password`/`authorization`/`credential` 等字段，不发送、不回显。
  - stdout 只写 `{requestId,command,ok:true,result}`；任何设备/工具/协议失败退出非 0；stderr 固定格式，不携带请求 body 或设备原始正文。
  - 不安装、不启 AVD、不授权、不联网、不读 `adbkey`。

- `scripts/tests/jiii-control.tests.ps1`：离线 fake-adb 验证，无设备/网络。
  - fake adb 为 `fake-adb.cmd`→`pwsh -File fake-adb.ps1`（Windows 不能直接执行 `.ps1`）。
  - 9/9 通过：snapshot 无参数成功；saveRules 中文“引号” 与空格 payload base64 回显一致；adb 工具失败、run-as 失败、requestId 不匹配、ok=false、畸形响应、apiKey 字段、数组顶层全部非 0。

- `docs/DEBUG-CONTROL.md`：中文使用说明；含 saveRules 整批替换需先 snapshot 基线、aiConfig.set 仅 `fullEndpointUrl`/`model` 且禁 `apiKey`、setEnabled 未授权不能绕过等边界。
- `docs/examples/debug-control/*.json`：`aiConfig.set` / `saveRules` / `feedback` / `setEnabled` / `commitDraft` 样例。

## 实际验证

普通无模型本地命令（未调用外部 AI/API）：

```powershell
pwsh -NoLogo -NoProfile -NonInteractive -File scripts\tests\jiii-control.tests.ps1
```

- PASS：9 passed, 0 failed。
- PASS：`[System.Management.Automation.PSParser]::Tokenize` 语法检查通过。
- PASS：`git diff --check` 无输出。
- NOT RUN：真实 adb、真实设备、真实 debug 包 provider、Gradle/Flutter、网络。fake adb 仅模拟 `get-state`/`run-as`/`content call` 三种调用。

## 未完成项 / 接线需求

- 真实 `adb` 与已安装 `com.mindful.android.jiii.debug` 的端到端验证未执行（本任务限定离线 fake）。
- 服务端 `result_b64` 真实输出格式以 D1 原生实现为准；本端按协议解析 `result_b64=` 首个字段。
- 主控接线：D1 原生 provider 交付后，用本脚本对专用隔离 AVD 做一次真机调用验证。

## 临时状态与恢复

- 无设备/权限/服务改动，无凭证读取，无推送/历史改写/删树。
- 仅在允许路径新增文件；实现 `abb28cf` 与本卡分别本地提交。
