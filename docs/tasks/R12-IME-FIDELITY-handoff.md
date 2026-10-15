# R12-IME-FIDELITY 包名字段 IME 保真复验交接卡（partial）

- task: R12-IME-FIDELITY
- status: **partial — 手填输入保真已验证；picker 弹层未实际打开（键盘遮挡/坐标错位），后续取消/确认/预览链未执行**
- 会话: `01a139a2-6be9-7d10-a99c-a6e42e043f74`（devin/swe-2；普通 adb/UIA 命令，无模型 API、无真实 AI 请求、无密钥）
- 执行线程 cwd: `C:\Users\mio\.codex\worktrees\c0b7\Jiii`（HEAD=`8155d6f` 仅历史；非构建输入）
- 显式 workdir: `C:/Projects/Jiii`（root）
- root HEAD（开工采样）: `23797ca3028a9dffc92f62ddf299725d005ea786`；收尾 `git rev-parse`=`c68c70e2d57c5734fe39d909c0e9d8be8ec22e1b`（主控前进，归主控，本会话未提交）
- 构建输入（主控）: app 源码 `a0f3ecf`（仅包名字段关 autocorrect/suggestions）；V12 widget37 已绿但不证明 IME
- 设备: `JiiiIntegrationOnly` / emulator-5586（唯一目标，启动一次；未 wipe/重建/改参数/他设备）
- 包: `com.mindful.android.jiii.debug`，versionCode=120 / versionName=1.2.0
- 固定包: `artifacts/releases/Jiii-package-input-debug.apk`，SHA256=`8F64A062189574347E5E8EB24F72E246DE0C0F069AC6898718B8AFF052E0328C`（实测一致，215,186,094 B）
- stoppedWriting=true

## 时间线（设备 GMT）

- 11:13:37 起：emulator-5586 boot_completed=1（约 54s），`emu avd name`=`JiiiIntegrationOnly`。
- `pre-device.txt`：R11 遗留包已在（lastUpdateTime 10:51:45），`files/ai_policy_config.json`=`{"fullEndpointUrl":"https://example.invalid/v1/chat/completions","model":"test-model"}`、`files/profileInstalled`、`shared_prefs/UniquePrefs.xml`+空壳 `jiii_supervision_v1.xml`；无密钥。
- 备份：`pre-uniqueprefs.xml`；apksigner `CN=Android Debug` digest `0ec86f11…76` 一致可替换。
- `install -r Jiii-package-input-debug.apk` → `Success`，EXIT=0。
- monkey LAUNCHER → 直接到达 onboarding 首页（`onboarding.png`/`home-ui.xml`，无 System UI 对话）。

## 已验证（passed）

- `ai-page.png`/`ai-ui.xml`：进入 AI 页，端点/模型回填、密钥空。
- `pkg-before-picker.xml`：包名字段**实际输入 `org.manual`**（关 autocorrect 后写入保真，无尾部变异）。
- `picker-open.png`/`picker-open.xml`：包名字段在页内实测 text=`org.manual`（未变异），Picker 按钮可见（`从本机应用中选择` bounds=[42,1109][480,1191]）。

## 未验证（notRun）

- picker 弹层实际打开/真实列表/检索/勾选/取消/确认/预览链：键盘弹出遮挡按钮、滚动与焦点把字段移出可见区，多次 tap 落在文本选择（Select all）而非按钮；按主控指示**停止 GUI 点击试点，不再重试**，如实 notRun。
- 密钥/生成/联网/监督权限/服务启动：未触及。

## 误操作如实记录

- tap 540,1890 误落"希望安排的目标"字段，随后 `input swipe` 滚动中目标字段被 IME 建议词污染为 `to ft`；已 MOVE_END+DEL 清空还原为 `''`（`clean.xml`）。包名字段始终 `org.manual` 未被污染（`clean.xml`/`scrolled.xml`/`sc2.xml` 均核到 `org.manual`）。
- 期间 Picker 弹层曾尝试打开但未展开——UIA 中始终未见"选择允许建议的应用"节点。

## 设备终态与副作用

- `adb -s emulator-5586 emu kill` → `OK: killing emulator, bye bye`；`adb devices` 仅剩 emulator-5554（他设备 wakeup_36，未触碰）；`Get-CimInstance` 无 JiiiIntegrationOnly 命令行进程。AVD 定义保留未删。
- 未 uninstall/clear-data/wipe；未改权限/时钟/源码/配置/shared；未读 adbkey/密钥；未触 5554/5584。

## 结果矩阵

| 用例 | 结果 | 证据 |
|---|---|---|
| 候选包 SHA256 | passed | 8F64A062…328C 一致 |
| AVD 身份/无冲突 | passed | pre-device.txt、avd name |
| 签名可替换 | passed | digest 一致 |
| install -r | passed | EXIT=0 |
| 手填 org.manual 输入框保真 | passed | pkg-before-picker.xml text=`org.manual` |
| picker 弹层打开/加载列表 | **notRun** | 键盘遮挡+坐标错位未展开，按指示停止重试 |
| chip 值/取消/确认/预览 | notRun | 弹层未打开 |
| 密钥留空/不生成 | notRun | 未达生成步骤 |
| System UI 对话 | 未出现 | 本次未复现 |

## 待主控决定

- 弹层无法稳定通过 tap 打开的原因（键盘遮挡/布局滚动）需 debug 直接命令接口或非点击驱动；本任务不以点击结果判定 picker 功能。

## 证据清单（`artifacts/R12-IME-FIDELITY/`）

| 文件 | 内容 |
|---|---|
| pre-device.txt / pre-uniqueprefs.xml | 开工备份（含 ai_policy_config.json 既有端点） |
| onboarding.png / home-ui.xml | 引导首页（无 System UI 对话） |
| ai-page.png / ai-ui.xml | AI 页+picker 入口可见 |
| pkg-before-picker.xml | 输入框实测 org.manual |
| picker-open.png / picker-open.xml | picker 按钮可见+字段 org.manual |
| picker.png / picker-ui.xml / kbd.xml / scrolled.xml / sc2.xml / v.png / now.png / b.xml / clean.xml | 键盘遮挡/滚动/焦点错位过程证据；clean.xml 目标字段已清回空、包名仍 org.manual |

stoppedWriting=true
