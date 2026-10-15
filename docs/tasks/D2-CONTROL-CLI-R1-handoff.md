# D2-CONTROL-CLI R1 返工交接卡

- taskId: D2-CONTROL-CLI（R1 返工）
- status: completed（返工修订完成；真实设备/真实 adb 仍未执行）
- worktree: `C:/Users/mio/.codex/worktrees/78f4/Jiii`
- 执行会话: 本线程（root）
- 主控 threadId: `01a13916-2d49-7073-9078-6fd144498681`
- R1 起点 HEAD: `ef0ee904414b8a0874c738a49af529b72263bead`（主控审核暂不集成）
- implementationCommit: `af61ae9b6f693594a08e4c8de31ffa099ef9f3c5`
- 最终 HEAD: 本卡独立提交后用 `git rev-parse HEAD` 采集并在主动回传中给出
- stoppedWriting=true（本卡提交后不再写入）

## R1 修复内容

1. **JSON 数组形状保真**
   - `Convert-JsonNode` 改 `return ,$list`（一元逗号），阻止 PowerShell 输出管道把 `List` 枚举展开。
   - `Get-CommandArguments` 与 `ConvertFrom-ResultB64` 用 `ConvertFrom-Json -NoEnumerate` 保留顶层真实类型，再做“必须是对象”严格判断。
   - red 证据：`rules=[一条]` 被展开为标量、`baseRules=[]` 触发循环序列化异常、`[{a:1}]` 顶层数组逃逸成对象（exit=0）；修复后 3 项数组形状 + 3 项顶层数组拒绝全部通过。

2. **ok / requestId 类型严格**
   - `ok` 必须 `-is [bool]`；`'true'` / `1` 拒绝。`ok:true` 缺 `result` 判协议错误，不再返回 `{}` 伪成功。
   - `requestId` 必须 `-is [string]` 且 `String.Equals(Ordinal)`，数字 requestId 拒绝。
   - 响应顶层必须对象；`result_b64` 解码后 >512KiB 拒绝。

3. **敏感信息不回显**
   - `ok=false` 只回显 `error.code`（限 `^[a-z_][a-z0-9_]{0,63}$`），不信任服务端 `message`。
   - JSON 解析/序列化异常改为固定文案，不携带 `ConvertFrom-Json` 异常原文（可能含 payload）。
   - adb stderr 不逐字回显。

4. **Invoke-Adb 有限超时**
   - stdout/stderr 均 `ReadToEndAsync`，`WaitForExit($AdbTimeoutMs)`（默认 30000，可传更短值测试）。
   - 超时只 `Kill($true)` 本次 adb 子进程，固定错误 `adb 调用超时`；不全局 kill。

5. **文档与参数边界**
   - `-AdbPath` 明确为可执行文件/包装可执行（fake adb 用 `.cmd`→`pwsh -File`），不支持直接 `.ps1`。
   - `-Serial` 限制为 `^[A-Za-z0-9._:\-\[\]]{1,128}$`，拒绝换行/控制字符。

## 实际验证

```powershell
pwsh -NoLogo -NoProfile -NonInteractive -File scripts\tests\jiii-control.tests.ps1
```

- **red（修订前）**: 13 passed / 9 failed，失败项对应全部 R1 缺陷：数组展开×3、`[{a:1}]` 逃逸、ok `'true'`/`1` 误通过、ok:true 缺 result 伪成功、ok=false 回显 message、>512KiB 未拒绝。
- **green（修订后）**: **22 passed / 0 failed**。
- PASS：PSParser 语法检查；`git diff --check` 干净。
- 超时用例：fake adb `hang` 30s，`AdbTimeoutMs=2500` 下约数秒内非 0 退出，结束后无 `fake-adb.ps1` 残留 pwsh 进程。
- NOT RUN：真实 adb、真实设备、真实 provider、Gradle/Flutter、网络。

## 未完成项 / 接线需求

- 真实 adb 端到端仍未执行（本任务限定离线 fake）；D1 provider 交付后需对专用隔离 AVD 做一次真机调用验证。
- `error.code` 服务端若返回非常规字符将被降级为 `unknown_error`（安全优先）。

## 临时状态与恢复

- 无设备/权限/服务改动，无凭证读取，无推送/历史改写/删树。
- 仅修改允许路径内文件；修订 `af61ae9` 与本卡分别本地提交。
