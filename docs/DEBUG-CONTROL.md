# Jiii 开发版直接控制（ADB）使用说明

对应协议：`docs/DEBUG-CONTROL-CONTRACT.md`（起点 `581fb4a`）。

用途：不点界面、不用 GUI/测试 harness，通过 `adb shell content call` 直接控制已安装的 **debug 包** `com.mindful.android.jiii.debug`。

当前交付状态：源码与客户端已集成；原生6项JUnit、客户端22项离线回归通过，debug/release合并清单边界已核。新增接口APK：artifacts/releases/Jiii-direct-control-debug.apk，SHA256 E2D529BFC2F3E62B032BD4246CD3D2579D25E5670CBA45F7F92C067F340F1EEE。R13隔离模拟器已实际通过状态/应用查询、端点模型往返、停用规则保存及非法整批拒绝、CAS幂等/冲突；R14实际监督启停及进程重启规则/配置保留通过，R15仅监督关闭时OS重启snapshot保留通过。后台FGS拒绝回滚、非shell权限拒绝、开启态boot恢复和真机仍未验证。此前旧安装包不包含此入口。

依赖前提：

- 手机/模拟器已安装该 debug 包（本脚本**不**自动安装）。
- `adb devices` 里目标 serial 是 `device`（不是 offline/unauthorized）。
- `run-as com.mindful.android.jiii.debug` 可用（debuggable）。
- 需要“启用监督”时，使用方已按正常流程授予权限；未授权不能绕过。

## 用法

```powershell
pwsh -NoLogo -NoProfile -NonInteractive -File scripts/jiii-control.ps1 `
    -Serial emulator-5554 `
    -Command snapshot
```

参数：

- `-Serial <serial>`：**必填**，无默认设备。
- `-Command <name>`：`ValidateSet` 固定集合：  
  `snapshot` / `apps` / `saveRules` / `feedback` / `commitDraft` / `setEnabled` / `aiConfig.get` / `aiConfig.set`
- `-ArgumentsPath <file.json>`：UTF-8 JSON **对象**；无参数可省略或传 `{}`。  
  顶层不是对象、含 `apiKey`/`secret`/`token`/`password` 等凭证字段一律拒绝。
- `-AdbPath <path>`：默认 `adb`（PATH），必须是**可执行文件**。测试用 fake adb 需包一层可执行入口（如 `fake-adb.cmd` → `pwsh -File fake-adb.ps1`），不支持直接传 `.ps1`。
- `-AdbTimeoutMs <ms>`：单次 adb 调用超时，默认 30000。

脚本只把 **base64(UTF-8 JSON)** 传给 `content call --arg`，不拼接原始 JSON 到命令行；stderr 只回显固定错误，不回显请求 body 或设备原始正文。

返回：stdout 是 JSON `{requestId, command, ok:true, result}`；任何设备/工具/协议失败退出码非 0。

## 命令示例

### 1. 无需点击取 snapshot

```powershell
pwsh -NoProfile -File scripts/jiii-control.ps1 -Serial emulator-5554 -Command snapshot
```

### 2. 列出 launchable 应用

```powershell
pwsh -NoProfile -File scripts/jiii-control.ps1 -Serial emulator-5554 -Command apps
```

### 3. 配置 AI endpoint/model（仅 aiConfig.set 允许字段）

`docs/examples/debug-control/aiConfig.set.json`：

```json
{
  "fullEndpointUrl": "https://api.example.com/v1/chat/completions",
  "model": "my-model"
}
```

```powershell
pwsh -NoProfile -File scripts/jiii-control.ps1 -Serial emulator-5554 `
    -Command aiConfig.set -ArgumentsPath docs/examples/debug-control/aiConfig.set.json
```

说明：仅 `fullEndpointUrl` / `model`，HTTPS、无 userinfo/fragment、model 非空；**禁止 apiKey**。

### 4. 写单条停用规则（saveRules 是整批替换）

`saveRules` 是**整批替换**，不是追加。请先取一次 `snapshot` 拿到当前 `rules` 作基线，改完再整体提交。样例见 `docs/examples/debug-control/saveRules.json`。

```powershell
pwsh -NoProfile -File scripts/jiii-control.ps1 -Serial emulator-5554 -Command snapshot > snapshot.json
# 手工把 snapshot.json 的 result.rules 改成目标列表后：
pwsh -NoProfile -File scripts/jiii-control.ps1 -Serial emulator-5554 `
    -Command saveRules -ArgumentsPath docs/examples/debug-control/saveRules.json
```

### 5. 反馈（feedback）

沿用 M2a feedback 协议；`operationId` 用于幂等关联。见 `docs/examples/debug-control/feedback.json`。

```powershell
pwsh -NoProfile -File scripts/jiii-control.ps1 -Serial emulator-5554 `
    -Command feedback -ArgumentsPath docs/examples/debug-control/feedback.json
```

### 6. 启停监督（setEnabled）

```powershell
pwsh -NoProfile -File scripts/jiii-control.ps1 -Serial emulator-5554 `
    -Command setEnabled -ArgumentsPath docs/examples/debug-control/setEnabled.json
```

说明：沿用现有权限检查和服务启动/停止语义。**未授予权限不能绕过**；后台启动被 OS 拒绝会报错并回滚 `enabled`。

### 7. 提交 AI 策略草案（commitDraft）

复用草案 CAS 语义；见 `docs/examples/debug-control/commitDraft.json`。配置后若页面已打开需退出重进才载入，不伪称实时同步。

```powershell
pwsh -NoProfile -File scripts/jiii-control.ps1 -Serial emulator-5554 `
    -Command commitDraft -ArgumentsPath docs/examples/debug-control/commitDraft.json
```

## 边界

- 不提供清数据/卸载/任意文件/任意反射命令。
- 不自动安装 APK、不启动 AVD、不授予权限、不联网。
- adb / run-as / content call 任何一步失败都退出非 0，不假成功。
