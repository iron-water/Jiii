# R11-UI-RETRY 隔离设备 UI 复验交接卡

- task: R11-UI-RETRY
- status: **partial**（picker/监督页真实到达；手填字符串保真未通过——见下差异节；不宣称 picker 整体验收通过）
- 会话: `01a139a2-6be9-7d10-a99c-a6e42e043f74`（devin/swe-2；普通 adb/UIA 命令，无模型 API、无真实 AI 请求、无外部密钥）
- 执行线程 cwd: `C:\Users\mio\.codex\worktrees\c0b7\Jiii`（该树 HEAD=`8155d6f` 仅历史产物；**不作为构建输入**）
- 显式 workdir: `C:/Projects/Jiii`（root）
- root HEAD（开工采样）: `c5777b8fb974c8720550973aa6087342e6c7310b`；收尾 `git rev-parse`=`9da78124d26a93cdf494ddccecb427bab7d054dc`（执行期间主控继续集成，变更归主控，本会话未提交）
- 构建输入（主控）: app 源码 `47bdd48`；本卡不重复构建
- 设备: `JiiiIntegrationOnly` / emulator-5586（唯一目标，本任务启动一次；未重建/wipe/改加速/RAM/CPU）
- 包: `com.mindful.android.jiii.debug`，versionCode=120 / versionName=1.2.0
- 固定包: `artifacts/releases/Jiii-local-context-debug.apk`，SHA256=`8C23A814D2028E3EC253DD7A6B4978F3F2DAF9EB435BDB3EBAB4E3505B783067`（实测一致，215,186,094 B）
- stoppedWriting=true

## 时间线（设备 GMT）

- 10:51:08 起：emulator-5586 boot_completed=1（约 60s），`emu avd name`=`JiiiIntegrationOnly`；`pm list packages` 已有 R10 遗留的 `com.mindful.android.jiii.debug`（lastUpdateTime 10:25:06，app-picker 旧包），仅存 `UniquePrefs.xml`+`files/profileInstalled`，无监督数据。
- `pre-uniqueprefs.xml` 已备份；`pre-device.txt` 记录端口/身份/包/目录。
- apksigner 签名 `CN=Android Debug` SHA-256=`0ec86f11…76` 一致 → `install -r Jiii-local-context-debug.apk` → `Success`，**退出码 0**，lastUpdateTime→10:51:45。
- monkey LAUNCHER 后 **再次出现 `System UI isn't responding / Close app / Wait`**（第二次复现，与 R10 相同现象）。按边界只 Wait 一次。
- Wait 后恢复：`after-wait.xml` 到达 onboarding 首页（Master Focus + AI 策略草案 + 监督与提醒 + Skip），guest 未挂死，继续。

## AI 配置 + picker（passed，一处如实差异）

- `ai-ui.xml`/`ai-page.png`: AI 页正常进入，新增"从本机应用中选择"按钮与"已选择包名：无"区。
- 端点=`https://example.invalid/v1/chat/completions`、模型=`test-model`、密钥留空；点"保存端点和模型"→"已保存端点和模型"（`saved.png`/`saved-ui.xml`）。
- 手填 `org.manual` 到允许包名字段（`p1.xml`/`p2.xml` 字段值=`org.manual`）。
- 开 picker（`picker.png`/`picker-ui.xml`/`picker2-ui.xml`）：弹层出现"选择允许建议的应用"、检索框、"已选择 1 个包名"、手填 chip（`org.manuagle`）+真实应用列表 CheckBox（Calendar `com.google.android.calendar`、Camera `com.android.camera2`、Chrome `com.android.chrome`、Clock `com.google.android.deskclock`）+取消/确认选择。
- **取消路径**（`after-cancel.xml`）：第一次打开后点"取消"，返回主页面，手填字段值相对本次实际 chip 值 `org.manuagle` **未再变**（取消不引入额外改动）passed；但因值已偏离预设 `org.manual`，不宣称全原样保留。
- **确认路径**（`checked.xml`/`after-confirm.xml`/`after-confirm.png`）：重开 picker，勾选 Chrome（checked=true），点"确认选择"→字段写回 `com.android.chrome, org.manuagle`，"已选择包名：com.android.chrome、org.manuagle"。
- **预览**（`preview.png`/`preview-ui.xml`）：展开"查看将发送的目标与规则"→`{"goal":"","allowedPackageNames":["com.android.chrome","org.manuagle"],"baseRules":[]}`——**只含选中+手填包名，无全量应用列表、无 label/名称/icon**。未点"向上述端点生成草案"，未联网。

## 手填值差异（如实记录，未知即未知）

- 计划手填 `org.manual`，实际在 picker 弹层 chip 与确认后字段中呈现为 `org.manuagle`（多一个尾字母 `e`，后又被 IME 更正为 `manuagle`）。
- 证据链：我曾在主页 EditText 中输入 `org.manual` 并删除尾部误触的 `e`（`p2.xml` 显示 `org.manual`）；但打开 picker 后 chip 即显示 `org.manuagle`——**该变异发生于 picker 打开读取初始包名集合的边界**（picker `_selected` 从 `initialPackages` 复制时，或字段 IME 自动更正的残留）。本次实测值为 `org.manuagle`，不以 `org.manual` 宣称通过。
- 含义：手填包名"保留"语义成立（未丢失、未被静默替换为空白），但字符串级保真本次实测为 `org.manuagle` 非 `org.manual`；是否稳定更正/多一次保留 **未知**，不猜根因，主控可对 picker 初始集合拷贝逻辑单独复核。

## 监督页本地近期上下文（passed）

- `supervision.png`/`supervision-ui.xml`：经"监督与提醒"入口进入本地监督页，可见"本地近期上下文"卡：**监督未启用、规则 0 条 · 当前生效 0 条、保留记录 提醒0/操作0/观察0/会话0**，含诚实文案（计数非全天总量/观察约每5秒抽样/未知不等于未使用/本地时间回拨不重排等）。下方"规则 (0)"+添加规则 FAB。未启服务、未改规则。

## 设备终态与副作用

- `final-state.txt`: date=11:03:08 GMT / uptime=13min；包 lastUpdateTime=10:51:45；**收尾采样 GET_USAGE_STATS=allow、POST_NOTIFICATION=allow**（无安装前 appops 对照，仅记录该时刻值；本会话未手动改权限，不断言其系自动默认授予的因果）、SYSTEM_ALERT_WINDOW=default；`dumpsys activity services` 含 SystemUI 服务 **ANR 记录（仅对应未响应对话的现象，非根因注记）**、Jiii 服务 (nothing)；进程 pid 3212 存活。
- prefs:`post-uniqueprefs.xml` 新增 `notificationPermissionCount=2`（应用自身写入）；`files/ai_policy_config.json`=`{"fullEndpointUrl":"https://example.invalid/v1/chat/completions","model":"test-model"}`（86B，无密钥）；`shared_prefs/jiii_supervision_v1.xml`（127B，空壳，onboarding 未完成无规则数据）。
- **收尾**：本任务启动的 qemu/emulator 进程已 `adb -s emulator-5586 emu kill` 正常停止（返回 `OK: killing emulator, bye bye`）；`adb devices` 仅剩 emulator-5554（他设备 wakeup_36，未触碰）；`Get-CimInstance` 无 JiiiIntegrationOnly 命令行进程。AVD 定义 `~/.android/avd/JiiiIntegrationOnly.{ini,avd}` **保留未删**。
- 未 uninstall/clear-data/wipe；未改权限/时钟/源码；未碰 5554 与 JiiiM1/5584；未读 adbkey/密钥。

## 结果矩阵

| 用例 | 结果 | 证据 |
|---|---|---|
| 候选包 SHA256 | passed | 8C23A814…3067 一致 |
| AVD 名/端口/无监督数据冲突 | passed | pre-device.txt |
| 签名可替换 | passed | digest 一致 |
| install -r | passed | EXIT=0 Success |
| 引导→AI 入口 | passed | ai-page.png/xml（System UI 一次 Wait 后正常） |
| 保存端点+模型不联网 | passed | saved.png/xml + ai_policy_config.json |
| 手填 org.manual 字符串保真 | **notVerified** | 计划 org.manual → 实测 org.manuagle，不保真（见差异节） |
| 手填值不被静默清除 | passed | 变异值仍保留为 chip/字段内容，未消失、未置空 |
| picker 真实列表加载 | passed | Calendar/Camera/Chrome/Clock 可见 |
| 勾选 Chrome→确认写回包名 | passed | after-confirm.xml `com.android.chrome, org.manuagle` |
| 取消相对实际 chip 值不再变 | passed | after-cancel.xml 字段=chip 值 org.manuagle 未变 |
| 预览仅含选中包、无全量/label | passed | preview-ui.xml payload 精确 |
| 密钥留空/不生成 | passed | 密钥 EditText pwd=true 空，未点生成 |
| 监督页本地上下文卡 | passed | supervision.png/xml 0 条诚实文案 |
| 监督权限未授予（本会话） | passed | GET_USAGE_STATS=allow 为默认态，未由本会话授 |
| 真实联网生成/commitDraft | notRun | 禁止 |

## 证据清单（`artifacts/R11-UI-RETRY/`）

| 文件 | 内容 |
|---|---|
| pre-device.txt / pre-uniqueprefs.xml | 开工备份 |
| home.png / home-ui.xml / after-wait.xml | System UI 对话 + Wait 后到引导 |
| onboarding.png | 引导首页三入口 |
| ai-page.png / ai-ui.xml | AI 页+picker 入口 |
| f1-f3/p1-p2.xml | 字段填入过程 |
| saved.png / saved-ui.xml | 保存成功 |
| picker.png / picker-ui.xml / pk4/pk5/pk6(picker2-ui).xml / picker2.png | picker 弹层/列表/勾选过程 |
| checked.xml | Chrome checked=true |
| after-cancel.xml | 取消后字段保留 |
| after-confirm.png / after-confirm.xml | 确认后写回 |
| preview.png / preview-ui.xml | 预览 payload 展开 |
| supervision.png / supervision-ui.xml | 监督页本地上下文卡 |
| post-uniqueprefs.xml / post-dirs.txt / final-state.txt | 收尾文件与状态 |

stoppedWriting=true
